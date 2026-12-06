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
      Lab         = "05-cost-visibility"
      Environment = "study"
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

variable "create_demo_bucket" {
  type    = bool
  default = true
}

# Demonstrates storage classes via lifecycle (no large data uploaded)
resource "aws_s3_bucket" "lifecycle_demo" {
  count         = var.create_demo_bucket ? 1 : 0
  bucket_prefix = "${var.name_prefix}-cost-"
  force_destroy = true
}

resource "aws_s3_bucket_lifecycle_configuration" "demo" {
  count  = var.create_demo_bucket ? 1 : 0
  bucket = aws_s3_bucket.lifecycle_demo[0].id

  rule {
    id     = "tiering"
    status = "Enabled"

    filter { prefix = "data/" }

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }
    transition {
      days          = 90
      storage_class = "GLACIER"
    }
    expiration {
      days = 365
    }
  }
}

resource "aws_s3_bucket_public_access_block" "demo" {
  count                   = var.create_demo_bucket ? 1 : 0
  bucket                  = aws_s3_bucket.lifecycle_demo[0].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "lifecycle_bucket" {
  value = var.create_demo_bucket ? aws_s3_bucket.lifecycle_demo[0].bucket : null
}

output "next_steps" {
  value = "Enable cost allocation tags in Billing console for Project/Environment. Run shared/scripts/setup-budget-alert.sh."
}
