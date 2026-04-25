output "eb_environment_name" {
  description = "EB environment name — used by GitHub Actions to deploy"
  value       = aws_elastic_beanstalk_environment.main.name
}

output "eb_cname" {
  description = "EB environment URL"
  value       = aws_elastic_beanstalk_environment.main.cname
}

output "eb_application_name" {
  description = "EB application name — used by GitHub Actions to deploy"
  value       = aws_elastic_beanstalk_application.main.name
}
