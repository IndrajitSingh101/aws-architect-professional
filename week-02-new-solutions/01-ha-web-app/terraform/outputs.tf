output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer"
  value       = aws_lb.this.dns_name
}

output "alb_url" {
  description = "HTTP URL to test"
  value       = "http://${aws_lb.this.dns_name}"
}

output "asg_name" {
  value = aws_autoscaling_group.app.name
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}