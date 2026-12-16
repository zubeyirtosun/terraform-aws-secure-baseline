# State bucket: stores the Terraform state for the root configuration.
# Created once and kept for the whole project.
resource "aws_s3_bucket" "state" {
  bucket_prefix = "secure-baseline-tfstate-"

  tags = {
    Name      = "secure-baseline-tfstate"
    Project   = "terraform-aws-secure-baseline"
    ManagedBy = "terraform"
  }
}

# Keep old state versions, so a bad write or a deleted state can be recovered.
resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Encrypt the state at rest (SSE-S3, no extra cost).
resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# The state bucket must never be public.
resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "state_bucket_name" {
  description = "Name of the S3 bucket that stores the root Terraform state"
  value       = aws_s3_bucket.state.id
}