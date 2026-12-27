variable "project_prefix" {
  description = "Short unique prefix for global Azure resource names (lowercase alphanumeric, 3-8 chars)."
  type        = string
  default     = "dmak26"

  validation {
    condition     = can(regex("^[a-z0-9]{3,8}$", var.project_prefix))
    error_message = "project_prefix must be 3-8 lowercase alphanumeric characters."
  }
}

variable "location" {
  description = "Primary Azure region (EU/GDPR compliant by default)."
  type        = string
  default     = "westeurope"
}

variable "allowed_locations" {
  description = "List of Azure regions permitted by Federated Governance policy."
  type        = list(string)
  default     = ["westeurope", "northeurope"]
}

variable "hub_address_space" {
  description = "CIDR block for the central Data Management Hub VNet."
  type        = string
  default     = "10.0.0.0/22"
}

variable "data_domains" {
  description = "Map of Data Mesh domains to provision via the self-serve data-domain module."
  type = map(object({
    address_space     = string
    pe_subnet_prefix  = string
    app_subnet_prefix = string
    owner_email       = string
  }))
  default = {
    sales = {
      address_space     = "10.1.0.0/22"
      pe_subnet_prefix  = "10.1.0.0/24"
      app_subnet_prefix = "10.1.1.0/24"
      owner_email       = "sales-data-team@example.com"
    }
    finance = {
      address_space     = "10.2.0.0/22"
      pe_subnet_prefix  = "10.2.0.0/24"
      app_subnet_prefix = "10.2.1.0/24"
      owner_email       = "finance-data-team@example.com"
    }
  }
}
