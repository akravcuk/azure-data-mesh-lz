output "resource_group_name" {
  value = azurerm_resource_group.domain.name
}

output "vnet_id" {
  value = azurerm_virtual_network.spoke.id
}

output "adls_account_name" {
  value = azurerm_storage_account.adls.name
}

output "adls_dfs_fqdn" {
  value = azurerm_storage_account.adls.primary_dfs_host
}

output "data_containers" {
  value = local.data_containers
}
