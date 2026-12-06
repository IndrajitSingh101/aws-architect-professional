output "migration_hub_home_region" {
  value = aws_ssm_parameter.migration_hub_home_region.value
}

output "datasync_bucket" {
  value = aws_s3_bucket.datasync_target.bucket
}

output "datasync_role_arn" {
  value = aws_iam_role.datasync_s3.arn
}