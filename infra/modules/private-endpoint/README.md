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
| [azurerm_private_endpoint.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_endpoint) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_connection_names"></a> [connection\_names](#input\_connection\_names) | Names of the private service connections, keyed by service | `map(string)` | n/a | yes |
| <a name="input_dns_zone_group_names"></a> [dns\_zone\_group\_names](#input\_dns\_zone\_group\_names) | Names of the private DNS zone groups, keyed by service | `map(string)` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Location of the private endpoints | `string` | n/a | yes |
| <a name="input_private_connection_resource_ids"></a> [private\_connection\_resource\_ids](#input\_private\_connection\_resource\_ids) | IDs of the resources to connect to, keyed by service | `map(string)` | n/a | yes |
| <a name="input_private_dns_zone_ids"></a> [private\_dns\_zone\_ids](#input\_private\_dns\_zone\_ids) | IDs of the DNS zones to register in, keyed by service | `map(list(string))` | n/a | yes |
| <a name="input_private_endpoint_names"></a> [private\_endpoint\_names](#input\_private\_endpoint\_names) | Names of the private endpoints, keyed by service | `map(string)` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Name of the resource group where the endpoints are created | `string` | n/a | yes |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | ID of the snet-private-endpoints subnet | `string` | n/a | yes |
| <a name="input_subresource_names"></a> [subresource\_names](#input\_subresource\_names) | Target subresource names, keyed by service | `map(list(string))` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags of the private endpoints | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_private_endpoint_ids"></a> [private\_endpoint\_ids](#output\_private\_endpoint\_ids) | IDs of the created Private Endpoints |
<!-- END_TF_DOCS -->