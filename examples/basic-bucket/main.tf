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

  bucket_name = "aircloud-basic-example-bucket"

  # Defaults: versioning on, AES256 encryption, public access blocked,
  # no lifecycle rules.

  tags = {
    Example = "Basic"
  }
}

output "bucket_id" {
  value = module.bucket.bucket_id
}

output "bucket_arn" {
  value = module.bucket.bucket_arn
}
