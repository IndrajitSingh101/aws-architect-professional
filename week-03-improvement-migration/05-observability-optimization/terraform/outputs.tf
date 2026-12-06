output "lambda_function_name" {
  value = aws_lambda_function.demo.function_name
}

output "dashboard_name" {
  value = aws_cloudwatch_dashboard.lab.dashboard_name
}

output "sns_topic_arn" {
  value = aws_sns_topic.alarms.arn
}