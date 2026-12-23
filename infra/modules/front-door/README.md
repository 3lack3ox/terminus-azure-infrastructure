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
| [azurerm_cdn_frontdoor_endpoint.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cdn_frontdoor_endpoint) | resource |
| [azurerm_cdn_frontdoor_firewall_policy.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cdn_frontdoor_firewall_policy) | resource |
| [azurerm_cdn_frontdoor_origin.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cdn_frontdoor_origin) | resource |
| [azurerm_cdn_frontdoor_origin_group.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cdn_frontdoor_origin_group) | resource |
| [azurerm_cdn_frontdoor_profile.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cdn_frontdoor_profile) | resource |
| [azurerm_cdn_frontdoor_route.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cdn_frontdoor_route) | resource |
| [azurerm_cdn_frontdoor_security_policy.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cdn_frontdoor_security_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_endpoint_name"></a> [endpoint\_name](#input\_endpoint\_name) | Front Door endpoint name, supplied by the root module | `string` | n/a | yes |
| <a name="input_firewall_policy_name"></a> [firewall\_policy\_name](#input\_firewall\_policy\_name) | Front Door WAF policy name, supplied by the root module | `string` | n/a | yes |
| <a name="input_origin_certificate_name_check_enabled"></a> [origin\_certificate\_name\_check\_enabled](#input\_origin\_certificate\_name\_check\_enabled) | Whether Front Door checks the origin certificate name matches the host name | `bool` | `true` | no |
| <a name="input_origin_group_name"></a> [origin\_group\_name](#input\_origin\_group\_name) | Origin group name, supplied by the root module | `string` | n/a | yes |
| <a name="input_origins"></a> [origins](#input\_origins) | One origin per region, keyed by region: its name and the App Gateway public IP address | <pre>map(object({<br/>    name      = string<br/>    host_name = string<br/>  }))</pre> | n/a | yes |
| <a name="input_probe_interval_in_seconds"></a> [probe\_interval\_in\_seconds](#input\_probe\_interval\_in\_seconds) | Seconds between health probes | `number` | `10` | no |
| <a name="input_probe_path"></a> [probe\_path](#input\_probe\_path) | Path of the health probe | `string` | `"/api/identity/ready"` | no |
| <a name="input_probe_sample_size"></a> [probe\_sample\_size](#input\_probe\_sample\_size) | Number of recent probes used to judge an origin's health | `number` | `4` | no |
| <a name="input_probe_successful_samples_required"></a> [probe\_successful\_samples\_required](#input\_probe\_successful\_samples\_required) | Probes out of the sample that must succeed for an origin to count as healthy | `number` | `3` | no |
| <a name="input_profile_name"></a> [profile\_name](#input\_profile\_name) | Front Door profile name, supplied by the root module | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group of the Front Door profile and WAF policy | `string` | n/a | yes |
| <a name="input_route_name"></a> [route\_name](#input\_route\_name) | Route name, supplied by the root module | `string` | n/a | yes |
| <a name="input_security_policy_name"></a> [security\_policy\_name](#input\_security\_policy\_name) | Security policy name that attaches the WAF policy to the endpoint, supplied by the root module | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Required project tags | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_endpoint_host_name"></a> [endpoint\_host\_name](#output\_endpoint\_host\_name) | Public host name of the Front Door endpoint |
| <a name="output_id"></a> [id](#output\_id) | Front Door profile resource ID |
| <a name="output_profile_guid"></a> [profile\_guid](#output\_profile\_guid) | Front Door profile GUID, sent as the X-Azure-FDID header |
<!-- END_TF_DOCS -->