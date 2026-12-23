output "resource_groups" {
  description = "Resource group names by area."
  value       = { for k, rg in azurerm_resource_group.this : k => rg.name }
}

output "vnet_id" {
  description = "ID of the landing zone VNet."
  value       = module.network.vnet_id
}

output "key_vault_uri" {
  description = "Key Vault URI (private endpoint only)."
  value       = module.keyvault.uri
}

output "web_app_url" {
  description = "Default HTTPS URL of the sample web app."
  value       = "https://${module.app.default_hostname}"
}

output "log_analytics_workspace_id" {
  description = "Log Analytics workspace resource ID."
  value       = module.monitoring.workspace_id
}
