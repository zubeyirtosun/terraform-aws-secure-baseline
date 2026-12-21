# Design note — Secure Terraform AWS baseline

One page on the main choices, their cost and their trade-offs. Region: `eu-north-1`. All resources are in three modules (`network`, `storage`, `iam`); the root only calls them and exposes outputs.

## Network: VPC with two public and two private subnets

- One VPC `10.0.0.0/16`: enough space for /24 subnets and later growth.
- Two availability zones (`eu-north-1a`, `eu-north-1b`). Each zone has one public subnet and one private subnet. If one zone fails, the other one still works.
- Public subnets (`10.0.1.0/24`, `10.0.2.0/24`) have a route to the internet gateway (`0.0.0.0/0 → igw`) and public IP on launch. They are for resources that must be reachable from the internet.
- Private subnets (`10.0.11.0/24`, `10.0.12.0/24`) use the main route table only (`local`). They have no internet route and no public IP. They are for databases and internal workloads that must not be reachable from outside.

**Why private subnets:** most workloads should not be reachable from the internet. Without a route and a public IP, a mistake in a security group cannot expose them directly.

**Trade-off:** private subnets have no outbound internet either. Updates and package installs need a NAT gateway or VPC endpoints. Both cost money or add complexity, so they are not in this baseline.

## Security group: closed inbound, HTTPS outbound only

- No inbound rules: nothing can connect in.
- One outbound rule: TCP 443 to `0.0.0.0/0`. If a workload needs another destination or port, the rule is added on purpose.
- No NAT gateway, no EC2 instances: this keeps the lab at zero cost. The security group is ready for later workloads.

## Storage: S3 bucket with secure defaults

- Versioning on: a deleted or overwritten object can be recovered.
- AES256 encryption at rest (SSE-S3, no extra cost).
- Public access block: all four settings on. The bucket can never be public.
- Bucket name uses `bucket_prefix`, so Terraform adds a random suffix. S3 names are global, and this avoids name collisions.

**Trade-off:** versioning keeps old object versions and they count toward storage cost. For a small lab bucket this is very cheap. A lifecycle rule can delete old versions later if needed.

## IAM: read-only role for EC2

- The role can be assumed only by the EC2 service (`ec2.amazonaws.com`).
- The inline policy allows `s3:ListBucket` on the bucket and `s3:GetObject` on its objects. Nothing else: no write, no delete, no other bucket.
- An instance profile connects the role to EC2 instances.
- The bucket ARN is passed into the IAM module from the storage module (`bucket_arn = module.storage.bucket_arn`). The IAM module does not hard-code the bucket name.

**Trade-off:** the role is read-only, so a future workload that must write to the bucket needs a new policy. That is intentional: add permissions only when a workload needs them.

## Remote state: S3 with native lock

- Terraform state lives in a separate S3 bucket (`bootstrap/`), with versioning, encryption and public access block. Its own state stays local in `bootstrap/` (gitignored).
- `use_lockfile = true` turns on the native S3 lock. Terraform writes a lock file during an operation and removes it afterwards. No DynamoDB table is needed.
- **Why native lock:** fewer resources, less setup and no extra table to secure. Terraform 1.11+ supports it; the DynamoDB lock is deprecated.

**Trade-off:** the state bucket cannot be managed by the root configuration (state would depend on itself). It is created once in `bootstrap/` and stays across lab destroys.

## CI: GitHub Actions with OIDC

- `.github/workflows/terraform.yml` has two jobs: `fmt-validate` (fmt, init without backend, validate; no AWS access) and `plan` (init, plan with the remote state).
- `plan` signs in with GitHub OIDC (`id-token: write`). GitHub issues a short-lived token for this repository, and AWS STS exchanges it for a temporary role session. No long-lived AWS access keys are stored in GitHub.
- The OIDC provider and the role `secure-baseline-ci-plan` live in `bootstrap/` and stay across lab destroys. The trust policy accepts only tokens for this repository on `main` or in a pull request. The `sub` condition uses the immutable GitHub owner and repository IDs (`owner@id/repo@id`), so a rename or transfer cannot break or widen it.
- The role policy is read-only: list and read the state bucket and its objects, and `ec2:DescribeAvailabilityZones` (Terraform reads it during plan). With no lab resources in state, the plan shows the 19 resources to add.
- If the repository variable `AWS_PLAN_ROLE_ARN` is unset, the `plan` job is skipped and the workflow stays green.

**Why OIDC:** short-lived credentials beat stored access keys. Nothing long-lived sits in repository secrets.

**Trade-off:** `plan` needs read access to the state bucket, so the CI role is a real IAM principal to protect. It cannot change AWS resources.

## Cost

| Resource | Cost |
| :--- | :--- |
| VPC, subnets, internet gateway, route tables, security group | free |
| IAM role, policy, instance profile | free |
| GitHub OIDC provider, CI role, Actions on a private repository | free |
| S3 buckets (empty or a few KB of state) | a few cents at most |
| NAT gateway, EC2, EKS | not used |

Run `terraform destroy` after every lab. Only the state bucket, the OIDC provider and the CI role remain.
