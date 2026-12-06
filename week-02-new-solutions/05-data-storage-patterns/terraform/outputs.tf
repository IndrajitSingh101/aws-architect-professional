output "s3_bucket_name" {
  value = aws_s3_bucket.data.bucket
}

output "efs_id" {
  value = aws_efs_file_system.shared.id
}

output "ebs_volume_id" {
  value = try(aws_ebs_volume.example[0].id, null)
}