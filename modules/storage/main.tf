# Baseline S3 bucket. Terraform adds a random suffix because S3 names are global.
resource "aws_s3_bucket" "baseline" {
  bucket_prefix = var.bucket_prefix

  tags = {
    Project   = var.project
    ManagedBy = "terraform"
  }
}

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