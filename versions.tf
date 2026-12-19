# Fix the Terraform version range.
# Terraform refuses to run on an older version than this.
# 1.17.3 is the version installed on this machine and it supports the `aws login` profile.
terraform {
  required_version = ">= 1.17.0"

  # Remote state: the root state lives in S3, not on this machine.
  # `use_lockfile` turns on the native S3 lock (no DynamoDB table needed).
  # Backend blocks cannot use variables, so the bucket name is written here as a literal.
  backend "s3" {
    bucket       = "secure-baseline-tfstate-61642f6bde022c983a97356a37"
    key          = "terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }

  # Declare the providers this project needs.
  # Terraform downloads them from the registry during `terraform init`.
  required_providers {
    aws = {
      source  = "hashicorp/aws" # where the provider come from
      version = "~> 6.0"        # Allow 6.x but not 7.x. 6.23+ supports `aws login`.
    }
  }
}

# Configure the AWS provider.
# Region is fixed so every resource goes to Stockholm (eu-north-1).
# Credentials come from the profile created by `aws login` (no keys in code).
provider "aws" {
  region = var.aws_region
}