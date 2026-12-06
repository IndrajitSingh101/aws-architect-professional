resource "aws_s3_bucket" "architecture_artifacts" {
  bucket_prefix = "${var.name_prefix}-landing-zone-"
  force_destroy = true
}

resource "aws_s3_bucket_versioning" "architecture_artifacts" {
  bucket = aws_s3_bucket.architecture_artifacts.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "architecture_artifacts" {
  bucket = aws_s3_bucket.architecture_artifacts.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}