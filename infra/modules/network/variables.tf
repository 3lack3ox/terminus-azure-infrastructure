variable "name" {
  description = "Name of the Virtual Network"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9._-]{0,62}[a-zA-Z0-9_]$", var.name))
    error_message = "VNet name must be 2 to 64 characters: letters, numbers, periods, hyphens and underscores."
  }
}

variable "location" {
  description = "Location of Virtual Network"
  type        = string
}

variable "resource_group_name" {
  description = "Name of resource group where Virtual Network will be created"
  type        = string
}

variable "address_space" {
  description = "The /16 address space of the VNet. The five subnets are derived from it."
  type        = string

  validation {
    condition     = can(cidrhost(var.address_space, 0)) && tonumber(split("/", var.address_space)[1]) == 16
    error_message = "address_space must be a valid /16 CIDR, for example 10.10.0.0/16."
  }
}

variable "nat_gateway_name" {
  description = "Name of the NAT Gateway"
  type        = string
}

variable "tags" {
  description = "Common tags applied to network resources"
  type        = map(string)

  validation {
    condition = alltrue([
      for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key
      )
    ])
    error_message = "Tags must include project, env, owner, and managed-by."
  }
}

variable "pip_name" {
  description = "Name of the NAT Gateway public IP"
  type        = string
}

variable "allocation_method" {
  description = "Allocation method of the NAT Gateway public IP"
  type        = string
  default     = "Static"

  validation {
    condition     = var.allocation_method == "Static"
    error_message = "A NAT Gateway public IP must use Static allocation."
  }
}

variable "nsg_names" {
  description = "Map of subnet names to their corresponding NSG names"
  type        = map(string)

  validation {
    condition     = contains(keys(var.nsg_names), "snet-appgw") && !contains(keys(var.nsg_names), "AzureBastionSubnet")
    error_message = "snet-appgw must have an NSG, and AzureBastionSubnet must not have one."
  }
}

variable "app_gateway_nsg_rule_names" {
  description = "Names for the inbound rules on the snet-appgw NSG"
  type = object({
    front_door_https = string
    gateway_manager  = string
    azure_lb         = string
  })
}

variable "nat_gateway_subnet_names" {
  description = "Names of the subnets associated with the NAT Gateway"
  type        = set(string)
}

variable "pip_sku" {
  description = "SKU of the NAT Gateway public IP"
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "StandardV2"], var.pip_sku)
    error_message = "SKU name must be Standard or StandardV2"
  }
}

variable "nat_gateway_sku" {
  description = "SKU of the NAT Gateway"
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "StandardV2"], var.nat_gateway_sku)
    error_message = "SKU name must be Standard or StandardV2"
  }
}
