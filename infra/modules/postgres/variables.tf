variable "name" {
  description = "Name of the PostgreSQL Flexible Server (unique across Azure)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.name))
    error_message = "Name must be 3 to 63 characters: lowercase letters, numbers and hyphens, starting and ending with a letter or number."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region of the server"
  type        = string
}

variable "postgres_version" {
  description = "PostgreSQL major version"
  type        = string
  default     = "16"

  validation {
    condition     = contains(["15", "16", "17"], var.postgres_version)
    error_message = "postgres_version must be 15, 16 or 17."
  }
}

variable "sku_name" {
  description = "Server SKU in the provider format, for example B_Standard_B1ms"
  type        = string
  default     = "B_Standard_B1ms"

  validation {
    condition     = can(regex("^(B|GP|MO)_Standard_", var.sku_name))
    error_message = "sku_name must start with B_Standard_, GP_Standard_ or MO_Standard_."
  }
}

variable "storage_mb" {
  description = "Storage size in MB"
  type        = number
  default     = 32768

  validation {
    condition     = var.storage_mb >= 32768
    error_message = "storage_mb must be at least 32768."
  }
}

variable "storage_tier" {
  description = "Storage performance tier, or null to let Azure choose"
  type        = string
  default     = null
}

variable "zone" {
  description = "Availability zone, or null to let Azure choose"
  type        = string
  default     = null
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID"
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$", var.tenant_id))
    error_message = "tenant_id must be a GUID."
  }
}

variable "object_id" {
  description = "Object ID of the Microsoft Entra administrator"
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$", var.object_id))
    error_message = "object_id must be a GUID."
  }
}

variable "principal_name" {
  description = "Name of the Entra administrator, as shown in the directory"
  type        = string
}

variable "principal_type" {
  description = "Type of the Entra administrator"
  type        = string
  default     = "User"

  validation {
    condition     = contains(["User", "Group", "ServicePrincipal"], var.principal_type)
    error_message = "principal_type must be User, Group or ServicePrincipal."
  }
}

variable "databases" {
  description = "Names of the databases to create"
  type        = set(string)

  validation {
    condition     = alltrue([for d in var.databases : can(regex("^[a-z][a-z0-9_]{0,62}$", d))])
    error_message = "Database names must be lowercase letters, numbers and underscores, starting with a letter."
  }
}

variable "tags" {
  description = "Tags of the PostgreSQL server"
  type        = map(string)

  validation {
    condition     = alltrue([for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key)])
    error_message = "Tags must include project, env, owner and managed-by."
  }
}
