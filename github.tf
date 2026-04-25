resource "github_actions_secret" "aws_role_arn" {
  repository      = var.github_repo
  secret_name     = "AWS_ROLE_ARN"
  value = module.iam.github_actions_role_arn
}

resource "github_actions_secret" "aws_region" {
  repository      = var.github_repo
  secret_name     = "AWS_REGION"
  value = var.aws_region
}

resource "github_actions_secret" "s3_bucket" {
  repository      = var.github_repo
  secret_name     = "S3_BUCKET"
  value = "elasticbeanstalk-${var.aws_region}-${data.aws_caller_identity.current.account_id}"
}

resource "github_actions_secret" "eb_app_name" {
  repository      = var.github_repo
  secret_name     = "EB_APP_NAME"
  value = module.elasticbeanstalk.eb_application_name
}

resource "github_actions_secret" "eb_env_name" {
  repository      = var.github_repo
  secret_name     = "EB_ENV_NAME"
  value = module.elasticbeanstalk.eb_environment_name
}
