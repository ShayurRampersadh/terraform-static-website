# Create the main bucket for hosting the website
resource "aws_s3_bucket" "main" {
  bucket = var.s3_bucket_main["main"]
}

# Enable versioning
# When new versions of the website is deployed, previous versions aren't overwritten
resource "aws_s3_bucket_versioning" "private_on" {
  bucket = aws_s3_bucket.main.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Block public ACLs
# This adds additional security
# ACLs are not required for this project and are legacy
resource "aws_s3_bucket_public_access_block" "main" {
  bucket = aws_s3_bucket.main.id

  block_public_acls = true
  block_public_policy = true
  ignore_public_acls = true
  restrict_public_buckets = true
}

# The S3 bucket deploys the html website (demo version)
resource "aws_s3_object" "html" {
  bucket = aws_s3_bucket.main.id
  key = "index.html"
  source = "${path.module}/index.html"
  content_type = "text/html"
}


