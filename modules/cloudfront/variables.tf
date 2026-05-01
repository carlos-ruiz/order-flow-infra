variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "eb_cname" {
  description = "Elastic Beanstalk environment CNAME (the origin)"
  type        = string
}

variable "domain_name" {
  description = "Custom domain for the API — leave empty to use the CloudFront default domain with its own HTTPS cert"
  type        = string
  default     = ""
}