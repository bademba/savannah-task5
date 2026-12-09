variable "resource_group_name" {
  description = "Existing resource group where the service principal has Contributor access."
  type        = string
}

variable "location" {
  description = "Azure region for resources."
  type        = string
  default     = "South Africa North"
}

variable "name_prefix" {
  description = "Short lowercase prefix for resource names."
  type        = string
  default     = "savinfra01"
  validation {
    condition     = can(regex("^[a-z][a-z0-9]{2,9}$", var.name_prefix))
    error_message = "name_prefix must be 3-10 lowercase letters or digits and start with a letter."
  }
}

variable "admin_username" {
  description = "Linux administrator account for both VMs."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "OpenSSH public key installed on the VMs. Never provide a private key."
  type        = string
  validation {
    condition     = can(regex("^(ssh-ed25519|ssh-rsa) ", var.admin_ssh_public_key))
    error_message = "Provide an OpenSSH ssh-ed25519 or ssh-rsa public key."
  }
}

variable "admin_source_cidr" {
  description = "Public IPv4 CIDR allowed to SSH to the edge VM, ideally your public IP with /32."
  type        = string
  validation {
    condition     = can(cidrhost(var.admin_source_cidr, 0)) && var.admin_source_cidr != "0.0.0.0/0"
    error_message = "Provide a valid restricted IPv4 CIDR. SSH must not be open to the Internet."
  }
}

variable "edge_vm_size" {
  description = "VM size for the public Nginx reverse proxy."
  type        = string
  default     = "Standard_B1s"
}

variable "app_vm_size" {
  description = "VM size for the private Docker host."
  type        = string
  default     = "Standard_B1ms"
}

variable "mysql_server_name" {
  description = "Globally unique lowercase Azure MySQL Flexible Server name."
  type        = string
  validation {
    condition     = length(var.mysql_server_name) >= 3 && length(var.mysql_server_name) <= 63 && can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])$", var.mysql_server_name))
    error_message = "mysql_server_name must be 3-63 lowercase letters, digits, or hyphens, and begin and end with a letter or digit."
  }
}

variable "mysql_admin_username" {
  description = "Administrator username for the learning MySQL server."
  type        = string
}

variable "mysql_admin_password" {
  description = "MySQL server administrator password. Terraform state will contain this value."
  type        = string
  sensitive   = true
  validation {
    condition     = length(var.mysql_admin_password) >= 12
    error_message = "mysql_admin_password must contain at least 12 characters."
  }
}

variable "database_name" {
  description = "Application database created on the MySQL server."
  type        = string
  default     = "helpdesk"
}

variable "mysql_sku_name" {
  description = "Azure Database for MySQL Flexible Server SKU."
  type        = string
  default     = "B_Standard_B1ms"
}

variable "storage_account_name" {
  description = "Globally unique 3-24 character lowercase alphanumeric storage account name."
  type        = string
  validation {
    condition     = length(var.storage_account_name) >= 3 && length(var.storage_account_name) <= 24 && can(regex("^[a-z0-9]+$", var.storage_account_name))
    error_message = "storage_account_name must be 3-24 lowercase letters or digits."
  }
}

variable "tags" {
  description = "Additional tags applied to Azure resources."
  type        = map(string)
  default     = {}
}
