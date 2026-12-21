# Runbook — Apply and Destroy

Step-by-step guide to create, check and remove the baseline in AWS (`eu-north-1`).

## What this runbook does

- Creates 19 resources: 12 in `modules/network`, 4 in `modules/storage`, 3 in `modules/iam`.
- Keeps Terraform state in the S3 bucket created by `bootstrap/`. The state bucket is not part of the 19 resources and stays after `destroy`, together with the GitHub OIDC provider and the CI role `secure-baseline-ci-plan` (also created by `bootstrap/`).
- Uses the AWS Free plan credit. Run `destroy` when the lab is done.

## Before you start

- Terraform 1.17.3 installed (`terraform version`).
- AWS CLI 2.44.0 installed (`aws --version`).
- AWS session started in the terminal:

  ```bash
  aws login --region eu-north-1
  ```

- Working folder is the repository root (the folder with `main.tf` and `versions.tf`).
- The state bucket exists. If it was deleted, recreate it in `bootstrap/` first (`terraform init && terraform apply` in that folder).

## 1. Prepare Terraform

```bash
terraform init
```

Run this again after a provider or module change.

## 2. Check the code

```bash
terraform fmt -check -recursive
terraform validate
```

Both must pass with no output or `Success! The configuration is valid.`

## 3. Review the plan

```bash
terraform plan
```

Expected result after a fresh destroy: `Plan: 19 to add, 0 to change, 0 to destroy.`

If the plan shows `destroy` or `replace` for resources you did not expect, stop and read the output before you continue.

## 4. Create the resources

```bash
terraform apply
```

Type `yes` when asked. Expected result: `Apply complete! Resources: 19 added, 0 changed, 0 destroyed.` and 6 outputs.

## 5. Check the resources in AWS (optional)

```bash
aws ec2 describe-vpcs --region eu-north-1 --filters Name=tag:Name,Values=secure-baseline-vpc --query "Vpcs[].VpcId" --output text
aws ec2 describe-subnets --region eu-north-1 --filters "Name=tag:Project,Values=terraform-aws-secure-baseline" --query "Subnets[].[Tags[?Key=='Name'].Value|[0],CidrBlock,AvailabilityZone,MapPublicIpOnLaunch]" --output table
aws s3api list-buckets --query "Buckets[?starts_with(Name, 'secure-baseline-')].Name" --output text
aws iam list-roles --query "Roles[?starts_with(RoleName, 'secure-baseline-')].RoleName" --output text
aws iam list-instance-profiles --query "InstanceProfiles[?starts_with(InstanceProfileName, 'secure-baseline-')].InstanceProfileName" --output text
```

Expected: one VPC, 4 subnets (public ones with public IP on launch, private ones without), two `secure-baseline-*` buckets (the baseline bucket and the state bucket), two roles (`secure-baseline-ec2-readonly` from the baseline and `secure-baseline-ci-plan` from `bootstrap/`) and one instance profile.

Do not paste ARNs with the account ID into public notes or chat.

## 6. Remove the resources

```bash
terraform destroy
```

Type `yes` when asked. Expected result: `Destroy complete! Resources: 19 destroyed.`

This removes the baseline bucket with its objects, the VPC and network, and the IAM role, policy and instance profile. The state bucket, the GitHub OIDC provider and the `secure-baseline-ci-plan` role belong to `bootstrap/` and stay.

## 7. Verify the cleanup

```bash
aws ec2 describe-vpcs --region eu-north-1 --filters Name=tag:Name,Values=secure-baseline-vpc --query "Vpcs[].VpcId" --output text
aws ec2 describe-subnets --region eu-north-1 --filters "Name=tag:Project,Values=terraform-aws-secure-baseline" --query "Subnets[].SubnetId" --output text
aws s3api list-buckets --query "Buckets[?starts_with(Name, 'secure-baseline-')].Name" --output text
aws iam list-roles --query "Roles[?starts_with(RoleName, 'secure-baseline-')].RoleName" --output text
aws iam list-instance-profiles --query "InstanceProfiles[?starts_with(InstanceProfileName, 'secure-baseline-')].InstanceProfileName" --output text
```

Expected: VPC, subnet and instance profile lines are empty. The role line shows only `secure-baseline-ci-plan` (it belongs to `bootstrap/` and stays). The bucket line shows only the state bucket (`secure-baseline-tfstate-...`). The state object is an empty state:

```bash
aws s3api list-objects-v2 --bucket <state-bucket-name> --region eu-north-1 --query "Contents[].[Key,Size]" --output text
```

Expected: `terraform.tfstate  181`. `terraform state list` is empty.

## Troubleshooting

- `ExpiredToken` or an authentication error: run `aws login --region eu-north-1` again, then repeat the command.
- Terraform asks to run `init` after a module change: run `terraform init`.
- State lock error: another Terraform command is still running, or a lock file stayed in the state bucket. Wait, then run the command again. Never delete the state bucket to fix a lock.
- The plan shows unexpected changes: do not apply. Read the plan output and compare with the last change.
- `destroy` fails on the bucket because it is not empty: check that Terraform is removing the baseline bucket, not the state bucket.
- The CI `plan` job fails at `Sign in to AWS with OIDC` with `Not authorized to perform sts:AssumeRoleWithWebIdentity`: the role trust policy does not match the token `sub`. GitHub writes `sub` with immutable IDs (`repo:owner@owner-id/repo@repo-id:ref:refs/heads/main`). Read the `sub` in the CloudTrail `AssumeRoleWithWebIdentity` event, set `github_repo` in `bootstrap/oidc.tf` to that value and run `terraform apply` in `bootstrap/`.
