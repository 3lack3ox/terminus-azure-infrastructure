variable "name" {
  description = "Name of the Managed Redis instance"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,58}[a-z0-9]$", var.name))
    error_message = "Name must be 2 to 60 characters: lowercase letters, numbers and hyphens."
  }
}

variable "resource_group_name" {
  description = "Resource group where the Managed Redis is created"
  type        = string
}

variable "location" {
  description = "Location of the Managed Redis"
  type        = string
}

variable "sku_name" {
  description = "SKU of the Managed Redis"
  type        = string
  default     = "Balanced_B0"

  validation {
    condition     = can(regex("^(Balanced|ComputeOptimized|MemoryOptimized|FlashOptimized)_", var.sku_name))
    error_message = "sku_name must start with Balanced_, ComputeOptimized_, MemoryOptimized_ or FlashOptimized_."
  }
}

variable "public_network_access" {
  description = "Public network access setting"
  type        = string
  default     = "Disabled"

  validation {
    condition     = var.public_network_access == "Disabled"
    error_message = "Public network access must be Disabled: nothing is ever public."
  }
}

variable "tags" {
  description = "Tags of the Managed Redis"
  type        = map(string)

  validation {
    condition     = alltrue([for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key)])
    error_message = "Tags must include project, env, owner and managed-by."
  }
}

variable "high_availability_enabled" {
  description = "Whether high availability is enabled for Managed Redis."
  type        = bool
}