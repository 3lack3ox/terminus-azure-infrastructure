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
| [azurerm_application_gateway.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/application_gateway) | resource |
| [azurerm_public_ip.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/public_ip) | resource |
| [azurerm_role_assignment.certificate_reader](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_user_assigned_identity.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |
| [azurerm_web_application_firewall_policy.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/web_application_firewall_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_backend_address_pool_name"></a> [backend\_address\_pool\_name](#input\_backend\_address\_pool\_name) | Initial backend address pool name, supplied by the root module | `string` | n/a | yes |
| <a name="input_backend_http_settings_name"></a> [backend\_http\_settings\_name](#input\_backend\_http\_settings\_name) | Initial backend HTTP settings name, supplied by the root module | `string` | n/a | yes |
| <a name="input_firewall_policy_name"></a> [firewall\_policy\_name](#input\_firewall\_policy\_name) | WAF policy name, supplied by the root module | `string` | n/a | yes |
| <a name="input_front_door_profile_guid"></a> [front\_door\_profile\_guid](#input\_front\_door\_profile\_guid) | Front Door profile GUID value expected in the X-Azure-FDID request header | `string` | n/a | yes |
| <a name="input_front_door_rule_name"></a> [front\_door\_rule\_name](#input\_front\_door\_rule\_name) | WAF custom rule name, supplied by the root module | `string` | n/a | yes |
| <a name="input_frontend_ip_configuration_name"></a> [frontend\_ip\_configuration\_name](#input\_frontend\_ip\_configuration\_name) | Frontend IP configuration name, supplied by the root module | `string` | n/a | yes |
| <a name="input_frontend_port_name"></a> [frontend\_port\_name](#input\_frontend\_port\_name) | Frontend port name, supplied by the root module | `string` | n/a | yes |
| <a name="input_gateway_ip_configuration_name"></a> [gateway\_ip\_configuration\_name](#input\_gateway\_ip\_configuration\_name) | Application Gateway IP configuration name, supplied by the root module | `string` | n/a | yes |
| <a name="input_http_listener_name"></a> [http\_listener\_name](#input\_http\_listener\_name) | Initial HTTPS listener name, supplied by the root module | `string` | n/a | yes |
| <a name="input_identity_name"></a> [identity\_name](#input\_identity\_name) | Name of the user-assigned identity the Application Gateway uses to read its TLS certificate from Key Vault, supplied by the root module | `string` | n/a | yes |
| <a name="input_key_vault_id"></a> [key\_vault\_id](#input\_key\_vault\_id) | Key Vault ID containing the Application Gateway TLS certificate | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the Application Gateway | `string` | n/a | yes |
| <a name="input_maximum_capacity"></a> [maximum\_capacity](#input\_maximum\_capacity) | Maximum autoscale capacity for the WAF\_v2 gateway | `number` | `2` | no |
| <a name="input_minimum_capacity"></a> [minimum\_capacity](#input\_minimum\_capacity) | Minimum autoscale capacity for the WAF\_v2 gateway | `number` | `1` | no |
| <a name="input_name"></a> [name](#input\_name) | Application Gateway name, supplied by the root module | `string` | n/a | yes |
| <a name="input_public_ip_domain_name_label"></a> [public\_ip\_domain\_name\_label](#input\_public\_ip\_domain\_name\_label) | DNS label of the gateway public IP, giving it a stable Azure name (label.region.cloudapp.azure.com) for a CNAME to point at | `string` | n/a | yes |
| <a name="input_public_ip_name"></a> [public\_ip\_name](#input\_public\_ip\_name) | Public IP name, supplied by the root module | `string` | n/a | yes |
| <a name="input_request_routing_rule_name"></a> [request\_routing\_rule\_name](#input\_request\_routing\_rule\_name) | Initial request routing rule name, supplied by the root module | `string` | n/a | yes |
| <a name="input_resource_group_id"></a> [resource\_group\_id](#input\_resource\_group\_id) | Resource group resource ID, exposed for the AKS AGIC role assignment | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group containing the gateway and public IP | `string` | n/a | yes |
| <a name="input_ssl_certificate_key_vault_secret_id"></a> [ssl\_certificate\_key\_vault\_secret\_id](#input\_ssl\_certificate\_key\_vault\_secret\_id) | Versionless Key Vault secret ID for the base64-encoded PFX certificate | `string` | n/a | yes |
| <a name="input_ssl_certificate_name"></a> [ssl\_certificate\_name](#input\_ssl\_certificate\_name) | SSL certificate configuration name, supplied by the root module | `string` | n/a | yes |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | ID of the dedicated snet-appgw subnet | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Required project tags applied to the gateway, public IP and WAF policy | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_firewall_policy_id"></a> [firewall\_policy\_id](#output\_firewall\_policy\_id) | WAF policy resource ID associated with the gateway |
| <a name="output_id"></a> [id](#output\_id) | Application Gateway resource ID |
| <a name="output_name"></a> [name](#output\_name) | Application Gateway name |
| <a name="output_public_ip_address"></a> [public\_ip\_address](#output\_public\_ip\_address) | Application Gateway frontend public IP address |
| <a name="output_public_ip_fqdn"></a> [public\_ip\_fqdn](#output\_public\_ip\_fqdn) | Azure DNS name of the gateway public IP |
| <a name="output_public_ip_id"></a> [public\_ip\_id](#output\_public\_ip\_id) | Application Gateway frontend public IP resource ID |
| <a name="output_resource_group_id"></a> [resource\_group\_id](#output\_resource\_group\_id) | Resource group ID used by the Application Gateway |
| <a name="output_subnet_id"></a> [subnet\_id](#output\_subnet\_id) | Subnet ID used by the Application Gateway |
<!-- END_TF_DOCS -->