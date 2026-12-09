resource "azurerm_public_ip" "edge" {
  name                = "${var.name_prefix}-edge-pip"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.existing.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

resource "azurerm_network_interface" "edge" {
  name                = "${var.name_prefix}-edge-nic"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.existing.name
  tags                = local.common_tags
  ip_configuration {
    name                          = "primary"
    subnet_id                     = azurerm_subnet.edge.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.0.1.4"
    public_ip_address_id          = azurerm_public_ip.edge.id
  }
}

resource "azurerm_network_interface" "app" {
  name                = "${var.name_prefix}-app-nic"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.existing.name
  tags                = local.common_tags
  ip_configuration {
    name                          = "primary"
    subnet_id                     = azurerm_subnet.app.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.0.2.4"
  }
}

resource "azurerm_linux_virtual_machine" "edge" {
  name                            = "${var.name_prefix}-edge-vm"
  computer_name                   = "sav-edge"
  location                        = var.location
  resource_group_name             = data.azurerm_resource_group.existing.name
  size                            = var.edge_vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.edge.id]
  custom_data                     = base64encode(templatefile("${path.module}/cloud-init/edge.yaml.tftpl", { app_ip = "10.0.2.4" }))
  tags                            = local.common_tags
  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
  boot_diagnostics {}
  depends_on = [azurerm_subnet_network_security_group_association.edge]
}

resource "azurerm_linux_virtual_machine" "app" {
  name                            = "${var.name_prefix}-app-vm"
  computer_name                   = "sav-app"
  location                        = var.location
  resource_group_name             = data.azurerm_resource_group.existing.name
  size                            = var.app_vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.app.id]
  custom_data                     = filebase64("${path.module}/cloud-init/app.yaml")
  tags                            = local.common_tags
  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
  boot_diagnostics {}
  depends_on = [
    azurerm_subnet_network_security_group_association.app,
    azurerm_subnet_nat_gateway_association.app,
  ]
}
