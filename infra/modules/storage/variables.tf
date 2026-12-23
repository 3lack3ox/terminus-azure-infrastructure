variable "name" {
  description = "Name of the Storage Account"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "Storage account names must be 3 to 24 characters, lowercase letters and numbers only."
  }
}

variable "location" {
  description = "Location of the Storage Account"
  type        = string
}

variable "resource_group_name" {
  description = "The resource group where the Storage Account will be created"
  type        = string
}

variable "account_kind" {
  description = "The kind of Storage Account"
  type        = string
  default     = "StorageV2"
}

variable "account_tier" {
  description = "The tier used for the Storage Account"
  type        = string

  validation {
    condition     = contains(["Standard", "Premium"], var.account_tier)
    error_message = "account_tier must be Standard or Premium."
  }
}

variable "account_replication_type" {
  description = "The type of replication to use for the Storage Account"
  type        = string

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS", "ZRS", "GZRS", "RAGZRS"], var.account_replication_type)
    error_message = "account_replication_type must be LRS, GRS, RAGRS, ZRS, GZRS or RAGZRS."
  }
}

variable "public_network_access" {
  description = "The public network settings of the Storage Account"
  type        = string
  default     = "Disabled"

  validation {
    condition     = var.public_network_access == "Disabled"
    error_message = "Public network access must be Disabled: nothing is ever public."
  }
}

variable "allow_nested_items_to_be_public" {
  description = "The settings to allow/disallow nested items within Account opt into being public"
  type        = bool
  default     = false

  validation {
    condition     = var.allow_nested_items_to_be_public == false
    error_message = "Nested items should not be allowed to go public."
  }
}

variable "min_tls_version" {
  description = "The minimum supported TLS version for the Storage Account"
  type        = string
  default     = "TLS1_2"

  validation {
    condition     = var.min_tls_version == "TLS1_2"
    error_message = "min_tls_version must be TLS1_2."
  }
}

variable "storage_container_name" {
  description = "Name of the Storage Container"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{2,62}$", var.storage_container_name)) && !strcontains(var.storage_container_name, "--")
    error_message = "Storage container name must be 3 to 63 characters, lowercase letters, numbers, and hyphens, Start with lowercase letter or number, can't use consecutive hyphens."
  }
}

variable "container_access_type" {
  description = "The Access level configured for the Container"
  type        = string
  default     = "private"

  validation {
    condition     = var.container_access_type == "private"
    error_message = "Access level on container must be private: nothing is ever public."
  }
}


variable "tags" {
  description = "Common tags for storage related resource"
  type        = map(string)

  validation {
    condition = alltrue([
      for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key
      )
    ])
    error_message = "Tags must include project, env, owner, and managed-by."
  }
}