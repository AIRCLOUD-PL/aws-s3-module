/**
 * # AWS S3 Module
 *
 * S3 bucket with enterprise-standard security defaults: versioning, server-side
 * encryption, blocked public access and optional lifecycle rules.
 *
 * As of AWS provider v4+ (still true in v6), S3 bucket configuration is split
 * across dedicated resources rather than nested blocks on a single
 * `aws_s3_bucket` resource (that was the deprecated v3 style). This module
 * follows that model: `aws_s3_bucket` only carries the bucket name and tags,
 * while versioning, encryption, public-access-block and lifecycle are each a
 * separate resource wired to the bucket by ID.
 */

resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name
  tags   = var.tags
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = var.versioning_enabled ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = var.encryption_algorithm
      kms_master_key_id = var.encryption_algorithm == "aws:kms" ? var.kms_key_id : null
    }
  }

  lifecycle {
    precondition {
      condition     = var.encryption_algorithm != "aws:kms" || var.kms_key_id != null
      error_message = "kms_key_id must be set when encryption_algorithm is \"aws:kms\"."
    }
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = var.block_public_access
  block_public_policy     = var.block_public_access
  ignore_public_acls      = var.block_public_access
  restrict_public_buckets = var.block_public_access
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  count = length(var.lifecycle_rules) > 0 ? 1 : 0

  bucket = aws_s3_bucket.this.id

  dynamic "rule" {
    for_each = { for r in var.lifecycle_rules : r.id => r }

    content {
      id     = rule.value.id
      status = rule.value.enabled ? "Enabled" : "Disabled"

      filter {
        prefix = ""
      }

      dynamic "expiration" {
        for_each = rule.value.expiration_days != null ? [rule.value.expiration_days] : []
        content {
          days = expiration.value
        }
      }

      dynamic "transition" {
        for_each = rule.value.transition_days != null && rule.value.transition_storage_class != null ? [rule.value] : []
        content {
          days          = transition.value.transition_days
          storage_class = transition.value.transition_storage_class
        }
      }
    }
  }
}
