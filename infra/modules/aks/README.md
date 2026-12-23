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
| [azurerm_kubernetes_cluster.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster) | resource |
| [azurerm_kubernetes_cluster_node_pool.ai](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster_node_pool) | resource |
| [azurerm_kubernetes_cluster_node_pool.workload](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster_node_pool) | resource |
| [azurerm_role_assignment.acr_pull](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.agic](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.cluster](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.cluster_network](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_user_assigned_identity.cluster](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_acr_id"></a> [acr\_id](#input\_acr\_id) | ID of the global container registry (kubelet gets AcrPull) | `string` | n/a | yes |
| <a name="input_ai_pool"></a> [ai\_pool](#input\_ai\_pool) | AI pool settings (autoscales from zero) | <pre>object({<br/>    vm_size   = string<br/>    min_count = number<br/>    max_count = number<br/>  })</pre> | <pre>{<br/>  "max_count": 1,<br/>  "min_count": 0,<br/>  "vm_size": "Standard_D2s_v7"<br/>}</pre> | no |
| <a name="input_application_gateway"></a> [application\_gateway](#input\_application\_gateway) | App Gateway for the AGIC add-on, or null | <pre>object({<br/>    id                = string<br/>    subnet_id         = string<br/>    resource_group_id = string<br/>  })</pre> | `null` | no |
| <a name="input_cluster_role_assignments"></a> [cluster\_role\_assignments](#input\_cluster\_role\_assignments) | AKS RBAC roles on the cluster, keyed by purpose | <pre>map(object({<br/>    principal_id         = string<br/>    role_definition_name = string<br/>    principal_type       = string<br/>  }))</pre> | `{}` | no |
| <a name="input_control_plane_identity_name"></a> [control\_plane\_identity\_name](#input\_control\_plane\_identity\_name) | Name of the user-assigned identity used by the AKS control plane | `string` | n/a | yes |
| <a name="input_dns_service_ip"></a> [dns\_service\_ip](#input\_dns\_service\_ip) | DNS service IP inside the service CIDR | `string` | `"172.16.0.10"` | no |
| <a name="input_kubernetes_version"></a> [kubernetes\_version](#input\_kubernetes\_version) | Kubernetes version, or null for the current default | `string` | `null` | no |
| <a name="input_location"></a> [location](#input\_location) | Location of the cluster | `string` | n/a | yes |
| <a name="input_log_analytics_workspace_id"></a> [log\_analytics\_workspace\_id](#input\_log\_analytics\_workspace\_id) | ID of the global Log Analytics workspace (Container Insights) | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the AKS cluster | `string` | n/a | yes |
| <a name="input_node_resource_group_name"></a> [node\_resource\_group\_name](#input\_node\_resource\_group\_name) | Name of the node resource group, or null for the Azure default | `string` | `null` | no |
| <a name="input_pod_cidr"></a> [pod\_cidr](#input\_pod\_cidr) | Pod CIDR for the overlay network | `string` | `"192.168.0.0/16"` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group of the cluster | `string` | n/a | yes |
| <a name="input_service_cidr"></a> [service\_cidr](#input\_service\_cidr) | Service CIDR, which must not overlap any VNet | `string` | `"172.16.0.0/16"` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | ID of snet-aks | `string` | n/a | yes |
| <a name="input_system_pool"></a> [system\_pool](#input\_system\_pool) | System pool settings (it cannot scale to zero) | <pre>object({<br/>    vm_size    = string<br/>    node_count = number<br/>  })</pre> | <pre>{<br/>  "node_count": 1,<br/>  "vm_size": "Standard_D2s_v7"<br/>}</pre> | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags of the cluster and pools | `map(string)` | n/a | yes |
| <a name="input_tenant_id"></a> [tenant\_id](#input\_tenant\_id) | Microsoft Entra tenant ID | `string` | n/a | yes |
| <a name="input_workload_pool"></a> [workload\_pool](#input\_workload\_pool) | Workload pool settings | <pre>object({<br/>    vm_size   = string<br/>    min_count = number<br/>    max_count = number<br/>  })</pre> | <pre>{<br/>  "max_count": 2,<br/>  "min_count": 1,<br/>  "vm_size": "Standard_D2s_v7"<br/>}</pre> | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_agic_object_id"></a> [agic\_object\_id](#output\_agic\_object\_id) | Object ID of the AGIC add-on identity, or null |
| <a name="output_id"></a> [id](#output\_id) | ID of the AKS cluster |
| <a name="output_kubelet_object_id"></a> [kubelet\_object\_id](#output\_kubelet\_object\_id) | Object ID of the kubelet identity |
| <a name="output_name"></a> [name](#output\_name) | Name of the AKS cluster |
| <a name="output_node_resource_group"></a> [node\_resource\_group](#output\_node\_resource\_group) | Name of the node resource group |
| <a name="output_oidc_issuer_url"></a> [oidc\_issuer\_url](#output\_oidc\_issuer\_url) | OIDC issuer URL used by the federated credentials |
<!-- END_TF_DOCS -->