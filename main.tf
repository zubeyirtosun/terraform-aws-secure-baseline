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