data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  az = data.aws_availability_zones.available.names[0]
}

resource "aws_vpc" "this" {
  count = var.enable_rds ? 1 : 0

  cidr_block           = "10.80.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "${var.name_prefix}-vpc" }
}

resource "aws_subnet" "db" {
  count = var.enable_rds ? 1 : 0

  vpc_id            = aws_vpc.this[0].id
  cidr_block        = "10.80.2.0/24"
  availability_zone = local.az
  tags              = { Name = "${var.name_prefix}-db" }
}

resource "aws_db_subnet_group" "this" {
  count      = var.enable_rds ? 1 : 0
  name       = "${var.name_prefix}-db-subnets"
  subnet_ids = [aws_subnet.db[0].id]
}

resource "aws_security_group" "rds" {
  count = var.enable_rds ? 1 : 0

  name   = "${var.name_prefix}-rds-sg"
  vpc_id = aws_vpc.this[0].id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "lab" {
  count = var.enable_rds ? 1 : 0

  identifier              = "${var.name_prefix}-mysql"
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t4g.micro"
  allocated_storage       = 20
  username                = "labadmin"
  manage_master_user_password = true
  db_subnet_group_name    = aws_db_subnet_group.this[0].name
  vpc_security_group_ids  = [aws_security_group.rds[0].id]
  skip_final_snapshot     = true
  deletion_protection     = false
  publicly_accessible     = false
  multi_az                = false
}

resource "aws_dynamodb_table" "orders" {
  name         = "${var.name_prefix}-orders"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "pk"
  range_key    = "sk"

  attribute {
    name = "pk"
    type = "S"
  }

  attribute {
    name = "sk"
    type = "S"
  }

  point_in_time_recovery {
    enabled = true
  }

  server_side_encryption {
    enabled = true
  }

  tags = { Name = "${var.name_prefix}-orders" }
}