data "azurerm_subscription" "current" {}

# -----------------------------------------------------------------------------
# Resource Group
# -----------------------------------------------------------------------------
resource "azurerm_resource_group" "dmlz" {
  name     = "rg-${var.project_prefix}-dmlz"
  location = var.location
  tags     = var.tags
}

# -----------------------------------------------------------------------------
# Central Hub VNet (Connectivity Backbone)
# -----------------------------------------------------------------------------
resource "azurerm_virtual_network" "hub" {
  name                = "vnet-${var.project_prefix}-hub"
  location            = azurerm_resource_group.dmlz.location
  resource_group_name = azurerm_resource_group.dmlz.name
  address_space       = [var.hub_address_space]
  tags                = var.tags
}

# -----------------------------------------------------------------------------
# Central Private DNS Zones (Shared across all Data Domains)
# -----------------------------------------------------------------------------
resource "azurerm_private_dns_zone" "dfs" {
  name                = "privatelink.dfs.core.windows.net"
  resource_group_name = azurerm_resource_group.dmlz.name
  tags                = var.tags
}

resource "azurerm_private_dns_zone" "blob" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.dmlz.name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "hub_dfs" {
  name                  = "link-hub-dfs"
  resource_group_name   = azurerm_resource_group.dmlz.name
  private_dns_zone_name = azurerm_private_dns_zone.dfs.name
  virtual_network_id    = azurerm_virtual_network.hub.id
  tags                  = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "hub_blob" {
  name                  = "link-hub-blob"
  resource_group_name   = azurerm_resource_group.dmlz.name
  private_dns_zone_name = azurerm_private_dns_zone.blob.name
  virtual_network_id    = azurerm_virtual_network.hub.id
  tags                  = var.tags
}

# -----------------------------------------------------------------------------
# Central Observability (Log Analytics Workspace)
# -----------------------------------------------------------------------------
resource "azurerm_log_analytics_workspace" "platform" {
  name                = "law-${var.project_prefix}-platform"
  location            = azurerm_resource_group.dmlz.location
  resource_group_name = azurerm_resource_group.dmlz.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

# -----------------------------------------------------------------------------
# Federated Computational Governance (Azure Policy Guardrails)
# -----------------------------------------------------------------------------
data "azurerm_policy_definition" "allowed_locations" {
  display_name = "Allowed locations"
}

data "azurerm_policy_definition" "disable_storage_public_access" {
  display_name = "Storage accounts should disable public network access"
}

resource "azurerm_subscription_policy_assignment" "allowed_locations" {
  name                 = "${var.project_prefix}-allowed-loc"
  display_name         = "Data Mesh: Enforce EU Regions Only"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = data.azurerm_policy_definition.allowed_locations.id

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = var.allowed_locations
    }
  })
}

resource "azurerm_subscription_policy_assignment" "storage_no_public_access" {
  name                 = "${var.project_prefix}-no-pub-stg"
  display_name         = "Data Mesh: Audit/Enforce Private Storage Accounts"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = data.azurerm_policy_definition.disable_storage_public_access.id
  enforce              = false # Audit-first rollout (see ADR-003)
}
