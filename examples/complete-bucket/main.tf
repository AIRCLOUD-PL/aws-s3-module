terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-west-1"
}

module "bucket" {
  source = "../.."

  bucket_name = "aircloud-complete-example-bucket"

  versioning_enabled = true

  # Customer-managed KMS encryption (placeholder key ARN)
  encryption_algorithm = "aws:kms"
  kms_key_id           = "arn:aws:kms:eu-west-1:123456789012:key/00000000-0000-0000-0000-000000000000"

  block_public_access = true

  lifecycle_rules = [
    {
      id              = "expire-old-objects"
      enabled         = true
      expiration_days = 365
    },
    {
      id                       = "transition-to-glacier"
      enabled                  = true
      transition_days          = 90
      transition_storage_class = "GLACIER"
    }
  ]

  tags = {
    Example     = "Complete"
    Environment = "production"
    Owner       = "aircloud"
  }
}

output "bucket_id" {
  value = module.bucket.bucket_id
}

output "bucket_arn" {
  value = module.bucket.bucket_arn
}

output "bucket_domain_name" {
  value = module.bucket.bucket_domain_name
}
