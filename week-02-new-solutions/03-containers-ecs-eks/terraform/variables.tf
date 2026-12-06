variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "name_prefix" {
  type    = string
  default = "sap-ecs"
}

variable "allowed_cidr" {
  type    = string
  default = "0.0.0.0/0"
}

variable "desired_count" {
  type    = number
  default = 1
}