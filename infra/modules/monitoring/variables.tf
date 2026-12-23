variable "log_analytics_workspace_id" {
  description = "ID of the global Log Analytics workspace that receives the logs"
  type        = string
}

variable "targets" {
  description = "Resources to send diagnostics to Log Analytics, keyed by purpose: the setting name and the resource ID, with optional log category group and metrics switch"
  type = map(object({
    name               = string
    resource_id        = string
    log_category_group = optional(string, "allLogs")
    metrics_enabled    = optional(bool, true)
  }))
}