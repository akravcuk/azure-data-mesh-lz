output "hub_vnet_id" {
  description = "Resource ID of the central Data Management Hub VNet."
  value       = module.data_management_zone.hub_vnet_id
}

output "log_analytics_workspace_id" {
  description = "Central Log Analytics Workspace ID for all domains."
  value       = module.data_management_zone.log_analytics_workspace_id
}

output "domains" {
  description = "Provisioned Data Mesh domains and their ADLS Gen2 Data Product endpoints."
  value = {
    for name, mod in module.data_domains : name => {
      resource_group  = mod.resource_group_name
      vnet_id         = mod.vnet_id
      adls_account    = mod.adls_account_name
      adls_dfs_fqdn   = mod.adls_dfs_fqdn
      data_containers = mod.data_containers
    }
  }
}
