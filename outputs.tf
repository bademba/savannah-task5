output "edge_public_ip" {
  description = "Public IP address of the Nginx reverse proxy."
  value       = azurerm_public_ip.edge.ip_address
}

output "app_private_ip" {
  description = "Private IP address of the Docker application VM."
  value       = azurerm_network_interface.app.private_ip_address
}

output "mysql_fqdn" {
  description = "Private MySQL Flexible Server hostname."
  value       = azurerm_mysql_flexible_server.app.fqdn
}

output "mysql_database_name" {
  description = "Application database created on the server."
  value       = azurerm_mysql_flexible_database.app.name
}

output "storage_account_name" {
  description = "Storage account name; its public endpoint is disabled."
  value       = azurerm_storage_account.app.name
}

output "ssh_app_command" {
  description = "SSH to the private VM through the public edge VM."
  value       = "ssh -J ${var.admin_username}@${azurerm_public_ip.edge.ip_address} ${var.admin_username}@${azurerm_network_interface.app.private_ip_address}"
}
