# AWS Static Website Infrastructure

A modular Terraform project that provisions a secure, globally distributed static website on AWS. The website is stored in a private S3 bucket and served through Amazon CloudFront using Origin Access Control — the bucket is never publicly accessible. A CloudWatch alarm monitors 4xx error rates and sends email notifications via SNS, for even better monitoring, we can add more alarms to measure 5xx and other errors.

---

## Architecture

```
Internet
    │
    ▼
Amazon CloudFront  (Global Edge Network)
    │
    │  OAC (sigv4 signed requests only)
    ▼
Amazon S3  (Private Bucket — no public access)
```

**How it works:**
- All traffic is served through CloudFront — the S3 bucket has no public access
- CloudFront uses Origin Access Control (OAC) to sign requests to S3 with sigv4
- The S3 bucket policy only allows `s3:GetObject` from this specific CloudFront distribution
- HTTP is automatically redirected to HTTPS at the CloudFront level
- CloudWatch monitors 4xx error rates and triggers an SNS email alert if the threshold is exceeded

---

## AWS Services Used

| Service | Purpose |
|---|---|
| S3 | Private bucket for storing website files |
| CloudFront | Global CDN that serves the website over HTTPS |
| Origin Access Control | Secures S3 access — only CloudFront can read the bucket |
| S3 Bucket Policy | Enforces that only the CloudFront distribution can access objects |
| CloudWatch | Monitors 4xx error rate on the CloudFront distribution |
| SNS | Sends email notifications when the alarm threshold is breached |
| S3 (remote state) | Stores Terraform state with encryption and native locking |

---

## Module Structure

```
Root/
├── main.tf                     # Calls all child modules
├── variables.tf                # Input variables
├── outputs.tf                  # Outputs the CloudFront website URL
├── provider.tf                 # Provider config
├── terraform.tf                # Version and S3 backend config
├── terraform.tfvars.example    # Template for required credentials

Modules/
├── Storage/      # S3 bucket, versioning, public access block, index.html upload
├── CDN/          # CloudFront distribution and OAC
├── Policies/     # S3 bucket policy granting CloudFront OAC access
└── Alarms/       # CloudWatch 4xx alarm and SNS email subscription
```

---

## Security Design

- The S3 bucket blocks all public ACLs and public policies
- The bucket has zero direct internet access
- CloudFront authenticates to S3 using OAC with sigv4 signing on every request
- The bucket policy uses a `StringEquals` condition on `AWS:SourceArn` to pin access to this specific CloudFront distribution so no other distribution can access the bucket, the policy states a specific distribution
- All traffic is HTTPS — HTTP requests are redirected automatically

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5.0
- AWS CLI configured with appropriate credentials
- An S3 bucket with encryption and native locking enabled for remote state

---

## Getting Started

**1. Clone the repository**
```bash
git clone <your-repo-url>
cd "Static Website Project/Root"
```

**2. Configure the S3 backend**

In `Root/terraform.tf`, replace the placeholder with your S3 bucket name:
```hcl
backend "s3" {
  bucket = "your-s3-bucket-name"
  ...
}
```

**3. Fill in your email address in the tfvars file**

Copy the example file and fill in your details:
```bash
cp terraform.tfvars.example terraform.tfvars
```

```hcl
email_address = "your_email_address"
```

This file is excluded from version control by `.gitignore` so your email will not be committed. In a production environment, SNS subscriptions would be managed separately from Terraform.

**4. Initialise and deploy**
```bash
terraform init
terraform plan
terraform apply
```

After deploying, confirm the SNS email subscription — AWS will send a confirmation email to the address provided.

**5. Get the website URL**

The CloudFront URL is output automatically after `terraform apply`:
```
website_url = "https://xxxxxxxxxxxx.cloudfront.net"
```

---

## Variables

| Variable | Description | Default |
|---|---|---|
| `region` | AWS region to deploy into | `af-south-1` |
| `s3_bucket_main` | Name of the S3 bucket for website files | `your_main_bucket_name` |
| `email_address` | Email to receive 4xx alarm notifications | *(required)* |

---

## Alarm

CloudWatch monitors the CloudFront distribution for elevated 4xx error rates:

| Condition | Action |
|---|---|
| 4xx error rate ≥ 5% over 5 minutes | SNS notification sent to provided email |

---

## Tear Down

To destroy all provisioned resources:
```bash
terraform destroy
```

> **Note:** S3 versioning is enabled, so all object versions will need to be deleted manually before Terraform can remove the bucket, unless you add a `force_destroy = true` flag to the bucket resource.

---

## Notes

- S3 versioning is enabled — newer versions of `index.html` can be added without overwriting previous versions
- State is stored remotely in S3 with encryption and native locking enabled
- The `.terraform/` directory and all `*.tfstate` files are excluded from version control through `.gitignore`

## Screenshots

Screenshots of the deployed AWS resources are available in the `Images/` folder.

