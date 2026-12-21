# GitHub Actions OIDC: lets the CI plan job assume a read-only role without AWS keys.

# GitHub puts the numeric owner and repository IDs in the OIDC subject claim
# (immutable format), for example:
# repo:zubeyirtosun@107881139/terraform-aws-secure-baseline@1498082541:ref:refs/heads/main
# The plain owner/name form does not match.
variable "github_repo" {
  description = "GitHub repository that may assume the CI plan role, as owner@id/name@id from the OIDC subject"
  type        = string
  default     = "zubeyirtosun@107881139/terraform-aws-secure-baseline@1498082541"
}

# GitHub's OIDC provider. GitHub issues a short-lived token for each workflow run.
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]

  tags = {
    Name      = "secure-baseline-github-oidc"
    Project   = "terraform-aws-secure-baseline"
    ManagedBy = "terraform"
  }
}

# Who may assume the role: workflow runs of this repository on main or in a pull request.
data "aws_iam_policy_document" "ci_plan_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "repo:${var.github_repo}:ref:refs/heads/main",
        "repo:${var.github_repo}:pull_request",
      ]
    }
  }
}

resource "aws_iam_role" "ci_plan" {
  name               = "secure-baseline-ci-plan"
  assume_role_policy = data.aws_iam_policy_document.ci_plan_assume.json

  tags = {
    Name      = "secure-baseline-ci-plan"
    Project   = "terraform-aws-secure-baseline"
    ManagedBy = "terraform"
  }
}

# What the role may do: read the root state and the availability zones for the plan.
data "aws_iam_policy_document" "ci_plan_read" {
  statement {
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation",
      "s3:GetBucketVersioning",
    ]
    resources = [aws_s3_bucket.state.arn]
  }

  statement {
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.state.arn}/*"]
  }

  statement {
    effect    = "Allow"
    actions   = ["ec2:DescribeAvailabilityZones"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "ci_plan" {
  name   = "baseline-ci-plan-readonly"
  role   = aws_iam_role.ci_plan.id
  policy = data.aws_iam_policy_document.ci_plan_read.json
}

output "plan_role_arn" {
  description = "ARN of the read-only role for the GitHub Actions plan job (set as repository variable AWS_PLAN_ROLE_ARN)"
  value       = aws_iam_role.ci_plan.arn
}
