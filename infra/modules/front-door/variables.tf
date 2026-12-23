variable "profile_name" {
  description = "Front Door profile name, supplied by the root module"
  type        = string
}

variable "endpoint_name" {
  description = "Front Door endpoint name, supplied by the root module"
  type        = string
}

variable "origin_group_name" {
  description = "Origin group name, supplied by the root module"
  type        = string
}

variable "route_name" {
  description = "Route name, supplied by the root module"
  type        = string
}

variable "firewall_policy_name" {
  description = "Front Door WAF policy name, supplied by the root module"
  type        = string
}

variable "security_policy_name" {
  description = "Security policy name that attaches the WAF policy to the endpoint, supplied by the root module"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the Front Door profile and WAF policy"
  type        = string
}

variable "origins" {
  description = "One origin per region, keyed by region: its name and the App Gateway public IP address"
  type = map(object({
    name      = string
    host_name = string
  }))
}

variable "origin_certificate_name_check_enabled" {
  description = "Whether Front Door checks the origin certificate name matches the host name"
  type        = bool
  default     = true
}

variable "probe_path" {
  description = "Path of the health probe"
  type        = string
  default     = "/api/identity/ready"
}

variable "probe_interval_in_seconds" {
  description = "Seconds between health probes"
  type        = number
  default     = 10
}

variable "probe_sample_size" {
  description = "Number of recent probes used to judge an origin's health"
  type        = number
  default     = 4
}

variable "probe_successful_samples_required" {
  description = "Probes out of the sample that must succeed for an origin to count as healthy"
  type        = number
  default     = 3

  validation {
    condition     = var.probe_successful_samples_required <= var.probe_sample_size
    error_message = "successful_samples_required cannot exceed sample_size."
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