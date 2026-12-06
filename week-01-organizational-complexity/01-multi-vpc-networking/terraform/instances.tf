# Optional t4g.nano instances for connectivity tests via SSM Session Manager

data "aws_ssm_parameter" "al2023_arm" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-arm64"
}

resource "aws_iam_role" "ssm_ec2" {
  count = var.enable_test_instances ? 1 : 0
  name  = "${var.name_prefix}-ssm-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  count      = var.enable_test_instances ? 1 : 0
  role       = aws_iam_role.ssm_ec2[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ssm" {
  count = var.enable_test_instances ? 1 : 0
  name  = "${var.name_prefix}-ssm-profile"
  role  = aws_iam_role.ssm_ec2[0].name
}

resource "aws_security_group" "icmp" {
  for_each = var.enable_test_instances ? var.vpcs : {}

  name        = "${var.name_prefix}-${each.key}-icmp"
  description = "Allow ICMP between lab VPCs + egress"
  vpc_id      = aws_vpc.spokes[each.key].id

  ingress {
    description = "ICMP from lab CIDRs"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [for v in var.vpcs : v.cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name_prefix}-${each.key}-icmp" }
}

resource "aws_instance" "test" {
  for_each = var.enable_test_instances ? var.vpcs : {}

  ami                    = data.aws_ssm_parameter.al2023_arm.value
  instance_type          = "t4g.nano"
  subnet_id              = aws_subnet.public[each.key].id
  vpc_security_group_ids = [aws_security_group.icmp[each.key].id]
  iam_instance_profile   = aws_iam_instance_profile.ssm[0].name

  metadata_options {
    http_tokens = "required"
  }

  tags = { Name = "${var.name_prefix}-${each.key}-test" }
}
