output "cloudfront_domain" {
  description = "CloudFront domain — use this as your API base URL instead of the EB URL"
  value       = module.cloudfront.cloudfront_domain
}

output "acm_dns_validation_records" {
  description = "Add these CNAME records to your DNS provider to activate the ACM certificate (only needed when domain_name is set)"
  value       = module.cloudfront.acm_dns_validation_records
}

output "eb_url" {
  description = "Elastic Beanstalk environment URL"
  value       = module.elasticbeanstalk.eb_cname
}

output "eb_environment_name" {
  description = "EB environment name — needed in GitHub Actions workflow"
  value       = module.elasticbeanstalk.eb_environment_name
}

output "eb_application_name" {
  description = "EB application name — needed in GitHub Actions workflow"
  value       = module.elasticbeanstalk.eb_application_name
}

output "db_endpoint" {
  description = "RDS endpoint"
  value       = module.rds.db_endpoint
}

output "github_actions_role_arn" {
  description = "IAM role ARN for GitHub Actions — add as AWS_ROLE_ARN secret in GitHub"
  value       = module.iam.github_actions_role_arn
}

output "eb_managed_s3_bucket" {
  description = "EB-managed S3 bucket — use this as the S3_BUCKET secret in GitHub, not the custom bucket"
  value       = "elasticbeanstalk-${var.aws_region}-${data.aws_caller_identity.current.account_id}"
}