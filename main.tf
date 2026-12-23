locals {
  name_prefix = "${var.project}-${var.environment}"

  tags = merge({
    project     = var.project
    environment = var.environment
    managed_by  = "terraform"
  }, var.tags)
}

data "azurerm_client_config" "current" {}

# Resource groups split by responsibility, so RBAC and lifecycle can differ per area.
resource "azurerm_resource_group" "this" {
  for_each = toset(["network", "security", "monitoring", "app"])

  name     = "rg-${local.name_prefix}-${each.key}"
  location = var.location
  tags     = local.tags
}

module "monitoring" {
  source = "./modules/monitoring"

  name                = "log-${local.name_prefix}"
  resource_group_name = azurerm_resource_group.this["monitoring"].name
  location            = var.location
  retention_days      = var.log_retention_days
  tags                = local.tags
}

module "network" {
  source = "./modules/network"

  name_prefix                = local.name_prefix
  resource_group_name        = azurerm_resource_group.this["network"].name
  location                   = var.location
  address_space              = var.address_space
  subnets                    = var.subnets
  management_source_cidrs    = var.management_source_cidrs
  log_analytics_workspace_id = module.monitoring.workspace_id
  tags                       = local.tags
}

module "keyvault" {
  source = "./modules/keyvault"

  name_prefix                = local.name_prefix
  resource_group_name        = azurerm_resource_group.this["security"].name
  location                   = var.location
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  admin_object_id            = data.azurerm_client_config.current.object_id
  private_endpoint_subnet_id = module.network.subnet_ids["private_endpoints"]
  vnet_id                    = module.network.vnet_id
  dns_resource_group_name    = azurerm_resource_group.this["network"].name
  log_analytics_workspace_id = module.monitoring.workspace_id
  purge_protection_enabled   = var.environment == "prod"
  tags                       = local.tags
}

module "app" {
  source = "./modules/app"

  name_prefix                = local.name_prefix
  resource_group_name        = azurerm_resource_group.this["app"].name
  location                   = var.location
  sku_name                   = var.app_service_sku
  integration_subnet_id      = module.network.subnet_ids["app_integration"]
  key_vault_id               = module.keyvault.id
  key_vault_uri              = module.keyvault.uri
  log_analytics_workspace_id = module.monitoring.workspace_id
  tags                       = local.tags
}
