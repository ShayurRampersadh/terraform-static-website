# Create the terraform block
# This specifies the required version and providers
# State is encrypted in an S3 bucket

terraform {
  required_version = ">=1.5.0"

  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "~> 6.27.0"
    }
  }

  backend "s3" {
    bucket = "your_state_bucket_name"
    key = "dev/terraform.tfstate"
    region = "af-south-1"
    use_lockfile = true
    encrypt = true
  }
}