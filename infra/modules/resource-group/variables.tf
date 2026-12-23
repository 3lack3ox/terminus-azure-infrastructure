variable "name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Location of the resource"
  type        = string
}

variable "tags" {
  description = "Tag for the resource"
  type        = map(string)

  validation {
    condition = alltrue([
      for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key
      )
    ])
    error_message = "Tags must include project, env, owner, and managed-by."
  }
}
