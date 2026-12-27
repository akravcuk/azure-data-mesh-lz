locals {
  common_tags = {
    architecture = "data-mesh-landing-zone"
    managed_by   = "terraform"
  }
}

# -----------------------------------------------------------------------------
# 1. Data Management Landing Zone (Platform / Hub / Federated Governance)
# -----------------------------------------------------------------------------
module "data_management_zone" {
  source = "./modules/data-management-zone"

  project_prefix    = var.project_prefix
  location          = var.location
  allowed_locations = var.allowed_locations
  hub_address_space = var.hub_address_space
  tags              = merge(local.common_tags, { zone = "data-management" })
}

# -----------------------------------------------------------------------------
# 2. Data Landing Zones (Self-Serve Domain Spokes)
# Adding a new domain to var.data_domains automatically provisions an isolated
# VNet, peering to Hub, ADLS Gen2 with Private Endpoint, and centralized logs.
# -----------------------------------------------------------------------------
module "data_domains" {
  source   = "./modules/data-domain"
  for_each = var.data_domains

  project_prefix             = var.project_prefix
  domain_name                = each.key
  location                   = var.location
  address_space              = each.value.address_space
  pe_subnet_prefix           = each.value.pe_subnet_prefix
  app_subnet_prefix          = each.value.app_subnet_prefix
  hub_vnet_id                = module.data_management_zone.hub_vnet_id
  hub_vnet_name              = module.data_management_zone.hub_vnet_name
  hub_resource_group_name    = module.data_management_zone.resource_group_name
  private_dns_zone_dfs_id    = module.data_management_zone.private_dns_zone_dfs_id
  private_dns_zone_blob_id   = module.data_management_zone.private_dns_zone_blob_id
  log_analytics_workspace_id = module.data_management_zone.log_analytics_workspace_id

  tags = merge(local.common_tags, {
    zone   = "data-domain"
    domain = each.key
    owner  = each.value.owner_email
  })
}
