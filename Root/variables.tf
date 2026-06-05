# Define the variables
# The S3 bucket will be private, only CloudFront will be able to access it

variable "region" {
  type = string
  default = "af-south-1"
}

variable "s3_bucket_main" {
  type = map(string)
  default = {
    main = "your_bucket_name"
    }
}

# This email address will get notified if there's a high amount of 4xx errors
variable "email_address" {
  type = string
  sensitive = true
}