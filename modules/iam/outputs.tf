output "role_name" {
  description = "Name of the EC2 read-only IAM role"
  value       = aws_iam_role.ec2_readonly.name
}

output "role_arn" {
  description = "ARN of the EC2 read-only IAM role"
  value       = aws_iam_role.ec2_readonly.arn
}

output "instance_profile_name" {
  description = "Name of the EC2 instance profile"
  value       = aws_iam_instance_profile.ec2_readonly.name
}