## Lambda Module

This module wraps the [terraform-aws-modules/lambda](https://github.com/terraform-aws-modules/terraform-aws-lambda) community module and adds EventBridge scheduling — a common requirement the upstream module does not include. The Lambda function and its IAM role are managed by the upstream module. The EventBridge rule, target, and Lambda permission are added here.

### Usage

```hcl
module "report_generator" {
  source = "github.com/YOUR-GITHUB-ORG/blog-terraform-private-module-repository//lambda?ref=lambda/v0.1.0"

  function_name       = "report-generator"
  source_path         = "${path.module}/src/report_generator"
  schedule_expression = "cron(0 8 * * ? *)"  # 08:00 UTC daily

  tags = {
    Environment = "prod"
    Project     = "myapp"
  }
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

| Name | Source | Version |
|------|--------|---------|
| <a name="module_lambda"></a> [lambda](#module\_lambda) | terraform-aws-modules/lambda/aws | 8.7.0 |

## Resources

| Name | Type |
|------|------|
| [aws_cloudwatch_event_rule.schedule](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_event_rule) | resource |
| [aws_cloudwatch_event_target.lambda](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_event_target) | resource |
| [aws_lambda_permission.eventbridge](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_permission) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_function_name"></a> [function\_name](#input\_function\_name) | Name of the Lambda function. | `string` | n/a | yes |
| <a name="input_handler"></a> [handler](#input\_handler) | Lambda function handler (filename.function\_name). | `string` | `"index.handler"` | no |
| <a name="input_runtime"></a> [runtime](#input\_runtime) | Lambda runtime identifier. | `string` | `"python3.12"` | no |
| <a name="input_schedule_expression"></a> [schedule\_expression](#input\_schedule\_expression) | EventBridge schedule expression (e.g. rate(5 minutes) or cron(0 12 * * ? *)). If not provided, no schedule is created. | `string` | `null` | no |
| <a name="input_source_path"></a> [source\_path](#input\_source\_path) | Path to the directory containing the Lambda function source code. | `any` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Map of tags to apply to all resources. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_function_arn"></a> [function\_arn](#output\_function\_arn) | ARN of the Lambda function. |
| <a name="output_function_name"></a> [function\_name](#output\_function\_name) | Name of the Lambda function. |
| <a name="output_schedule_rule_arn"></a> [schedule\_rule\_arn](#output\_schedule\_rule\_arn) | ARN of the EventBridge schedule rule. Null if schedule\_expression was not provided. |
<!-- END_TF_DOCS -->
