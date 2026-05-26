## VPC Module

This module is a wrapper around the [terraform-aws-modules/vpc](https://github.com/terraform-aws-modules/terraform-aws-vpc) community module, pinned to a specific version. It exposes a reduced set of variables covering the inputs your team needs, and re-exports the outputs used downstream. The upstream module version only changes when your team deliberately reviews and approves the update through a PR.

### Usage

```hcl
module "vpc" {
  source = "github.com/YOUR-GITHUB-ORG/blog-terraform-private-module-repository//vpc?ref=vpc/v0.1.0"

  name                 = "myapp-prod"
  vpc_cidr             = "10.2.0.0/16"
  availability_zones   = ["us-east-1a", "us-east-1b"]
  private_subnet_cidrs = ["10.2.0.0/24", "10.2.1.0/24"]
  public_subnet_cidrs  = ["10.2.100.0/24", "10.2.101.0/24"]
  single_nat_gateway   = false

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

No providers.

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_vpc"></a> [vpc](#module\_vpc) | terraform-aws-modules/vpc/aws | 6.6.1 |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_availability_zones"></a> [availability\_zones](#input\_availability\_zones) | List of availability zones to deploy subnets into. | `list(string)` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name prefix applied to all VPC resources. | `string` | n/a | yes |
| <a name="input_private_subnet_cidrs"></a> [private\_subnet\_cidrs](#input\_private\_subnet\_cidrs) | List of CIDR blocks for private subnets, one per availability zone. | `list(string)` | n/a | yes |
| <a name="input_public_subnet_cidrs"></a> [public\_subnet\_cidrs](#input\_public\_subnet\_cidrs) | List of CIDR blocks for public subnets, one per availability zone. | `list(string)` | n/a | yes |
| <a name="input_single_nat_gateway"></a> [single\_nat\_gateway](#input\_single\_nat\_gateway) | If true, provision a single shared NAT Gateway. If false, provision one per AZ. | `bool` | `false` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Map of tags to apply to all resources. | `map(string)` | `{}` | no |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | The CIDR block for the VPC. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_nat_public_ips"></a> [nat\_public\_ips](#output\_nat\_public\_ips) | List of Elastic IPs associated with NAT Gateways. |
| <a name="output_private_subnet_ids"></a> [private\_subnet\_ids](#output\_private\_subnet\_ids) | List of IDs of private subnets. |
| <a name="output_public_subnet_ids"></a> [public\_subnet\_ids](#output\_public\_subnet\_ids) | List of IDs of public subnets. |
| <a name="output_vpc_id"></a> [vpc\_id](#output\_vpc\_id) | The ID of the VPC. |
<!-- END_TF_DOCS -->
