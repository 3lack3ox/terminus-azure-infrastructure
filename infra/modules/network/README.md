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
| [azurerm_nat_gateway.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/nat_gateway) | resource |
| [azurerm_nat_gateway_public_ip_association.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/nat_gateway_public_ip_association) | resource |
| [azurerm_network_security_group.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_group) | resource |
| [azurerm_network_security_rule.azure_lb](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) | resource |
| [azurerm_network_security_rule.front_door_https](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) | resource |
| [azurerm_network_security_rule.gateway_manager](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) | resource |
| [azurerm_public_ip.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/public_ip) | resource |
| [azurerm_subnet.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |
| [azurerm_subnet_nat_gateway_association.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet_nat_gateway_association) | resource |
| [azurerm_subnet_network_security_group_association.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet_network_security_group_association) | resource |
| [azurerm_virtual_network.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_address_space"></a> [address\_space](#input\_address\_space) | The /16 address space of the VNet. The five subnets are derived from it. | `string` | n/a | yes |
| <a name="input_allocation_method"></a> [allocation\_method](#input\_allocation\_method) | Allocation method of the NAT Gateway public IP | `string` | `"Static"` | no |
| <a name="input_app_gateway_nsg_rule_names"></a> [app\_gateway\_nsg\_rule\_names](#input\_app\_gateway\_nsg\_rule\_names) | Names for the inbound rules on the snet-appgw NSG | <pre>object({<br/>    front_door_https = string<br/>    gateway_manager  = string<br/>    azure_lb         = string<br/>  })</pre> | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Location of Virtual Network | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the Virtual Network | `string` | n/a | yes |
| <a name="input_nat_gateway_name"></a> [nat\_gateway\_name](#input\_nat\_gateway\_name) | Name of the NAT Gateway | `string` | n/a | yes |
| <a name="input_nat_gateway_sku"></a> [nat\_gateway\_sku](#input\_nat\_gateway\_sku) | SKU of the NAT Gateway | `string` | `"Standard"` | no |
| <a name="input_nat_gateway_subnet_names"></a> [nat\_gateway\_subnet\_names](#input\_nat\_gateway\_subnet\_names) | Names of the subnets associated with the NAT Gateway | `set(string)` | n/a | yes |
| <a name="input_nsg_names"></a> [nsg\_names](#input\_nsg\_names) | Map of subnet names to their corresponding NSG names | `map(string)` | n/a | yes |
| <a name="input_pip_name"></a> [pip\_name](#input\_pip\_name) | Name of the NAT Gateway public IP | `string` | n/a | yes |
| <a name="input_pip_sku"></a> [pip\_sku](#input\_pip\_sku) | SKU of the NAT Gateway public IP | `string` | `"Standard"` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Name of resource group where Virtual Network will be created | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Common tags applied to network resources | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_nat_gateway_id"></a> [nat\_gateway\_id](#output\_nat\_gateway\_id) | The ID of the NAT Gateway |
| <a name="output_nsg_ids"></a> [nsg\_ids](#output\_nsg\_ids) | A map of NSG keys/names to their corresponding Network Security Group IDs |
| <a name="output_public_ip_id"></a> [public\_ip\_id](#output\_public\_ip\_id) | The ID of the NAT Gateway Public IP |
| <a name="output_subnet_ids"></a> [subnet\_ids](#output\_subnet\_ids) | A map of subnet keys/names to their corresponding subnet IDs |
| <a name="output_vnet_id"></a> [vnet\_id](#output\_vnet\_id) | The ID of the Virtual Network |
| <a name="output_vnet_name"></a> [vnet\_name](#output\_vnet\_name) | The name of the Virtual Network |
<!-- END_TF_DOCS -->