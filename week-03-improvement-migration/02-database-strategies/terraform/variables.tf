variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "name_prefix" {
  type    = string
  default = "sap-db"
}

variable "enable_rds" {
  type        = bool
  description = "Creates db.t4g.micro MySQL (cost warning — keep false for study)"
  default     = false
}