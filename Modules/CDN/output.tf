output "main_distribution_arn" {
  value = aws_cloudfront_distribution.main.arn
}

output "main_distribution_dns" {
  value = aws_cloudfront_distribution.main.domain_name
}

output "main_distribution_id" {
  value = aws_cloudfront_distribution.main.id
}