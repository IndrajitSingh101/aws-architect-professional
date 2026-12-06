variable "aws_region" {
  description = "Primary AWS region for labs"
  type        = string
  default     = "us-east-1"
}

variable "aws_secondary_region" {
  description = "Secondary region for DR labs"
  type        = string
  default     = "us-west-2"
}

variable "name_prefix" {
  description = "Prefix for all resource names"
  type        = string
  default     = "sap-lab"
}

variable "default_tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default = {
    Project     = "sap-c02-lab"
    Environment = "study"
    ManagedBy   = "terraform"
    AutoDestroy = "true"
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = var.default_tags
  }
}

# Alias for multi-region / DR labs
provider "aws" {
  alias  = "secondary"
  region = var.aws_secondary_region

  default_tags {
    tags = var.default_tags
  }
}
