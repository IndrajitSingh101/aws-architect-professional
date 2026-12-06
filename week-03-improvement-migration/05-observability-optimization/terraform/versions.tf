terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.4"
    }
  }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project     = "sap-c02-lab"
      Lab         = "05-observability-optimization"
      Environment = "study"
      ManagedBy   = "terraform"
      AutoDestroy = "true"
    }
  }
}