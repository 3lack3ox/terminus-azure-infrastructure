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
| [azurerm_federated_identity_credential.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/federated_identity_credential) | resource |
| [azurerm_role_assignment.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_user_assigned_identity.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_federated_credential_name"></a> [federated\_credential\_name](#input\_federated\_credential\_name) | Name of the federated identity credential | `string` | n/a | yes |
| <a name="input_kubernetes_namespace"></a> [kubernetes\_namespace](#input\_kubernetes\_namespace) | Namespace containing the federated Kubernetes service account | `string` | `"terminus"` | no |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the identity | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the user-assigned managed identity | `string` | n/a | yes |
| <a name="input_oidc_issuer_url"></a> [oidc\_issuer\_url](#input\_oidc\_issuer\_url) | AKS OIDC issuer URL; null until the cluster exists | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group containing the identity | `string` | n/a | yes |
| <a name="input_role_assignments"></a> [role\_assignments](#input\_role\_assignments) | Azure RBAC assignments for this identity, keyed by a stable purpose | <pre>map(object({<br/>    scope                = string<br/>    role_definition_name = string<br/>  }))</pre> | `{}` | no |
| <a name="input_service_account_name"></a> [service\_account\_name](#input\_service\_account\_name) | Kubernetes service account name federated to this identity | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Required project tags | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_client_id"></a> [client\_id](#output\_client\_id) | Client ID used by workload identity federation |
| <a name="output_federated_identity_credential_id"></a> [federated\_identity\_credential\_id](#output\_federated\_identity\_credential\_id) | Federated credential ID, null until an OIDC issuer is supplied |
| <a name="output_id"></a> [id](#output\_id) | Resource ID of the user-assigned managed identity |
| <a name="output_name"></a> [name](#output\_name) | Name of the user-assigned managed identity |
| <a name="output_principal_id"></a> [principal\_id](#output\_principal\_id) | Principal ID used for Azure role assignments |
| <a name="output_role_assignment_ids"></a> [role\_assignment\_ids](#output\_role\_assignment\_ids) | Role assignment resource IDs keyed by assignment purpose |
<!-- END_TF_DOCS -->