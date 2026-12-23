variable "name" {
  description = "Name of the Log Analytics Workspace"
  type        = string
}

variable "location" {
  description = "Location of the Log Analytics Workspace is created"
  type        = string
}

variable "resource_group_name" {
  description = "Name of resource group where the Log Analytics Workspace is created"
  type        = string
}

variable "sku_name" {
  description = "SKU of the Log Analytics Workspace"
  type        = string
  default     = "PerGB2018"

  validation {
    condition     = contains(["PerGB2018", "PerNode", "Premium", "Standalone", "Standard", "CapacityReservation", "LACluster", "Unlimited"], var.sku_name)
    error_message = "SKU name must be PerGB2018, PerNode, Premium, Standalone, Standard, CapacityReservation, LACluster or Unlimited."
  }
}

variable "tags" {
  description = "Tags of the Log Analytics Workspace"
  type        = map(string)

  validation {
    condition = alltrue([
      for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key
      )
    ])
    error_message = "Tags must include project, env, owner, and managed-by."
  }
}

variable "retention_in_days" {
  description = "Number of days to keep data in the workspace"
  type        = number
  default     = 30

  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "Retention must be between 30 and 730 days."
  }
}
