output "cloudfront_domain" {
  description = "CloudFront distribution domain — use this as your API base URL"
  value       = aws_cloudfront_distribution.main.domain_name
}

output "cloudfront_id" {
  description = "CloudFront distribution ID"
  value       = aws_cloudfront_distribution.main.id
}

output "acm_dns_validation_records" {
  description = "Add these CNAME records to your DNS provider to validate the ACM certificate (only set when domain_name is configured)"
  value = local.has_custom_domain ? {
    for dvo in aws_acm_certificate.main[0].domain_validation_options : dvo.domain_name => {
      name  = dvo.resource_record_name
      type  = dvo.resource_record_type
      value = dvo.resource_record_value
    }
  } : null
}