resource "azurerm_private_dns_zone" "mysql" {
  name                = local.mysql_private_dns_zone_name
  resource_group_name = data.azurerm_resource_group.existing.name
  tags                = local.common_tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "mysql" {
  name                  = "${var.name_prefix}-mysql-vnet-link"
  resource_group_name   = data.azurerm_resource_group.existing.name
  private_dns_zone_name = azurerm_private_dns_zone.mysql.name
  virtual_network_id    = azurerm_virtual_network.main.id
  registration_enabled  = false
  tags                  = local.common_tags
}

resource "azurerm_mysql_flexible_server" "app" {
  name                   = var.mysql_server_name
  resource_group_name    = data.azurerm_resource_group.existing.name
  location               = var.location
  administrator_login    = var.mysql_admin_username
  administrator_password = var.mysql_admin_password
  backup_retention_days  = 7
  delegated_subnet_id    = azurerm_subnet.database.id
  private_dns_zone_id    = azurerm_private_dns_zone.mysql.id
  public_network_access  = "Disabled"
  sku_name               = var.mysql_sku_name
  version                = "8.0.21"
  tags                   = local.common_tags
  storage {
    size_gb           = 20
    auto_grow_enabled = true
  }
  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.mysql,
    azurerm_subnet_network_security_group_association.database,
  ]
}

resource "azurerm_mysql_flexible_database" "app" {
  name                = var.database_name
  resource_group_name = data.azurerm_resource_group.existing.name
  server_name         = azurerm_mysql_flexible_server.app.name
  charset             = "utf8mb4"
  collation           = "utf8mb4_0900_ai_ci"
}

resource "azurerm_mysql_flexible_server_configuration" "secure_transport" {
  name                = "require_secure_transport"
  resource_group_name = data.azurerm_resource_group.existing.name
  server_name         = azurerm_mysql_flexible_server.app.name
  value               = "ON"
}
