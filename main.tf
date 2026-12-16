# First resource: an S3 bucket.
# This is a low-cost resource, so it is safe for the first apply/destroy test.

resource "aws_s3_bucket" "baseline" {

  # `bucket_prefix` makes Terraform add a random suffix to the name.
  # S3 bucket names must be globally unique in the world.
  # Rules: lowercase letters, numbers and hyphens only; max 37 chars for a prefix.

  bucket_prefix = "secure-baseline-"

  # Tags help you find the resource in AWS and track cost.
  # `ManagedBy` makes clear that Terraform owns this resource, not a person.

  tags = {
    Project   = "terraform-aws-secure-baseline"
    ManagedBy = "terraform"
  }
}

# Security settings for the baseline bucket.
# In AWS these are separate API calls, so Terraform uses separate resources.
# The bucket itself is not replaced when one of these settings changes.

# Keep old object versions, so a deleted or overwritten file can be recovered.
resource "aws_s3_bucket_versioning" "baseline" {
  bucket = aws_s3_bucket.baseline.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Encrypt objects at rest (SSE-S3, no extra cost).
resource "aws_s3_bucket_server_side_encryption_configuration" "baseline" {
  bucket = aws_s3_bucket.baseline.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# The bucket must never be public.
resource "aws_s3_bucket_public_access_block" "baseline" {
  bucket = aws_s3_bucket.baseline.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}