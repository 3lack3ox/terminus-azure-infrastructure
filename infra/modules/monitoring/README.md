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
| [azurerm_monitor_diagnostic_setting.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_diagnostic_setting) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_log_analytics_workspace_id"></a> [log\_analytics\_workspace\_id](#input\_log\_analytics\_workspace\_id) | ID of the global Log Analytics workspace that receives the logs | `string` | n/a | yes |
| <a name="input_targets"></a> [targets](#input\_targets) | Resources to send diagnostics to Log Analytics, keyed by purpose: the setting name and the resource ID, with optional log category group and metrics switch | <pre>map(object({<br/>    name               = string<br/>    resource_id        = string<br/>    log_category_group = optional(string, "allLogs")<br/>    metrics_enabled    = optional(bool, true)<br/>  }))</pre> | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_diagnostic_setting_ids"></a> [diagnostic\_setting\_ids](#output\_diagnostic\_setting\_ids) | IDs of the diagnostic settings, keyed by target |
<!-- END_TF_DOCS -->