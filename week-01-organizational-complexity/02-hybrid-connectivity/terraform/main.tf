data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 2)
}

# -----------------------------------------------------------------------------
# Provider VPC (simulates SaaS / shared service) + Consumer VPC
# -----------------------------------------------------------------------------
resource "aws_vpc" "provider" {
  cidr_block           = "10.10.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "${var.name_prefix}-pl-provider" }
}

resource "aws_vpc" "consumer" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "${var.name_prefix}-pl-consumer" }
}

resource "aws_subnet" "provider" {
  count                   = 2
  vpc_id                  = aws_vpc.provider.id
  cidr_block              = cidrsubnet("10.10.0.0/16", 8, count.index + 1)
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = false
  tags                    = { Name = "${var.name_prefix}-provider-${count.index}" }
}

resource "aws_subnet" "consumer" {
  count                   = 2
  vpc_id                  = aws_vpc.consumer.id
  cidr_block              = cidrsubnet("10.20.0.0/16", 8, count.index + 1)
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = false
  tags                    = { Name = "${var.name_prefix}-consumer-${count.index}" }
}

# Minimal HTTP target for NLB demo using VPC Lattice-free approach:
# Use AWS-provided dummy: Network Load Balancer without targets still
# teaches PrivateLink wiring. Optional: attach instance later.

resource "aws_lb" "provider_nlb" {
  name               = "${var.name_prefix}-pl-nlb"
  internal           = true
  load_balancer_type = "network"
  subnets            = aws_subnet.provider[*].id
  tags               = { Name = "${var.name_prefix}-pl-nlb" }
}

resource "aws_lb_target_group" "tcp" {
  name        = "${var.name_prefix}-pl-tg"
  port        = 80
  protocol    = "TCP"
  vpc_id      = aws_vpc.provider.id
  target_type = "ip"
}

resource "aws_lb_listener" "tcp" {
  load_balancer_arn = aws_lb.provider_nlb.arn
  port              = 80
  protocol          = "TCP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tcp.arn
  }
}

resource "aws_vpc_endpoint_service" "this" {
  acceptance_required        = false
  network_load_balancer_arns = [aws_lb.provider_nlb.arn]
  tags                       = { Name = "${var.name_prefix}-endpoint-service" }
}

resource "aws_security_group" "vpce" {
  name        = "${var.name_prefix}-vpce-sg"
  description = "Interface endpoint SG"
  vpc_id      = aws_vpc.consumer.id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.20.0.0/16"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["10.20.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_vpc_endpoint" "consumer" {
  vpc_id              = aws_vpc.consumer.id
  service_name        = aws_vpc_endpoint_service.this.service_name
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.consumer[*].id
  security_group_ids  = [aws_security_group.vpce.id]
  private_dns_enabled = false
  tags                = { Name = "${var.name_prefix}-to-provider" }
}

# -----------------------------------------------------------------------------
# Route 53 Resolver outbound endpoint (hybrid DNS building block)
# Needs 2 subnets in different AZs + SG
# -----------------------------------------------------------------------------
resource "aws_security_group" "resolver" {
  name        = "${var.name_prefix}-resolver-sg"
  description = "Route53 Resolver endpoints"
  vpc_id      = aws_vpc.consumer.id

  ingress {
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = ["10.20.0.0/16"]
  }

  ingress {
    from_port   = 53
    to_port     = 53
    protocol    = "tcp"
    cidr_blocks = ["10.20.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_route53_resolver_endpoint" "outbound" {
  name               = "${var.name_prefix}-outbound"
  direction          = "OUTBOUND"
  security_group_ids = [aws_security_group.resolver.id]

  ip_address {
    subnet_id = aws_subnet.consumer[0].id
  }
  ip_address {
    subnet_id = aws_subnet.consumer[1].id
  }

  tags = { Name = "${var.name_prefix}-resolver-outbound" }
}

# Example forwarding rule — points at placeholder IPs (on-prem DNS).
# In real hybrid, these would be reachable via VPN/DX.
resource "aws_route53_resolver_rule" "corp" {
  name                 = "${var.name_prefix}-fwd-corp"
  domain_name          = "corp.internal."
  rule_type            = "FORWARD"
  resolver_endpoint_id = aws_route53_resolver_endpoint.outbound.id

  target_ip {
    ip = "10.255.0.10"
  }
  target_ip {
    ip = "10.255.0.11"
  }

  tags = { Name = "${var.name_prefix}-fwd-corp" }
}

resource "aws_route53_resolver_rule_association" "consumer" {
  resolver_rule_id = aws_route53_resolver_rule.corp.id
  vpc_id           = aws_vpc.consumer.id
}

output "endpoint_service_name" {
  value = aws_vpc_endpoint_service.this.service_name
}

output "consumer_vpce_id" {
  value = aws_vpc_endpoint.consumer.id
}

output "resolver_outbound_id" {
  value = aws_route53_resolver_endpoint.outbound.id
}

output "exam_note" {
  value = "PrivateLink connects consumer↔provider without VPC peering/TGW. Resolver outbound forwards corp.internal to simulated on-prem DNS IPs."
}
