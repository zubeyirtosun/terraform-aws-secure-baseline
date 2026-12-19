output "bucket_name" {
  description = "Name of the baseline S3 bucket"
  value       = aws_s3_bucket.baseline.id
}

output "bucket_arn" {
  description = "ARN of the baseline S3 bucket"
  value       = aws_s3_bucket.baseline.arn
}