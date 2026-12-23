variable "name" {
  description = "Application Gateway name, supplied by the root module"
  type        = string
}

variable "identity_name" {
  description = "Name of the user-assigned identity the Application Gateway uses to read its TLS certificate from Key Vault, supplied by the root module"
  type        = string
}

variable "public_ip_name" {
  description = "Public IP name, supplied by the root module"
  type        = string
}

variable "firewall_policy_name" {
  description = "WAF policy name, supplied by the root module"
  type        = string
}

variable "front_door_rule_name" {
  description = "WAF custom rule name, supplied by the root module"
  type        = string
}

variable "gateway_ip_configuration_name" {
  description = "Application Gateway IP configuration name, supplied by the root module"
  type        = string
}

variable "frontend_ip_configuration_name" {
  description = "Frontend IP configuration name, supplied by the root module"
  type        = string
}

variable "frontend_port_name" {
  description = "Frontend port name, supplied by the root module"
  type        = string
}

variable "backend_address_pool_name" {
  description = "Initial backend address pool name, supplied by the root module"
  type        = string
}

variable "backend_http_settings_name" {
  description = "Initial backend HTTP settings name, supplied by the root module"
  type        = string
}

variable "http_listener_name" {
  description = "Initial HTTPS listener name, supplied by the root module"
  type        = string
}

variable "request_routing_rule_name" {
  description = "Initial request routing rule name, supplied by the root module"
  type        = string
}

variable "ssl_certificate_name" {
  description = "SSL certificate configuration name, supplied by the root module"
  type        = string
}

variable "location" {
  description = "Azure region for the Application Gateway"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the gateway and public IP"
  type        = string
}

variable "resource_group_id" {
  description = "Resource group resource ID, exposed for the AKS AGIC role assignment"
  type        = string
}

variable "subnet_id" {
  description = "ID of the dedicated snet-appgw subnet"
  type        = string
}

variable "front_door_profile_guid" {
  description = "Front Door profile GUID value expected in the X-Azure-FDID request header"
  type        = string
}

variable "key_vault_id" {
  description = "Key Vault ID containing the Application Gateway TLS certificate"
  type        = string
}

variable "ssl_certificate_key_vault_secret_id" {
  description = "Versionless Key Vault secret ID for the base64-encoded PFX certificate"
  type        = string
}

variable "tags" {
  description = "Required project tags applied to the gateway, public IP and WAF policy"
  type        = map(string)

  validation {
    condition = alltrue([
      for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key)
    ])
    error_message = "Tags must include project, env, owner and managed-by."
  }
}

variable "minimum_capacity" {
  description = "Minimum autoscale capacity for the WAF_v2 gateway"
  type        = number
  default     = 1

  validation {
    condition     = var.minimum_capacity >= 0 && var.minimum_capacity <= 100
    error_message = "minimum_capacity must be between 0 and 100."
  }
}

variable "maximum_capacity" {
  description = "Maximum autoscale capacity for the WAF_v2 gateway"
  type        = number
  default     = 2

  validation {
    condition     = var.maximum_capacity >= 2 && var.maximum_capacity <= 125
    error_message = "maximum_capacity must be between 2 and 125."
  }
}

variable "public_ip_domain_name_label" {
  description = "DNS label of the gateway public IP, giving it a stable Azure name (label.region.cloudapp.azure.com) for a CNAME to point at"
  type        = string
}