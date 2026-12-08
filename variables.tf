variable "bucket_name" {
  description = "Globally-unique name of the S3 bucket."
  type        = string
}

variable "versioning_enabled" {
  description = "Enable versioning on the S3 bucket."
  type        = bool
  default     = true
}

variable "encryption_algorithm" {
  description = "Server-side encryption algorithm for the bucket: AES256 or aws:kms."
  type        = string
  default     = "AES256"

  validation {
    condition     = contains(["AES256", "aws:kms"], var.encryption_algorithm)
    error_message = "encryption_algorithm must be one of: AES256, aws:kms."
  }
}

variable "kms_key_id" {
  description = "KMS key ID/ARN used for encryption. Required when encryption_algorithm is \"aws:kms\"; enforced via a lifecycle precondition on the encryption resource."
  type        = string
  default     = null
}

variable "block_public_access" {
  description = "Block all public access to the bucket. Wires all four S3 public-access-block flags (block_public_acls, block_public_policy, ignore_public_acls, restrict_public_buckets) together as one toggle, since splitting them into four separate booleans adds little real value at v1.0.0."
  type        = bool
  default     = true
}

variable "lifecycle_rules" {
  description = "Lifecycle rules applied to the bucket. Each rule can expire objects after expiration_days and/or transition them to transition_storage_class after transition_days (transition_days and transition_storage_class must be set together)."
  type = list(object({
    id                       = string
    enabled                  = optional(bool, true)
    expiration_days          = optional(number)
    transition_days          = optional(number)
    transition_storage_class = optional(string)
  }))
  default = []

  validation {
    condition = alltrue([
      for rule in var.lifecycle_rules :
      (rule.transition_days == null) == (rule.transition_storage_class == null)
    ])
    error_message = "transition_days and transition_storage_class must be set together (both present or both null) for every lifecycle rule."
  }
}

variable "tags" {
  description = "Tags applied to the bucket."
  type        = map(string)
  default     = {}
}
