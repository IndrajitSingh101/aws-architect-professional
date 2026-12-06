variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}

variable "name_prefix" {
  type        = string
  description = "Resource name prefix"
  default     = "sap-ha-web"
}

variable "allowed_cidr" {
  type        = string
  description = "CIDR allowed to reach the ALB (use your public IP/32)"
  default     = "0.0.0.0/0"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type (t4g.nano is cost-safe ARM)"
  default     = "t4g.nano"
}

variable "asg_min_size" {
  type    = number
  default = 1
}

variable "asg_max_size" {
  type    = number
  default = 2
}

variable "asg_desired_capacity" {
  type    = number
  default = 1
}