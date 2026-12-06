output "state_machine_arn" {
  value = aws_sfn_state_machine.strangler_flow.arn
}

output "api_invoke_url" {
  value = "${aws_api_gateway_stage.prod.invoke_url}/orders"
}