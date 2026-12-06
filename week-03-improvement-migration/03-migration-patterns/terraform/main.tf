data "aws_caller_identity" "current" {}

# Migration Hub home region is set once per account in the console/API (no Terraform resource in aws provider).
# This parameter documents the intended home region for your portfolio tracker.
resource "aws_ssm_parameter" "migration_hub_home_region" {
  name  = "/${var.name_prefix}/migration-hub/home-region"
  type  = "String"
  value = var.aws_region
}

resource "aws_s3_bucket" "datasync_target" {
  bucket_prefix = "${var.name_prefix}-datasync-"
  force_destroy = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "datasync_target" {
  bucket = aws_s3_bucket.datasync_target.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_iam_role" "datasync_s3" {
  name = "${var.name_prefix}-datasync-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "datasync.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "datasync_s3" {
  name = "${var.name_prefix}-datasync-s3-policy"
  role = aws_iam_role.datasync_s3.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetBucketLocation",
          "s3:ListBucket",
          "s3:ListBucketMultipartUploads",
          "s3:AbortMultipartUpload",
          "s3:DeleteObject",
          "s3:GetObject",
          "s3:ListMultipartUploadParts",
          "s3:PutObject",
          "s3:GetObjectTagging",
          "s3:PutObjectTagging"
        ]
        Resource = [
          aws_s3_bucket.datasync_target.arn,
          "${aws_s3_bucket.datasync_target.arn}/*"
        ]
      }
    ]
  })
}