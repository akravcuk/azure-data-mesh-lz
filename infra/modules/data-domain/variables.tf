variable "project_prefix" {
  description = "Short unique prefix for global resource names."
  type        = string
}

variable "domain_name" {
  description = "Business domain name (e.g., sales, finance)."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "address_space" {
  description = "CIDR block for the domain Spoke VNet."
  type        = string
}

variable "pe_subnet_prefix" {
  description = "Subnet CIDR for Private Endpoints."
  type        = string
}

variable "app_subnet_prefix" {
  description = "Subnet CIDR for domain data workloads (compute/ingestion)."
  type        = string
}

variable "hub_vnet_id" {
  description = "Hub VNet resource ID."
  type        = string
}

variable "hub_vnet_name" {
  description = "Hub VNet name."
  type        = string
}

variable "hub_resource_group_name" {
  description = "Resource group name of the Data Management Landing Zone."
  type        = string
}

variable "private_dns_zone_dfs_id" {
  description = "Private DNS Zone ID for ADLS Gen2 (dfs)."
  type        = string
}

variable "private_dns_zone_blob_id" {
  description = "Private DNS Zone ID for Blob storage."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Central Log Analytics Workspace ID."
  type        = string
}

variable "tags" {
  description = "Domain resource tags (must include domain and owner)."
  type        = map(string)
  default     = {}
}
