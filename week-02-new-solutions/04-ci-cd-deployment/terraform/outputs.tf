output "artifacts_bucket" {
  value = aws_s3_bucket.artifacts.bucket
}

output "codebuild_project" {
  value = aws_codebuild_project.hello.name
}

output "codepipeline_name" {
  value = aws_codepipeline.stub.name
}