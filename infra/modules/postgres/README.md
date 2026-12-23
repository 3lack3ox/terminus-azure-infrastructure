<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 5.13.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 5.13.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_postgresql_flexible_server.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/postgresql_flexible_server) | resource |
| [azurerm_postgresql_flexible_server_active_directory_administrator.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/postgresql_flexible_server_active_directory_administrator) | resource |
| [azurerm_postgresql_flexible_server_configuration.extensions](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/postgresql_flexible_server_configuration) | resource |
| [azurerm_postgresql_flexible_server_database.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/postgresql_flexible_server_database) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_databases"></a> [databases](#input\_databases) | Names of the databases to create | `set(string)` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Azure region of the server | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the PostgreSQL Flexible Server (unique across Azure) | `string` | n/a | yes |
| <a name="input_object_id"></a> [object\_id](#input\_object\_id) | Object ID of the Microsoft Entra administrator | `string` | n/a | yes |
| <a name="input_postgres_version"></a> [postgres\_version](#input\_postgres\_version) | PostgreSQL major version | `string` | `"16"` | no |
| <a name="input_principal_name"></a> [principal\_name](#input\_principal\_name) | Name of the Entra administrator, as shown in the directory | `string` | n/a | yes |
| <a name="input_principal_type"></a> [principal\_type](#input\_principal\_type) | Type of the Entra administrator | `string` | `"User"` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Name of the resource group | `string` | n/a | yes |
| <a name="input_sku_name"></a> [sku\_name](#input\_sku\_name) | Server SKU in the provider format, for example B\_Standard\_B1ms | `string` | `"B_Standard_B1ms"` | no |
| <a name="input_storage_mb"></a> [storage\_mb](#input\_storage\_mb) | Storage size in MB | `number` | `32768` | no |
| <a name="input_storage_tier"></a> [storage\_tier](#input\_storage\_tier) | Storage performance tier, or null to let Azure choose | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags of the PostgreSQL server | `map(string)` | n/a | yes |
| <a name="input_tenant_id"></a> [tenant\_id](#input\_tenant\_id) | Microsoft Entra tenant ID | `string` | n/a | yes |
| <a name="input_zone"></a> [zone](#input\_zone) | Availability zone, or null to let Azure choose | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_database_ids"></a> [database\_ids](#output\_database\_ids) | IDs of the created databases |
| <a name="output_entra_administrator_id"></a> [entra\_administrator\_id](#output\_entra\_administrator\_id) | ID of the Entra administrator assignment |
| <a name="output_server_fqdn"></a> [server\_fqdn](#output\_server\_fqdn) | Fully qualified domain name of the server |
| <a name="output_server_id"></a> [server\_id](#output\_server\_id) | ID of the PostgreSQL Flexible Server |
| <a name="output_server_name"></a> [server\_name](#output\_server\_name) | Name of the PostgreSQL Flexible Server |
<!-- END_TF_DOCS -->