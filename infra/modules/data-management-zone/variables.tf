variable "project_prefix" {
  description = "Short unique prefix for resource names."
  type        = string
}

variable "location" {
  description = "Primary Azure region."
  type        = string
}

variable "allowed_locations" {
  description = "Allowed Azure regions enforced by Azure Policy."
  type        = list(string)
}

variable "hub_address_space" {
  description = "CIDR block for the Hub VNet."
  type        = string
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}
