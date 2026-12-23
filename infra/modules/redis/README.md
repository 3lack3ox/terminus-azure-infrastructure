<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~>5.13.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 5.13.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_managed_redis.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/managed_redis) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_high_availability_enabled"></a> [high\_availability\_enabled](#input\_high\_availability\_enabled) | Whether high availability is enabled for Managed Redis. | `bool` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Location of the Managed Redis | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the Managed Redis instance | `string` | n/a | yes |
| <a name="input_public_network_access"></a> [public\_network\_access](#input\_public\_network\_access) | Public network access setting | `string` | `"Disabled"` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group where the Managed Redis is created | `string` | n/a | yes |
| <a name="input_sku_name"></a> [sku\_name](#input\_sku\_name) | SKU of the Managed Redis | `string` | `"Balanced_B0"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags of the Managed Redis | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_hostname"></a> [hostname](#output\_hostname) | Hostname used from inside the VNet (name, region and the redis.azure.net suffix) |
| <a name="output_id"></a> [id](#output\_id) | ID of the Managed Redis instance |
| <a name="output_name"></a> [name](#output\_name) | Name of the Managed Redis instance |
<!-- END_TF_DOCS -->