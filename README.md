# terraform-aws-secure-baseline

A learning project that builds a secure AWS baseline with Terraform. It starts with small resources and grows into a small set of reusable modules: network, least-privilege IAM and remote state.

## Status

Week 1: Terraform basics done. The repository has a first S3 bucket definition. The bucket was created, checked and destroyed in eu-north-1. No AWS resources are left running.

> Work in progress. This repository is private until Week 12.

## Goals

- Create and destroy AWS resources with Terraform, and understand state and plans.
- Use secure defaults: least-privilege IAM roles and encrypted storage.
- Keep Terraform state in remote storage (S3 + DynamoDB lock), not on a laptop.
- Write clear docs so another person can run the code.

## Roadmap

| Week | Focus | Status |
| :--- | :--- | :--- |
| 1 | Terraform basics: HCL, provider, state, plan/apply/destroy; first resource | Done |
| 2 | AWS VPC: VPC, public/private subnets, internet gateway, route tables, security groups + architecture diagram | Planned |
| 3 | Least-privilege IAM role; S3 remote state + DynamoDB lock | Planned |
| 4 | Modules, variables, outputs; usage steps, apply/destroy runbook, design note | Planned |

Later weeks (5–8) add a GitHub Actions CI pipeline with security checks (fmt, validate, plan).

## Prerequisites

- Terraform 1.17.3
- AWS CLI 2.44.0 with `aws login --region eu-north-1`
- AWS Free plan account, region eu-north-1 (Stockholm)

## Cost and safety

- The AWS Free plan credit is used. Region is `eu-north-1`.
- Run `terraform destroy` after every lab. Resources left running use the credit.
- Expensive resources (NAT Gateway, EKS, EC2) are not part of the early weeks. When they appear, they are listed here.
- Terraform state and `.tfvars` files are not committed. `.terraform.lock.hcl` is committed.
- No real secrets or account IDs belong in this repository.

## Usage

Will be added in Week 4.
