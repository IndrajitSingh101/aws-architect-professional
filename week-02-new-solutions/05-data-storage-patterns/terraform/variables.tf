variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "name_prefix" {
  type    = string
  default = "sap-storage"
}

variable "create_ebs_example" {
  type        = bool
  description = "Creates a small encrypted gp3 volume (not attached — destroy promptly)"
  default     = false
}