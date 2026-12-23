variable "environment" {
  description = "Environment name: dev, staging or prod"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

variable "owner" {
  description = "Owner tag value"
  type        = string
}

variable "log_retention_days" {
  description = "Days to keep Log Analytics data"
  type        = number
  default     = 30
}

variable "regions" {
  description = "Regional configuration for the Terminus environment"
  type = map(object({
    location         = string
    address_space    = string
    postgres_sku     = optional(string, "B_Standard_B1ms")
    origin_host_name = optional(string)
  }))

  validation {
    condition = alltrue([
      for region in values(var.regions) :
      can(cidrhost(region.address_space, 0))
    ])

    error_message = "Each region must have a valid IPv4 CIDR address space."
  }
}

variable "databases" {
  description = "Names of the PostgreSQL databases"
  type        = set(string)
}

variable "global_region" {
  description = "Key of the region (from var.regions) that hosts the global resource group"
  type        = string

  validation {
    condition     = contains(keys(var.regions), var.global_region)
    error_message = "global_region must be one of the keys in var.regions."
  }
}

variable "principal_name" {
  description = "Name of the Entra administrator for PostgreSQL"
  type        = string
}

variable "admin_ssh_public_key" {
  description = "SSH public key (the public half only) for the administrator"
  type        = string
}

variable "high_availability_enabled" {
  description = "Settings to enable high availability for the Managed Redis instance."
  type        = bool
}

variable "services" {
  description = "Terminus services that require workload identities"
  type        = set(string)
}

variable "enable_bastion" {
  description = "Whether to create Azure Bastion in each region. Off by default because it bills by the hour and needs a public IP"
  type        = bool
  default     = false
}

variable "domain_name" {
  description = "DNS name under which each region's gateway is published, such as dev.3lack3ox.space. Hosts are <region key>.<domain_name>. Null falls back to the gateway IP addresses"
  type        = string
  default     = null
}