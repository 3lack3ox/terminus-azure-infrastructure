variable "workspace_name" {
  description = "Azure Monitor workspace name, supplied by the root module"
  type        = string
}

variable "data_collection_rule_name" {
  description = "Data collection rule name, supplied by the root module"
  type        = string
}

variable "grafana_name" {
  description = "Managed Grafana name, supplied by the root module"
  type        = string
}

variable "location" {
  description = "Azure region of the workspace, rule and Grafana"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the workspace, rule and Grafana"
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "ID of the global Log Analytics workspace that Grafana may read"
  type        = string
}

variable "clusters" {
  description = "AKS clusters to collect Prometheus metrics from, keyed by region: the cluster ID and the rule association name"
  type = map(object({
    cluster_id            = string
    location              = string
    rule_association_name = string
  }))
}

variable "public_network_access_enabled" {
  description = "Whether the Azure Monitor workspace and Grafana accept public traffic. False keeps them out of reach of the internet"
  type        = bool
  default     = false
}

variable "grafana_major_version" {
  description = "Major version of Grafana to deploy"
  type        = string
  default     = "12"

  validation {
    condition     = contains(["12", "13"], var.grafana_major_version)
    error_message = "grafana_major_version must be 12 or 13."
  }
}

variable "tags" {
  description = "Required project tags"
  type        = map(string)

  validation {
    condition = alltrue([
      for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key)
    ])
    error_message = "Tags must include project, env, owner and managed-by."
  }
}