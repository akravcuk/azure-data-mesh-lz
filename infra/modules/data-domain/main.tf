locals {
  # Standard Medallion / Data Product zones inside every domain lake
  data_containers = ["raw", "curated", "data-product"]
}

# -----------------------------------------------------------------------------
# Domain Resource Group (Isolated Boundary per Business Domain)
# -----------------------------------------------------------------------------
resource "azurerm_resource_group" "domain" {
  name     = "rg-${var.project_prefix}-domain-${var.domain_name}"
  location = var.location
  tags     = var.tags
}

# -----------------------------------------------------------------------------
# Domain Spoke VNet + Subnets
# -----------------------------------------------------------------------------
resource "azurerm_virtual_network" "spoke" {
  name                = "vnet-${var.project_prefix}-${var.domain_name}"
  location            = azurerm_resource_group.domain.location
  resource_group_name = azurerm_resource_group.domain.name
  address_space       = [var.address_space]
  tags                = var.tags
}

resource "azurerm_subnet" "private_endpoints" {
  name                 = "snet-private-endpoints"
  resource_group_name  = azurerm_resource_group.domain.name
  virtual_network_name = azurerm_virtual_network.spoke.name
  address_prefixes     = [var.pe_subnet_prefix]
}

resource "azurerm_subnet" "workloads" {
  name                 = "snet-workloads"
  resource_group_name  = azurerm_resource_group.domain.name
  virtual_network_name = azurerm_virtual_network.spoke.name
  address_prefixes     = [var.app_subnet_prefix]
}

# -----------------------------------------------------------------------------
# Bidirectional VNet Peering (Spoke <-> Hub)
# -----------------------------------------------------------------------------
resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  name                      = "peer-${var.domain_name}-to-hub"
  resource_group_name       = azurerm_resource_group.domain.name
  virtual_network_name      = azurerm_virtual_network.spoke.name
  remote_virtual_network_id = var.hub_vnet_id
  allow_forwarded_traffic   = true
}

resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  name                      = "peer-hub-to-${var.domain_name}"
  resource_group_name       = var.hub_resource_group_name
  virtual_network_name      = var.hub_vnet_name
  remote_virtual_network_id = azurerm_virtual_network.spoke.id
  allow_forwarded_traffic   = true
}

# Link Spoke VNet to Central Private DNS Zones for Private Endpoint resolution
resource "azurerm_private_dns_zone_virtual_network_link" "spoke_dfs" {
  name                  = "link-${var.domain_name}-dfs"
  resource_group_name   = var.hub_resource_group_name
  private_dns_zone_name = basename(var.private_dns_zone_dfs_id)
  virtual_network_id    = azurerm_virtual_network.spoke.id
  tags                  = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "spoke_blob" {
  name                  = "link-${var.domain_name}-blob"
  resource_group_name   = var.hub_resource_group_name
  private_dns_zone_name = basename(var.private_dns_zone_blob_id)
  virtual_network_id    = azurerm_virtual_network.spoke.id
  tags                  = var.tags
}

# -----------------------------------------------------------------------------
# Domain Data Lake (ADLS Gen2) - Zero Public Access
# -----------------------------------------------------------------------------
resource "azurerm_storage_account" "adls" {
  name                          = "st${var.project_prefix}${var.domain_name}"
  resource_group_name           = azurerm_resource_group.domain.name
  location                      = azurerm_resource_group.domain.location
  account_tier                  = "Standard"
  account_replication_type      = "LRS"
  account_kind                  = "StorageV2"
  is_hns_enabled                = true # Enables ADLS Gen2 Hierarchical Namespace
  min_tls_version               = "TLS1_2"
  public_network_access_enabled = false
  shared_access_key_enabled     = false # Enforces Microsoft Entra ID RBAC only
  tags                          = var.tags

  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }
}

resource "azurerm_private_endpoint" "adls_dfs" {
  name                = "pe-${var.project_prefix}-${var.domain_name}-dfs"
  location            = azurerm_resource_group.domain.location
  resource_group_name = azurerm_resource_group.domain.name
  subnet_id           = azurerm_subnet.private_endpoints.id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-${var.domain_name}-dfs"
    private_connection_resource_id = azurerm_storage_account.adls.id
    is_manual_connection           = false
    subresource_names              = ["dfs"]
  }

  private_dns_zone_group {
    name                 = "dns-group-dfs"
    private_dns_zone_ids = [var.private_dns_zone_dfs_id]
  }
}

# -----------------------------------------------------------------------------
# Centralized Telemetry -> Platform Log Analytics Workspace
# -----------------------------------------------------------------------------
resource "azurerm_monitor_diagnostic_setting" "adls" {
  name                       = "diag-${var.domain_name}-adls"
  target_resource_id         = azurerm_storage_account.adls.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_metric {
    category = "Transaction"
  }
}
