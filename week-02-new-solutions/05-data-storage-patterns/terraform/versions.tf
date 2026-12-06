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
      Lab         = "05-data-storage-patterns"
      Environment = "study"
      ManagedBy   = "terraform"
      AutoDestroy = "true"
    }
  }
}