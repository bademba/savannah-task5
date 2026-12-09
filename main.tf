terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}

data "azurerm_resource_group" "existing" {
  name = var.resource_group_name
}

locals {
  common_tags = merge(var.tags, {
    environment = "learning"
    managed_by  = "terraform"
    project     = var.name_prefix
  })
  mysql_private_dns_zone_name = "${var.name_prefix}.mysql.database.azure.com"
}
