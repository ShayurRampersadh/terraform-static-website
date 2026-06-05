# Create the OAC for secure S3 access through CloudFront
resource "aws_cloudfront_origin_access_control" "main_oac" {
  name = "Main_OAC"
  origin_access_control_origin_type = "s3"
  signing_behavior = "always"
  signing_protocol = "sigv4"
}

# CloudFront distribution for serving the static website globally quickly and securely
resource "aws_cloudfront_distribution" "main" {
  origin {
    domain_name = var.main_bucket_regional_dns
    origin_id = "main_bucket_origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.main_oac.id
  }

  enabled = true

  default_cache_behavior {
    allowed_methods = ["GET", "HEAD"]
    cached_methods = ["GET", "HEAD"]
    target_origin_id = "main_bucket_origin"

    viewer_protocol_policy = "redirect-to-https"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  default_root_object = "index.html"
}
