variable "project" {
  description = "Project value used in the Project tag"
  type        = string
}

variable "bucket_prefix" {
  description = "Prefix for the S3 bucket name"
  type        = string
  default     = "secure-baseline-"
}