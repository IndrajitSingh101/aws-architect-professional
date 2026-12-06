variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "name_prefix" {
  type    = string
  default = "sap-observe"
}

variable "alarm_email" {
  type        = string
  description = "Optional email for SNS subscription (confirm in inbox)"
  default     = ""
}