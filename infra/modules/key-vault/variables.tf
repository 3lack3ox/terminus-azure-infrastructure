variable "name" {
  description = "Name of the Key Vault"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9-]{3,24}$", var.name))
    error_message = "Key Vault name must contain 3 to 24 characters that can only be numbers (0-9), letters (a-z, A-Z), and hyphens (-)."
  }
}

variable "location" {
  description = "Location of the Key Vault"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group where the Key Vault will be created"
  type        = string
}

variable "tenant_id" {
  description = "Tenant ID of the Key Vault"
  type        = string
}

variable "sku_name" {
  description = "The SKU name of the Key Vault"
  type        = string

  validation {
    condition     = contains(["standard", "premium"], var.sku_name)
    error_message = "SKU name must be standard or premium"
  }
}

variable "tags" {
  description = "Tags of the Key Vault"
  type        = map(string)

  validation {
    condition = alltrue([
      for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key
      )
    ])
    error_message = "Tags must include project, env, owner, and managed-by."
  }
}

variable "soft_delete_retention_days" {
  description = "Days a deleted Key Vault is kept before it can be purged"
  type        = number
  default     = 7

  validation {
    condition     = var.soft_delete_retention_days >= 7 && var.soft_delete_retention_days <= 90
    error_message = "Retention must be between 7 and 90 days."
  }
}
