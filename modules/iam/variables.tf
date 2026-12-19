variable "project" {
  description = "Project value used in the Project tag"
  type        = string
}

variable "bucket_arn" {
  description = "ARN of the S3 bucket the role can read"
  type        = string
}

variable "role_name" {
  description = "Name of the IAM role and instance profile"
  type        = string
  default     = "secure-baseline-ec2-readonly"
}

variable "policy_name" {
  description = "Name of the inline read-only policy"
  type        = string
  default     = "baseline-bucket-readonly"
}