variable "private_endpoint_names" {
  description = "Names of the private endpoints, keyed by service"
  type        = map(string)

  validation {
    condition = alltrue([
      for k in keys(var.private_endpoint_names) :
      contains(keys(var.connection_names), k) &&
      contains(keys(var.dns_zone_group_names), k) &&
      contains(keys(var.private_connection_resource_ids), k) &&
      contains(keys(var.subresource_names), k) &&
      contains(keys(var.private_dns_zone_ids), k)
    ])
    error_message = "Every service key must appear in all the endpoint maps (connection_names, dns_zone_group_names, private_connection_resource_ids, subresource_names, private_dns_zone_ids)."
  }
}

variable "location" {
  description = "Location of the private endpoints"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group where the endpoints are created"
  type        = string
}

variable "connection_names" {
  description = "Names of the private service connections, keyed by service"
  type        = map(string)
}

variable "dns_zone_group_names" {
  description = "Names of the private DNS zone groups, keyed by service"
  type        = map(string)
}

variable "private_connection_resource_ids" {
  description = "IDs of the resources to connect to, keyed by service"
  type        = map(string)
}

variable "subresource_names" {
  description = "Target subresource names, keyed by service"
  type        = map(list(string))
}

variable "private_dns_zone_ids" {
  description = "IDs of the DNS zones to register in, keyed by service"
  type        = map(list(string))
}

variable "subnet_id" {
  description = "ID of the snet-private-endpoints subnet"
  type        = string
}

variable "tags" {
  description = "Tags of the private endpoints"
  type        = map(string)

  validation {
    condition     = alltrue([for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key)])
    error_message = "Tags must include project, env, owner and managed-by."
  }
}
