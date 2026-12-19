variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  default     = "eu-north-1"
}

variable "project" {
  description = "Project value used in the Project tag"
  type        = string
  default     = "terraform-aws-secure-baseline"
}