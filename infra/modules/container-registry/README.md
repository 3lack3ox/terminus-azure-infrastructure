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
| [azurerm_container_registry.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_registry) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_georeplication_locations"></a> [georeplication\_locations](#input\_georeplication\_locations) | Azure regions where the registry will be geo-replicated | `list(string)` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Location of the Container Registry | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the Container Registry | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Name of the resource group where the Container Registry will be created | `string` | n/a | yes |
| <a name="input_sku_name"></a> [sku\_name](#input\_sku\_name) | The SKU name of the Container Registry | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags of the Container Registry | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | ID of the Container Registry |
| <a name="output_location"></a> [location](#output\_location) | Location of the Container Registry |
| <a name="output_name"></a> [name](#output\_name) | Name of the Container Registry |
| <a name="output_url"></a> [url](#output\_url) | URL to log into the Container Registry |
<!-- END_TF_DOCS -->