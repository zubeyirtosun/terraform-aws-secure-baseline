# Trust policy: EC2 instances are allowed to assume this role.
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    sid     = "EC2AssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# The role an EC2 instance runs with.
resource "aws_iam_role" "ec2_readonly" {
  name               = "secure-baseline-ec2-readonly"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Project   = "terraform-aws-secure-baseline"
    ManagedBy = "terraform"
  }
}

# Permission policy: read-only on the baseline bucket, nothing else.
# ListBucket works on the bucket, GetObject works on the objects inside it.
data "aws_iam_policy_document" "baseline_bucket_readonly" {
  statement {
    sid       = "ListBaselineBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.baseline.arn]
  }

  statement {
    sid       = "ReadBaselineObjects"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.baseline.arn}/*"]
  }
}

resource "aws_iam_role_policy" "ec2_readonly_s3" {
  name   = "baseline-bucket-readonly"
  role   = aws_iam_role.ec2_readonly.id
  policy = data.aws_iam_policy_document.baseline_bucket_readonly.json
}

# Instance profile: the bridge that lets EC2 use the role.
resource "aws_iam_instance_profile" "ec2_readonly" {
  name = "secure-baseline-ec2-readonly"
  role = aws_iam_role.ec2_readonly.name

  tags = {
    Project   = "terraform-aws-secure-baseline"
    ManagedBy = "terraform"
  }
}