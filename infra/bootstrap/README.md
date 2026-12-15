# infra/bootstrap

This Terraform config creates the things the main config and CI depend on:

- A $3 monthly AWS Budgets cost budget with email alerts at 80% and 100% of actual spend.
- The S3 bucket that will hold the main config's Terraform state (versioned, private, encrypted).
- The GitHub OIDC identity provider and the `live-match-feed-github-ci` IAM role, which only workflows from this repo can assume.

The football-data.org API key is not here. It is an SSM `SecureString` created by hand with the CLI, so it never reaches the repo or the state file.

## Run it

Everything runs from your laptop with your personal AWS profile.

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and fill in your own values. The real file is gitignored.
2. Check which account you are signed in to: `AWS_PROFILE=joe-personal aws sts get-caller-identity`
3. `AWS_PROFILE=joe-personal terraform init`, then `plan`, then `apply`.
`allowed_account_ids` in `providers.tf` makes Terraform refuse to run against any other account.

## State is local

This config keeps its state in `terraform.tfstate` in this folder. The file is gitignored, so it exists only on the laptop that ran `apply`.

If you lose it, the resources still exist in AWS. Re-create the state by importing the 7 resources into a fresh `terraform init`. Check each ID format in the AWS provider docs before you run it.

| Resource | Import ID |
|---|---|
| `aws_budgets_budget.monthly_cost` | `<account id>:monthly-cost` |
| `aws_s3_bucket.tfstate` | the bucket name |
| `aws_s3_bucket_public_access_block.tfstate` | the bucket name |
| `aws_s3_bucket_versioning.tfstate` | the bucket name |
| `aws_s3_bucket_server_side_encryption_configuration.tfstate` | the bucket name |
| `aws_iam_openid_connect_provider.github` | the provider's ARN |
| `aws_iam_role.github_ci` | `live-match-feed-github-ci` |

Then run `terraform plan`. It should say `No changes`.

## Things to know

- The bucket has `prevent_destroy`, so `terraform destroy` will refuse to delete it.
- The role has no permissions policy yet. It can sign in but cannot do anything. The CI `terraform plan` work adds what it needs.
- The role name also appears in `.github/workflows/ci.yml`. Change both together.
