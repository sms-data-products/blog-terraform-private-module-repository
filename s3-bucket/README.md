## S3 Bucket Module

This module is forked from [terraform-aws-modules/s3-bucket](https://github.com/terraform-aws-modules/terraform-aws-s3-bucket) and modified to enforce organizational standards that the upstream module leaves optional. KMS encryption is required — there is no fallback to SSE-S3 and no way for a caller to disable it. Public access blocking is hardcoded across all four settings. A TLS-only bucket policy is always applied. These controls are not variables; they cannot be overridden by the consumer.

### Features

- **Governance Compliance**:
  - **Encryption**: Enforces SSE-KMS using the provided Key ARN.
  - **Versioning**: Enabled by default to protect against accidental deletions.
  - **Public Access**: strictly blocked at the bucket level.
- **Lifecycle Management**: Supports configurable lifecycle rules to transition objects to cheaper storage classes (Standard-IA, Glacier) or expire them.
- **Access Logging**: Optional server access logging to a centralized logs bucket.
- **Security Policy**: Attaches a bucket policy that denies non-SSL requests.

### Usage

```hcl
module "raw_bucket" {
  source = "github.com/YOUR-GITHUB-ORG/blog-terraform-private-module-repository//s3-bucket?ref=s3-bucket/v0.1.0"

  bucket_name     = "your-s3-bucket"
  environment     = "prod"
  kms_key_arn     = module.kms.key_arn

  # Logging
  logging_bucket_id = module.logs_bucket.bucket_id

  # Lifecycle
  lifecycle_rules = [
    {
      id      = "archive-to-glacier"
      status  = "Enabled"
      prefix  = ""
      transition = [
        { days = 30, storage_class = "STANDARD_IA" },
        { days = 90, storage_class = "GLACIER" }
      ]
    }
  ]
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | = 1.5.7 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | ~> 6.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_s3_bucket.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_lifecycle_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_lifecycle_configuration) | resource |
| [aws_s3_bucket_logging.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_logging) | resource |
| [aws_s3_bucket_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |
| [aws_iam_policy_document.deny_insecure_transport](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_bucket_name"></a> [bucket\_name](#input\_bucket\_name) | The name of the bucket. | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Deployment environment (dev, prod). | `string` | n/a | yes |
| <a name="input_force_destroy"></a> [force\_destroy](#input\_force\_destroy) | Allow destroying the bucket even if it contains objects (use for Dev). | `bool` | `false` | no |
| <a name="input_kms_key_arn"></a> [kms\_key\_arn](#input\_kms\_key\_arn) | The ARN of the KMS key for encryption. | `string` | n/a | yes |
| <a name="input_lifecycle_rules"></a> [lifecycle\_rules](#input\_lifecycle\_rules) | List of lifecycle rules. | `any` | `[]` | no |
| <a name="input_logging_bucket_id"></a> [logging\_bucket\_id](#input\_logging\_bucket\_id) | The ID of the bucket to send access logs to. If null, logging is disabled. | `string` | `null` | no |
| <a name="input_versioning_enabled"></a> [versioning\_enabled](#input\_versioning\_enabled) | Enable S3 versioning on the bucket. | `bool` | `true` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_bucket_arn"></a> [bucket\_arn](#output\_bucket\_arn) | The ARN of the bucket. |
| <a name="output_bucket_id"></a> [bucket\_id](#output\_bucket\_id) | The name of the bucket. |
<!-- END_TF_DOCS -->
