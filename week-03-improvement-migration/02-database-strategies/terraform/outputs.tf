output "dynamodb_table_name" {
  value = aws_dynamodb_table.orders.name
}

output "rds_endpoint" {
  value = try(aws_db_instance.lab[0].endpoint, null)
}