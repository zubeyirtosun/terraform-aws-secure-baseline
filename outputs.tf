output "vpc_id" {
  description = "ID of the VPC"
  value       = module.network.vpc_id
}

output "baseline_bucket_name" {
  description = "Name of the baseline S3 bucket"
  value       = module.storage.bucket_name
}

output "bucket_arn" {
  description = "ARN of the baseline S3 bucket"
  value       = module.storage.bucket_arn
}

output "ec2_role_name" {
  description = "Name of the EC2 read-only IAM role"
  value       = module.iam.role_name
}

output "ec2_role_arn" {
  description = "ARN of the EC2 read-only IAM role"
  value       = module.iam.role_arn
}

output "ec2_instance_profile_name" {
  description = "Name of the EC2 instance profile"
  value       = module.iam.instance_profile_name
}