output "tgw_id" {
  value = aws_ec2_transit_gateway.this.id
}

output "vpc_ids" {
  value = { for k, v in aws_vpc.spokes : k => v.id }
}

output "test_instance_ids" {
  value = var.enable_test_instances ? { for k, v in aws_instance.test : k => v.id } : {}
}

output "test_private_ips" {
  value = var.enable_test_instances ? { for k, v in aws_instance.test : k => v.private_ip } : {}
}

output "how_to_test" {
  value = <<-EOT
    # Wait ~2 min for SSM agent, then:
    aws ssm start-session --target <prod_instance_id>
    # Inside session:
    ping -c 3 <shared_private_ip>    # should work
    ping -c 3 <nonprod_private_ip>   # should FAIL (segmentation)
  EOT
}
