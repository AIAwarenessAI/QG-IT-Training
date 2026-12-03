# Quellmoor Connect portal - database tier (fictional training configuration)
# Change in this branch: move the database to availability zone 2 and add cost-centre tags.

terraform {
  required_version = ">= 1.6"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.110"
    }
  }
}

provider "azurerm" {
  features {}
}

locals {
  tags = {
    service     = "quellmoor-connect"
    environment = "production"
    owner       = "data"
    cost_centre = "CC-4410" # was CC-4400 (finance re-coding, all portal resources)
  }
}

resource "azurerm_postgresql_flexible_server" "portal" {
  name                         = "pg-portal-prod-01"
  resource_group_name          = "rg-portal-prod"
  location                     = "westeurope"
  version                      = "15"
  sku_name                     = "GP_Standard_D4ds_v5"
  storage_mb                   = 524288
  backup_retention_days        = 35
  geo_redundant_backup_enabled = true
  zone                         = "2" # was "1": move closer to the AKS node pool
  delegated_subnet_id          = var.data_subnet_id
  private_dns_zone_id          = var.pg_private_dns_zone_id
  administrator_login          = "pgadmin_qg"
  administrator_password       = var.pg_admin_password
  tags                         = local.tags
}

resource "azurerm_postgresql_flexible_server_configuration" "max_connections" {
  name      = "max_connections"
  server_id = azurerm_postgresql_flexible_server.portal.id
  value     = "400"
}
