<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.17.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 5.13.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 5.13.0 |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_ai_foundry"></a> [ai\_foundry](#module\_ai\_foundry) | ../modules/ai-foundry | n/a |
| <a name="module_aks"></a> [aks](#module\_aks) | ../modules/aks | n/a |
| <a name="module_app_gateway"></a> [app\_gateway](#module\_app\_gateway) | ../modules/app-gateway | n/a |
| <a name="module_bastion"></a> [bastion](#module\_bastion) | ../modules/bastion | n/a |
| <a name="module_container_registry"></a> [container\_registry](#module\_container\_registry) | ../modules/container-registry | n/a |
| <a name="module_front_door"></a> [front\_door](#module\_front\_door) | ../modules/front-door | n/a |
| <a name="module_identity"></a> [identity](#module\_identity) | ../modules/identity | n/a |
| <a name="module_key_vault"></a> [key\_vault](#module\_key\_vault) | ../modules/key-vault | n/a |
| <a name="module_log_analytics"></a> [log\_analytics](#module\_log\_analytics) | ../modules/log-analytics | n/a |
| <a name="module_monitoring"></a> [monitoring](#module\_monitoring) | ../modules/monitoring | n/a |
| <a name="module_network"></a> [network](#module\_network) | ../modules/network | n/a |
| <a name="module_observability"></a> [observability](#module\_observability) | ../modules/observability | n/a |
| <a name="module_ops_vm"></a> [ops\_vm](#module\_ops\_vm) | ../modules/ops-vm | n/a |
| <a name="module_postgres"></a> [postgres](#module\_postgres) | ../modules/postgres | n/a |
| <a name="module_private_dns"></a> [private\_dns](#module\_private\_dns) | ../modules/private-dns | n/a |
| <a name="module_private_endpoints"></a> [private\_endpoints](#module\_private\_endpoints) | ../modules/private-endpoint | n/a |
| <a name="module_redis"></a> [redis](#module\_redis) | ../modules/redis | n/a |
| <a name="module_resource_group"></a> [resource\_group](#module\_resource\_group) | ../modules/resource-group | n/a |
| <a name="module_resource_group_global"></a> [resource\_group\_global](#module\_resource\_group\_global) | ../modules/resource-group | n/a |
| <a name="module_storage"></a> [storage](#module\_storage) | ../modules/storage | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [terraform_data.workspace_guard](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |
| [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_admin_ssh_public_key"></a> [admin\_ssh\_public\_key](#input\_admin\_ssh\_public\_key) | SSH public key (the public half only) for the administrator | `string` | n/a | yes |
| <a name="input_databases"></a> [databases](#input\_databases) | Names of the PostgreSQL databases | `set(string)` | n/a | yes |
| <a name="input_domain_name"></a> [domain\_name](#input\_domain\_name) | DNS name under which each region's gateway is published, such as dev.3lack3ox.space. Hosts are <region key>.<domain\_name>. Null falls back to the gateway IP addresses | `string` | `null` | no |
| <a name="input_enable_bastion"></a> [enable\_bastion](#input\_enable\_bastion) | Whether to create Azure Bastion in each region. Off by default because it bills by the hour and needs a public IP | `bool` | `false` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name: dev, staging or prod | `string` | n/a | yes |
| <a name="input_global_region"></a> [global\_region](#input\_global\_region) | Key of the region (from var.regions) that hosts the global resource group | `string` | n/a | yes |
| <a name="input_high_availability_enabled"></a> [high\_availability\_enabled](#input\_high\_availability\_enabled) | Settings to enable high availability for the Managed Redis instance. | `bool` | n/a | yes |
| <a name="input_log_retention_days"></a> [log\_retention\_days](#input\_log\_retention\_days) | Days to keep Log Analytics data | `number` | `30` | no |
| <a name="input_owner"></a> [owner](#input\_owner) | Owner tag value | `string` | n/a | yes |
| <a name="input_principal_name"></a> [principal\_name](#input\_principal\_name) | Name of the Entra administrator for PostgreSQL | `string` | n/a | yes |
| <a name="input_regions"></a> [regions](#input\_regions) | Regional configuration for the Terminus environment | <pre>map(object({<br/>    location         = string<br/>    address_space    = string<br/>    postgres_sku     = optional(string, "B_Standard_B1ms")<br/>    origin_host_name = optional(string)<br/>  }))</pre> | n/a | yes |
| <a name="input_services"></a> [services](#input\_services) | Terminus services that require workload identities | `set(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_acr_login_server"></a> [acr\_login\_server](#output\_acr\_login\_server) | Login server of the shared container registry |
| <a name="output_ai_endpoints"></a> [ai\_endpoints](#output\_ai\_endpoints) | AI Services endpoints by region |
| <a name="output_federated_identity_credential_ids"></a> [federated\_identity\_credential\_ids](#output\_federated\_identity\_credential\_ids) | Federated identity credential IDs by region and service |
| <a name="output_identity_client_ids"></a> [identity\_client\_ids](#output\_identity\_client\_ids) | Managed identity client IDs by region and service |
| <a name="output_identity_ids"></a> [identity\_ids](#output\_identity\_ids) | Managed identity resource IDs by region and service |
| <a name="output_identity_principal_ids"></a> [identity\_principal\_ids](#output\_identity\_principal\_ids) | Managed identity principal IDs by region and service |
| <a name="output_key_vault_uris"></a> [key\_vault\_uris](#output\_key\_vault\_uris) | Key Vault URIs by region |
| <a name="output_log_analytics_workspace_id"></a> [log\_analytics\_workspace\_id](#output\_log\_analytics\_workspace\_id) | ID of the shared Log Analytics workspace |
| <a name="output_ops_vm_names"></a> [ops\_vm\_names](#output\_ops\_vm\_names) | Ops VM names by region |
| <a name="output_postgres_fqdns"></a> [postgres\_fqdns](#output\_postgres\_fqdns) | PostgreSQL server names by region |
| <a name="output_redis_hostnames"></a> [redis\_hostnames](#output\_redis\_hostnames) | Redis hostnames by region |
| <a name="output_resource_group_names"></a> [resource\_group\_names](#output\_resource\_group\_names) | Regional resource group names |
| <a name="output_storage_account_names"></a> [storage\_account\_names](#output\_storage\_account\_names) | Storage account names by region |
| <a name="output_subnet_ids"></a> [subnet\_ids](#output\_subnet\_ids) | Subnet IDs by region |
| <a name="output_vnet_ids"></a> [vnet\_ids](#output\_vnet\_ids) | VNet IDs by region |
<!-- END_TF_DOCS -->
