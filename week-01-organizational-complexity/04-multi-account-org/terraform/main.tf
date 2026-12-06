# Single-account simulation of multi-account personas via IAM roles.
# Safe for study accounts — does NOT create AWS Organizations.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project     = "sap-c02-lab"
      Lab         = "04-multi-account-org"
      ManagedBy   = "terraform"
      AutoDestroy = "true"
    }
  }
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "name_prefix" {
  type    = string
  default = "sap-lab"
}

data "aws_caller_identity" "current" {}

locals {
  personas = {
    log_archive = {
      description = "Simulates Log Archive account role — write-only logs"
      actions     = ["s3:PutObject", "s3:GetBucketLocation"]
    }
    audit = {
      description = "Simulates Audit account — read security findings"
      actions     = ["guardduty:Get*", "guardduty:List*", "securityhub:Get*", "securityhub:List*"]
    }
    network = {
      description = "Simulates Network account — TGW admin subset"
      actions     = ["ec2:*TransitGateway*", "ram:*"]
    }
  }
}

resource "aws_iam_role" "persona" {
  for_each = local.personas

  name = "${var.name_prefix}-persona-${each.key}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
      Action    = "sts:AssumeRole"
      Condition = {
        Bool = { "aws:MultiFactorAuthPresent" = "true" }
      }
    }]
  })
}

resource "aws_iam_role_policy" "persona" {
  for_each = local.personas
  name     = "${each.key}-policy"
  role     = aws_iam_role.persona[each.key].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = each.value.actions
      Resource = "*"
    }]
  })
}

# Permission boundary ≈ SCP ceiling for a workload role
resource "aws_iam_policy" "workload_boundary" {
  name = "${var.name_prefix}-workload-boundary"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowMost"
        Effect   = "Allow"
        Action   = "*"
        Resource = "*"
      },
      {
        Sid      = "DenyOrgEscape"
        Effect   = "Deny"
        Action   = ["organizations:*", "account:CloseAccount"]
        Resource = "*"
      },
      {
        Sid      = "DenyIamUsers"
        Effect   = "Deny"
        Action   = ["iam:CreateUser", "iam:CreateAccessKey"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role" "workload" {
  name = "${var.name_prefix}-workload-app"
  permissions_boundary = aws_iam_policy.workload_boundary.arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

output "persona_role_arns" {
  value = { for k, r in aws_iam_role.persona : k => r.arn }
}

output "workload_role_arn" {
  value = aws_iam_role.workload.arn
}

output "note" {
  value = "Assume persona roles (with MFA) to feel cross-account boundaries. Attach SCPs only in a real Organization."
}
