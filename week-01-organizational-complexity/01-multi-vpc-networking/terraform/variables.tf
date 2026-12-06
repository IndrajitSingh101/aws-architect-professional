variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "name_prefix" {
  type    = string
  default = "sap-lab"
}

variable "allowed_cidr" {
  description = "Your public IP /32 for SSH (if using SSH). Prefer SSM — then this can stay unused."
  type        = string
  default     = "127.0.0.1/32"
}

variable "enable_test_instances" {
  description = "Launch tiny instances for ping tests. Uses SSM (no SSH needed)."
  type        = bool
  default     = true
}

variable "vpcs" {
  description = "Spoke VPC definitions"
  type = map(object({
    cidr = string
  }))
  default = {
    shared  = { cidr = "10.0.0.0/16" }
    prod    = { cidr = "10.1.0.0/16" }
    nonprod = { cidr = "10.2.0.0/16" }
  }
}
