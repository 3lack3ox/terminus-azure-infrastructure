<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 5.13.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 5.16.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_bastion_host.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/bastion_host) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_ip_configuration_name"></a> [ip\_configuration\_name](#input\_ip\_configuration\_name) | IP configuration name, supplied by the root module | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Azure region of the bastion host | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Bastion host name, supplied by the root module | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group of the bastion host and its public IP | `string` | n/a | yes |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | ID of AzureBastionSubnet (it must be named that and be at least a /26) | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Required project tags | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_dns_name"></a> [dns\_name](#output\_dns\_name) | FQDN of the bastion host |
| <a name="output_id"></a> [id](#output\_id) | Bastion host resource ID |
| <a name="output_name"></a> [name](#output\_name) | Bastion host name |
| <a name="output_private_only_enabled"></a> [private\_only\_enabled](#output\_private\_only\_enabled) | Whether the bastion host is deployed in private-only mode |
<!-- END_TF_DOCS -->