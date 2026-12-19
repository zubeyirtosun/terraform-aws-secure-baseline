# terraform-aws-secure-baseline

A learning project that builds a secure AWS baseline with Terraform. It starts with small resources and grows into a small set of reusable modules: network, least-privilege IAM and remote state.

## Status

Week 4: Terraform repo v1 is done. The baseline is split into three modules (`modules/network`, `modules/storage`, `modules/iam`) and the root only calls them and exposes outputs. Terraform state lives in S3 with a native S3 lock. The full stack was applied, checked in AWS and destroyed in eu-north-1. No lab resources are left running; only the state bucket remains.

> Work in progress. This repository is private until Week 12.

## Goals

- Create and destroy AWS resources with Terraform, and understand state and plans.
- Use secure defaults: least-privilege IAM roles and encrypted storage.
- Keep Terraform state in remote storage (S3 native lock), not on a laptop.
- Write clear docs so another person can run the code.

## Roadmap

| Week | Focus | Status |
| :--- | :--- | :--- |
| 1 | Terraform basics: HCL, provider, state, plan/apply/destroy; first resource | Done |
| 2 | AWS VPC: VPC, public/private subnets, internet gateway, route tables, security groups + architecture diagram | Done |
| 3 | Least-privilege IAM role; S3 remote state with native S3 lock | Done |
| 4 | Modules, variables, outputs; usage steps, apply/destroy runbook, design note | Done |

Later weeks (5–8) add a GitHub Actions CI pipeline with security checks (fmt, validate, plan).

## Prerequisites

- Terraform 1.17.3
- AWS CLI 2.44.0 with `aws login --region eu-north-1`
- AWS Free plan account, region eu-north-1 (Stockholm)

## Project layout

- `main.tf`: calls the `network`, `storage` and `iam` modules.
- `variables.tf`: root inputs (`aws_region`, `project`).
- `outputs.tf`: IDs and names of the resources the modules create.
- `modules/network`: VPC, 2 public and 2 private subnets, internet gateway, public route table, baseline security group (HTTPS outbound only).
- `modules/storage`: S3 bucket with versioning, AES256 encryption and public access block.
- `modules/iam`: EC2 read-only role, inline policy for the bucket and instance profile.
- `bootstrap/`: creates the state bucket once. It is not removed by lab `destroy` runs.
- `docs/`: architecture diagram and design notes.

## Cost and safety

- The AWS Free plan credit is used. Region is `eu-north-1`.
- Run `terraform destroy` after every lab. Resources left running use the credit.
- Expensive resources (NAT Gateway, EKS, EC2) are not part of the early weeks. When they appear, they are listed here.
- The baseline has no NAT gateway: private subnets have no route to the internet. It also creates no EC2 instances or other machines.
- Terraform state and `.tfvars` files are not committed. `.terraform.lock.hcl` is committed.
- No real secrets or account IDs belong in this repository.

## Usage

1. Sign in to AWS (the session is temporary; repeat this when it expires):

   ```bash
   aws login --region eu-north-1
   ```

2. Prepare the working directory. The state bucket already exists in `bootstrap/`; run the commands below in the repository root:

   ```bash
   terraform init
   terraform fmt -check -recursive
   terraform validate
   terraform plan
   ```

   `terraform plan` should show 19 resources to add (12 network, 4 storage, 3 IAM).

3. Create the resources, look at the outputs and check them in AWS:

   ```bash
   terraform apply
   ```

4. Remove all lab resources when you are done:

   ```bash
   terraform destroy
   ```

   `terraform destroy` removes the 19 resources. The state bucket (`secure-baseline-tfstate-...`) and its `terraform.tfstate` object stay, so the next run starts from the same state.

See `docs/runbook.md` for the full apply/destroy steps and `docs/design.md` for the design decisions.
