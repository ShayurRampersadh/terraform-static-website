# These outputs will be used by other child modules

output "main_bucket_arn" {
  value = aws_s3_bucket.main.arn
}

output "main_bucket_id" {
  value = aws_s3_bucket.main.id
}

output "main_bucket_regional_dns" {
  value = aws_s3_bucket.main.bucket_regional_domain_name
}
