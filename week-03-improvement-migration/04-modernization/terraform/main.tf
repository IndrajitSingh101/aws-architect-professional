data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

data "archive_file" "legacy_stub" {
  type        = "zip"
  output_path = "${path.module}/legacy_stub.zip"
  source {
    content  = <<-PY
      def handler(event, context):
          return {"statusCode": 200, "body": '{"source":"legacy-stub"}'}
    PY
    filename = "lambda_function.py"
  }
}

resource "aws_iam_role" "lambda" {
  name = "${var.name_prefix}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "legacy_stub" {
  function_name    = "${var.name_prefix}-legacy-stub"
  role             = aws_iam_role.lambda.arn
  handler          = "lambda_function.handler"
  runtime          = "python3.12"
  filename         = data.archive_file.legacy_stub.output_path
  source_code_hash = data.archive_file.legacy_stub.output_base64sha256
  timeout          = 5
}

resource "aws_iam_role" "sfn" {
  name = "${var.name_prefix}-sfn-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "states.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "sfn_invoke_lambda" {
  name = "${var.name_prefix}-sfn-lambda"
  role = aws_iam_role.sfn.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["lambda:InvokeFunction"]
      Resource = aws_lambda_function.legacy_stub.arn
    }]
  })
}

resource "aws_sfn_state_machine" "strangler_flow" {
  name     = "${var.name_prefix}-strangler"
  role_arn = aws_iam_role.sfn.arn

  definition = jsonencode({
    Comment = "Strangler fig: new path orchestrates; legacy invoked as a step"
    StartAt = "InvokeLegacyStub"
    States = {
      InvokeLegacyStub = {
        Type     = "Task"
        Resource = aws_lambda_function.legacy_stub.arn
        End      = true
      }
    }
  })
}

resource "aws_iam_role" "apigw_proxy" {
  name = "${var.name_prefix}-apigw-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "apigateway.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "apigw_sfn" {
  name = "${var.name_prefix}-apigw-sfn"
  role = aws_iam_role.apigw_proxy.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["states:StartSyncExecution"]
      Resource = aws_sfn_state_machine.strangler_flow.arn
    }]
  })
}

resource "aws_api_gateway_rest_api" "modern" {
  name = "${var.name_prefix}-api"
}

resource "aws_api_gateway_resource" "orders" {
  rest_api_id = aws_api_gateway_rest_api.modern.id
  parent_id   = aws_api_gateway_rest_api.modern.root_resource_id
  path_part   = "orders"
}

resource "aws_api_gateway_method" "post" {
  rest_api_id   = aws_api_gateway_rest_api.modern.id
  resource_id   = aws_api_gateway_resource.orders.id
  http_method   = "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "sfn" {
  rest_api_id             = aws_api_gateway_rest_api.modern.id
  resource_id             = aws_api_gateway_resource.orders.id
  http_method             = aws_api_gateway_method.post.http_method
  integration_http_method = "POST"
  type                    = "AWS"
  uri                     = "arn:aws:apigateway:${data.aws_region.current.name}:states:action/StartSyncExecution"
  credentials             = aws_iam_role.apigw_proxy.arn

  request_templates = {
    "application/json" = <<-EOF
      {
        "input": "$util.escapeJavaScript($input.body)",
        "stateMachineArn": "${aws_sfn_state_machine.strangler_flow.arn}"
      }
    EOF
  }
}

resource "aws_api_gateway_method_response" "post_200" {
  rest_api_id = aws_api_gateway_rest_api.modern.id
  resource_id = aws_api_gateway_resource.orders.id
  http_method = aws_api_gateway_method.post.http_method
  status_code = "200"
}

resource "aws_api_gateway_integration_response" "post_200" {
  rest_api_id = aws_api_gateway_rest_api.modern.id
  resource_id = aws_api_gateway_resource.orders.id
  http_method = aws_api_gateway_method.post.http_method
  status_code = aws_api_gateway_method_response.post_200.status_code

  response_templates = {
    "application/json" = "$input.json('$.output')"
  }

  depends_on = [aws_api_gateway_integration.sfn]
}

resource "aws_api_gateway_deployment" "v1" {
  rest_api_id = aws_api_gateway_rest_api.modern.id

  depends_on = [
    aws_api_gateway_integration.sfn,
    aws_api_gateway_integration_response.post_200
  ]

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "prod" {
  rest_api_id   = aws_api_gateway_rest_api.modern.id
  deployment_id = aws_api_gateway_deployment.v1.id
  stage_name    = "prod"
}