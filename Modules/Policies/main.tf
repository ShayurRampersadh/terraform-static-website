# Grants CloudFront permission to access the S3 bucket
# Without this, CloudFront won't be able to get objects from the main bucket
resource "aws_s3_bucket_policy" "main" {
  bucket = var.main_bucket_id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
        {
            Sid = "AllowCloudFrontOAC"
            Effect = "Allow"
            Principal = {
                Service = "cloudfront.amazonaws.com"
            }
            Action = "s3:GetObject"
            Resource = "${var.main_bucket_arn}/*"
            Condition = {
                StringEquals = {
                    "AWS:SourceArn" = var.main_distribution_arn
                }
            }
        }
    ]
  })
}