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
  region = var.primary_region
  default_tags {
    tags = {
      Project     = "sap-c02-lab"
      Lab         = "01-multi-region-dr"
      Environment = "study"
      ManagedBy   = "terraform"
      AutoDestroy = "true"
    }
  }
}

provider "aws" {
  alias  = "secondary"
  region = var.secondary_region
  default_tags {
    tags = {
      Project     = "sap-c02-lab"
      Lab         = "01-multi-region-dr"
      Environment = "study"
      ManagedBy   = "terraform"
      AutoDestroy = "true"
    }
  }
}