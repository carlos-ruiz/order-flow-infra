# order-flow-infra

This repository contains the infrastructure as code (IaC) for the [order-flow-be](https://github.com/carlos-ruiz/order-flow-be) backend service. It provisions and manages all AWS resources required to run the Order Flow API.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Module Structure](#module-structure)
- [Prerequisites](#prerequisites)
- [Setup Instructions](#setup-instructions)
- [Usage](#usage)
- [Environment Configuration](#environment-configuration)
- [Deployment Steps](#deployment-steps)
- [Outputs](#outputs)
- [GitHub Actions Integration](#github-actions-integration)
- [Security Notes](#security-notes)
- [Common Commands](#common-commands)
- [Troubleshooting](#troubleshooting)
- [Contribution Guidelines](#contribution-guidelines)

---

## Project Overview

This project uses Terraform to automate the provisioning of AWS infrastructure for the [Order Flow Backend](https://github.com/carlos-ruiz/order-flow-be). It supports reproducible, auditable deployments and integrates with GitHub Actions via OIDC — no long-lived AWS credentials are stored anywhere.

When `terraform apply` runs it also automatically sets all required GitHub Actions secrets in the backend repository.

---

## Module Structure

```
modules/
├── vpc/              VPC, subnets, route tables, security groups
├── iam/              GitHub Actions OIDC provider and deployer IAM role
├── rds/              MySQL RDS instance in private subnets
└── elasticbeanstalk/ EB application, environment, service role, EC2 instance profile
```

Deployment artifacts are stored in the EB-managed S3 bucket (`elasticbeanstalk-<region>-<account-id>`) that AWS creates automatically — no custom S3 bucket is needed.

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.0.0 (`brew tap hashicorp/tap && brew install hashicorp/tap/terraform`)
- AWS CLI configured with credentials for your target account (`aws configure`)
- A GitHub fine-grained personal access token with **Secrets: read and write** permission on `order-flow-be`

---

## Setup Instructions

1. **Clone this repository:**
   ```sh
   git clone https://github.com/carlos-ruiz/order-flow-infra.git
   cd order-flow-infra
   ```

2. **Export sensitive variables** — never put these in a file:
   ```sh
   export TF_VAR_db_password="your-db-password"
   export TF_VAR_github_token="github_pat_..."
   ```

3. **Initialize Terraform** (downloads AWS and GitHub providers):
   ```sh
   terraform init
   ```

---

## Usage

```sh
terraform fmt        # format code
terraform validate   # validate configuration
terraform plan       # preview changes
terraform apply      # provision infrastructure + set GitHub secrets
terraform destroy    # tear down all resources
```

---

## Environment Configuration

Non-sensitive variables are set in `terraform.tfvars`. Sensitive values are passed via environment variables and never committed to version control.

**`terraform.tfvars` (committed):**
```hcl
project_name = "order-flow"
environment  = "prod"
aws_region   = "us-west-1"

db_name      = "ordersapp"
db_username  = "admin"

eb_instance_type = "t3.micro"

github_org  = "carlos-ruiz"
github_repo = "order-flow-be"
```

**Environment variables (never committed):**
```sh
export TF_VAR_db_password="..."
export TF_VAR_github_token="..."
```

---

## Deployment Steps

1. Export the required environment variables (see above).
2. Run `terraform plan` and review the output.
3. Run `terraform apply` — this provisions all infrastructure and automatically sets the GitHub Actions secrets in `order-flow-be`.
4. Push to `main` on the backend repo to trigger the CI/CD pipeline.

That's it. No manual secret management needed.

---

## Outputs

| Output | Description |
|---|---|
| `eb_url` | Elastic Beanstalk environment URL |
| `eb_environment_name` | EB environment name |
| `eb_application_name` | EB application name |
| `eb_managed_s3_bucket` | S3 bucket EB uses for deployment artifacts |
| `db_endpoint` | RDS endpoint |
| `github_actions_role_arn` | IAM role ARN used by GitHub Actions |

---

## GitHub Actions Integration

### How it works

1. Terraform creates an AWS OIDC provider trusting `token.actions.githubusercontent.com`.
2. An IAM role is created scoped to `carlos-ruiz/order-flow-be` — no other repo can assume it.
3. Terraform uses the GitHub provider to automatically write all required secrets to the backend repo.
4. On every push to `main`, GitHub Actions authenticates via OIDC, uploads the JAR to the EB-managed S3 bucket, and deploys to Elastic Beanstalk.

### GitHub Actions secrets (set automatically by Terraform)

| Secret | Value |
|---|---|
| `AWS_ROLE_ARN` | IAM role ARN for OIDC authentication |
| `AWS_REGION` | AWS region |
| `S3_BUCKET` | EB-managed S3 bucket name |
| `EB_APP_NAME` | Elastic Beanstalk application name |
| `EB_ENV_NAME` | Elastic Beanstalk environment name |

### Required workflow permissions

The deploy job in `order-flow-be` must include:
```yaml
permissions:
  id-token: write
  contents: read
```

### Deploy step in `order-flow-be`

```yaml
- name: Deploy to Elastic Beanstalk
  run: |
    VERSION_LABEL="${{ github.run_number }}-$(date +%Y%m%d-%H%M%S)"
    JAR_FILE=$(ls target/*.jar | head -1)

    aws s3 cp $JAR_FILE s3://${{ secrets.S3_BUCKET }}/deployments/$VERSION_LABEL.jar --acl bucket-owner-full-control

    aws elasticbeanstalk create-application-version \
        --application-name ${{ secrets.EB_APP_NAME }} \
        --version-label $VERSION_LABEL \
        --source-bundle S3Bucket=${{ secrets.S3_BUCKET }},S3Key=deployments/$VERSION_LABEL.jar

    aws elasticbeanstalk update-environment \
        --environment-name ${{ secrets.EB_ENV_NAME }} \
        --version-label $VERSION_LABEL
```

---

## Security Notes

- GitHub Actions authenticates via OIDC short-lived tokens — no static AWS credentials exist.
- The IAM role trust policy is scoped to a specific GitHub repository.
- `db_password` and `github_token` are passed via environment variables and marked `sensitive` in Terraform — they never appear in state output.
- Never commit `TF_VAR_*` values or `.env` files.

---

## Common Commands

```sh
terraform init      # initialize providers and modules
terraform plan      # preview what will change
terraform apply     # apply changes
terraform destroy   # destroy all resources
terraform fmt       # format all .tf files
terraform validate  # validate configuration
terraform output    # show output values
```

---

## Troubleshooting

- **`command not found: terraform`** — Install via `brew tap hashicorp/tap && brew install hashicorp/tap/terraform`
- **Authentication errors** — Run `aws configure` and verify your credentials
- **`prevent_destroy` error on destroy** — Remove the `lifecycle` block from `modules/rds/main.tf`
- **OIDC errors in GitHub Actions** — Ensure `permissions: id-token: write` is set on the deploy job
- **GitHub secrets not updating** — Verify `TF_VAR_github_token` is exported and the token has Secrets write permission on the repo

---

## Contribution Guidelines

1. Fork the repository and create a feature branch.
2. Follow [Terraform best practices](https://developer.hashicorp.com/terraform/language).
3. Run `terraform fmt` and `terraform validate` before submitting PRs.
4. Open a pull request with a clear description of your changes.

---

## References

- [Terraform Documentation](https://developer.hashicorp.com/terraform)
- [order-flow-be Backend](https://github.com/carlos-ruiz/order-flow-be)
- [GitHub Actions OIDC with AWS](https://docs.github.com/en/actions/security-for-github-actions/security-hardening-your-deployments/configuring-openid-connect-in-amazon-web-services)
- [aws-actions/configure-aws-credentials](https://github.com/aws-actions/configure-aws-credentials)
- [Terraform GitHub Provider](https://registry.terraform.io/providers/integrations/github/latest/docs)

---

_This README reflects the current module and variable structure. Update it as the infrastructure evolves._
