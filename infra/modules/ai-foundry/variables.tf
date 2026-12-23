variable "name" {
  description = "Name of the AI Services account (also its subdomain, unique across Azure)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,62}[a-z0-9]$", var.name))
    error_message = "Name must be 2 to 64 characters: lowercase letters, numbers and hyphens."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Location of the account"
  type        = string
}

variable "sku_name" {
  description = "SKU of the AI Services account"
  type        = string
  default     = "S0"
}

variable "deployments" {
  description = "Model deployments, keyed by deployment name"
  type = map(object({
    model_name    = string
    model_version = string
    sku_name      = string
    capacity      = number
  }))
  default = {
    "gpt-5-mini" = {
      model_name    = "gpt-5-mini"
      model_version = "2025-08-07"
      sku_name      = "GlobalStandard"
      capacity      = 10
    }
    "text-embedding-3-small" = {
      model_name    = "text-embedding-3-small"
      model_version = "1"
      sku_name      = "GlobalStandard"
      capacity      = 10
    }
  }

  validation {
    condition     = alltrue([for d in values(var.deployments) : d.capacity >= 1 && d.capacity <= 100])
    error_message = "Capacity must stay small: between 1 and 100 (thousands of tokens per minute)."
  }
}

variable "tags" {
  description = "Tags of the AI Services account"
  type        = map(string)

  validation {
    condition     = alltrue([for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key)])
    error_message = "Tags must include project, env, owner and managed-by."
  }
}
