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
| [azurerm_cognitive_account.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cognitive_account) | resource |
| [azurerm_cognitive_deployment.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cognitive_deployment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_deployments"></a> [deployments](#input\_deployments) | Model deployments, keyed by deployment name | <pre>map(object({<br/>    model_name    = string<br/>    model_version = string<br/>    sku_name      = string<br/>    capacity      = number<br/>  }))</pre> | <pre>{<br/>  "gpt-5-mini": {<br/>    "capacity": 10,<br/>    "model_name": "gpt-5-mini",<br/>    "model_version": "2025-08-07",<br/>    "sku_name": "GlobalStandard"<br/>  },<br/>  "text-embedding-3-small": {<br/>    "capacity": 10,<br/>    "model_name": "text-embedding-3-small",<br/>    "model_version": "1",<br/>    "sku_name": "GlobalStandard"<br/>  }<br/>}</pre> | no |
| <a name="input_location"></a> [location](#input\_location) | Location of the account | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the AI Services account (also its subdomain, unique across Azure) | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Name of the resource group | `string` | n/a | yes |
| <a name="input_sku_name"></a> [sku\_name](#input\_sku\_name) | SKU of the AI Services account | `string` | `"S0"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags of the AI Services account | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_deployment_names"></a> [deployment\_names](#output\_deployment\_names) | Names of the model deployments |
| <a name="output_endpoint"></a> [endpoint](#output\_endpoint) | Endpoint of the account |
| <a name="output_id"></a> [id](#output\_id) | ID of the AI Services account |
| <a name="output_name"></a> [name](#output\_name) | Name of the AI Services account |
<!-- END_TF_DOCS -->