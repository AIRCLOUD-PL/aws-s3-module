<p align="center">
  <a href="https://aircloud.com.pl"><img src=".github/assets/banner.png" alt="AIRCLOUD: DevOps, cloud and AI engineering" width="100%"></a>
</p>

# aws-s3-module

**AWS S3 bucket Terraform module — parameterised, aws 6.x, CI-validated.**

[![CI](https://github.com/AIRCLOUD-PL/aws-s3-module/actions/workflows/ci.yml/badge.svg)](https://github.com/AIRCLOUD-PL/aws-s3-module/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/AIRCLOUD-PL/aws-s3-module?sort=semver)](https://github.com/AIRCLOUD-PL/aws-s3-module/releases)

Enterprise-standard AWS S3 bucket module with a secure-by-default posture out of the box.

## Features

✅ **Secure by default** - versioning on, encryption on, public access blocked, with no extra configuration
✅ **Encryption** - AES256 by default, or customer-managed KMS keys (`aws:kms`)
✅ **Public access control** - all four S3 public-access-block flags wired from a single toggle
✅ **Lifecycle management** - optional expiration and storage-class transition rules
✅ **Modern resource model** - uses the dedicated `aws_s3_bucket_*` resources (AWS provider v4+), not the deprecated monolithic `aws_s3_bucket` nested-block style

## Usage

Pin the module to a release tag:

```hcl
module "bucket" {
  source = "git::https://github.com/AIRCLOUD-PL/aws-s3-module.git?ref=v1.0.0"

  bucket_name = "my-globally-unique-bucket-name"
}
```

All inputs and outputs are listed in the generated reference below ([Inputs](#inputs), [Outputs](#outputs)). Worked examples live in [`examples/`](examples/).

### Basic Example

```hcl
module "bucket" {
  source = "git::https://github.com/AIRCLOUD-PL/aws-s3-module.git?ref=v1.0.0"

  bucket_name = "my-globally-unique-bucket-name"

  tags = {
    Environment = "Production"
  }
}
```

### With KMS Encryption and Lifecycle Rules

```hcl
module "bucket" {
  source = "git::https://github.com/AIRCLOUD-PL/aws-s3-module.git?ref=v1.0.0"

  bucket_name = "my-globally-unique-bucket-name"

  versioning_enabled    = true
  encryption_algorithm  = "aws:kms"
  kms_key_id            = aws_kms_key.main.arn

  block_public_access = true

  lifecycle_rules = [
    {
      id              = "expire-old-objects"
      expiration_days = 365
    },
    {
      id                       = "transition-to-glacier"
      transition_days          = 90
      transition_storage_class = "GLACIER"
    }
  ]

  tags = {
    Environment = "Production"
    Compliance  = "GDPR"
  }
}
```

## Security Features

This module is **secure by default** — every setting that controls exposure or data protection defaults to the safest option, so a minimal invocation with only `bucket_name` set still produces a hardened bucket:

- **Versioning enabled by default** (`versioning_enabled = true`) protects against accidental overwrite or deletion.
- **Server-side encryption enabled by default** (`encryption_algorithm = "AES256"`), with optional customer-managed KMS encryption (`aws:kms` + `kms_key_id`).
- **All public access blocked by default** (`block_public_access = true`), wiring all four `aws_s3_bucket_public_access_block` flags (`block_public_acls`, `block_public_policy`, `ignore_public_acls`, `restrict_public_buckets`) together.
- **KMS consistency enforced at plan time**: a `lifecycle.precondition` fails the plan if `encryption_algorithm = "aws:kms"` is set without a `kms_key_id`.
- **No implicit lifecycle deletion**: lifecycle rules are opt-in (`lifecycle_rules = []` by default) — nothing expires or transitions unless explicitly configured.

## Version

Current version: **v1.0.0**

## License

MIT

## Reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.75.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_s3_bucket.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_lifecycle_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_lifecycle_configuration) | resource |
| [aws_s3_bucket_public_access_block.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_block_public_access"></a> [block\_public\_access](#input\_block\_public\_access) | Block all public access to the bucket. Wires all four S3 public-access-block flags (block\_public\_acls, block\_public\_policy, ignore\_public\_acls, restrict\_public\_buckets) together as one toggle, since splitting them into four separate booleans adds little real value at v1.0.0. | `bool` | `true` | no |
| <a name="input_bucket_name"></a> [bucket\_name](#input\_bucket\_name) | Globally-unique name of the S3 bucket. | `string` | n/a | yes |
| <a name="input_encryption_algorithm"></a> [encryption\_algorithm](#input\_encryption\_algorithm) | Server-side encryption algorithm for the bucket: AES256 or aws:kms. | `string` | `"AES256"` | no |
| <a name="input_kms_key_id"></a> [kms\_key\_id](#input\_kms\_key\_id) | KMS key ID/ARN used for encryption. Required when encryption\_algorithm is "aws:kms"; enforced via a lifecycle precondition on the encryption resource. | `string` | `null` | no |
| <a name="input_lifecycle_rules"></a> [lifecycle\_rules](#input\_lifecycle\_rules) | Lifecycle rules applied to the bucket. Each rule can expire objects after expiration\_days and/or transition them to transition\_storage\_class after transition\_days (transition\_days and transition\_storage\_class must be set together). | <pre>list(object({<br/>    id                       = string<br/>    enabled                  = optional(bool, true)<br/>    expiration_days          = optional(number)<br/>    transition_days          = optional(number)<br/>    transition_storage_class = optional(string)<br/>  }))</pre> | `[]` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the bucket. | `map(string)` | `{}` | no |
| <a name="input_versioning_enabled"></a> [versioning\_enabled](#input\_versioning\_enabled) | Enable versioning on the S3 bucket. | `bool` | `true` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_bucket_arn"></a> [bucket\_arn](#output\_bucket\_arn) | ARN of the S3 bucket |
| <a name="output_bucket_domain_name"></a> [bucket\_domain\_name](#output\_bucket\_domain\_name) | Domain name of the S3 bucket |
| <a name="output_bucket_id"></a> [bucket\_id](#output\_bucket\_id) | ID (name) of the S3 bucket |
<!-- END_TF_DOCS -->

---

## Part of the AIRCLOUD AWS module catalog

Browse all modules with usage snippets in the [module catalog](https://aircloud-pl.github.io/) or on [github.com/AIRCLOUD-PL](https://github.com/AIRCLOUD-PL). Built and maintained by [AIRCLOUD](https://aircloud.com.pl): DevOps, cloud and AI engineering. Need a hand with AWS landing zones or platform engineering? See [aircloud.com.pl/consulting](https://aircloud.com.pl/consulting).
