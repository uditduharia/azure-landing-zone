resource "random_string" "suffix" {
  length  = 5
  special = false
  upper   = false
}

locals {
  prefix = "${var.project}-${var.env}"
  suffix = random_string.suffix.result

  dns_zones = {
    kv   = "privatelink.vaultcore.azure.net"
    blob = "privatelink.blob.core.windows.net"
    sql  = "privatelink.database.windows.net"
    web  = "privatelink.azurewebsites.net"
  }
}

# ---------------- Resource groups ----------------
resource "azurerm_resource_group" "hub" {
  name     = "rg-${local.prefix}-hub"
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "spoke" {
  name     = "rg-${local.prefix}-spoke"
  location = var.location
  tags     = var.tags
}

# ---------------- HUB ----------------
module "hub" {
  source              = "../modules/hub-network"
  name                = "vnet-${local.prefix}-hub"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  address_space       = var.hub_address_space
  tags                = var.tags
}

module "firewall" {
  source               = "../modules/firewall"
  name                 = "afw-${local.prefix}"
  resource_group_name  = azurerm_resource_group.hub.name
  location             = var.location
  sku_tier             = var.firewall_sku_tier
  firewall_subnet_id   = module.hub.subnet_ids["AzureFirewallSubnet"]
  management_subnet_id = module.hub.subnet_ids["AzureFirewallManagementSubnet"]
  source_addresses     = var.spoke_address_space
  tags                 = var.tags
}

module "bastion" {
  source              = "../modules/bastion"
  name                = "bas-${local.prefix}"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  subnet_id           = module.hub.subnet_ids["AzureBastionSubnet"]
  sku                 = var.bastion_sku
  tags                = var.tags
}

# ---------------- SPOKE network ----------------
module "spoke" {
  source                  = "../modules/spoke-network"
  name                    = "vnet-${local.prefix}-spoke"
  resource_group_name     = azurerm_resource_group.spoke.name
  location                = var.location
  address_space           = var.spoke_address_space
  hub_vnet_id             = module.hub.vnet_id
  hub_vnet_name           = module.hub.vnet_name
  hub_resource_group_name = azurerm_resource_group.hub.name
  tags                    = var.tags
}

module "udr" {
  source              = "../modules/udr"
  name                = "rt-${local.prefix}-spoke"
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  firewall_private_ip = module.firewall.private_ip
  subnet_ids = {
    app  = module.spoke.subnet_ids["app"]
    data = module.spoke.subnet_ids["data"]
  }
  tags = var.tags
}

module "nsg_app" {
  source              = "../modules/nsg"
  name                = "nsg-${local.prefix}-app"
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  subnet_ids          = { app = module.spoke.subnet_ids["app"] }
  tags                = var.tags

  rules = [
    {
      name                    = "allow-appgw-web"
      priority                = 100
      direction               = "Inbound"
      access                  = "Allow"
      protocol                = "Tcp"
      destination_port_ranges = ["80", "443"]
      source_address_prefix   = module.hub.subnet_prefixes["snet-appgw"]
    },
    {
      name                    = "allow-bastion-ssh"
      priority                = 110
      direction               = "Inbound"
      access                  = "Allow"
      protocol                = "Tcp"
      destination_port_ranges = ["22"]
      source_address_prefix   = module.hub.subnet_prefixes["AzureBastionSubnet"]
    },
  ]
}

module "nsg_data" {
  source              = "../modules/nsg"
  name                = "nsg-${local.prefix}-data"
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  subnet_ids          = { data = module.spoke.subnet_ids["data"] }
  tags                = var.tags

  rules = [
    {
      name                    = "allow-app-to-sql"
      priority                = 100
      direction               = "Inbound"
      access                  = "Allow"
      protocol                = "Tcp"
      destination_port_ranges = ["1433"]
      source_address_prefix   = module.spoke.subnet_prefixes["app"]
    },
    {
      name                    = "deny-all-inbound"
      priority                = 4096
      direction               = "Inbound"
      access                  = "Deny"
      protocol                = "*"
      destination_port_ranges = ["*"]
      source_address_prefix   = "*"
    },
  ]
}

# ---------------- SPOKE workloads ----------------
module "lb" {
  source              = "../modules/load-balancer"
  name                = "lbi-${local.prefix}"
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  subnet_id           = module.spoke.subnet_ids["lb"]
  tags                = var.tags
}

module "vm" {
  source               = "../modules/vm"
  name                 = "vm-${local.prefix}-01"
  resource_group_name  = azurerm_resource_group.spoke.name
  location             = var.location
  subnet_id            = module.spoke.subnet_ids["app"]
  size                 = var.vm_size
  admin_ssh_public_key = var.admin_ssh_public_key
  attach_to_lb         = true
  lb_backend_pool_id   = module.lb.backend_pool_id
  tags                 = var.tags
}

module "key_vault" {
  source                        = "../modules/key-vault"
  name                          = "kv-${local.prefix}-${local.suffix}"
  resource_group_name           = azurerm_resource_group.spoke.name
  location                      = var.location
  public_network_access_enabled = var.paas_public_network_access_enabled
  tags                          = var.tags
}

module "storage" {
  source                        = "../modules/storage"
  name                          = "st${var.project}${var.env}${local.suffix}"
  resource_group_name           = azurerm_resource_group.spoke.name
  location                      = var.location
  public_network_access_enabled = var.paas_public_network_access_enabled
  tags                          = var.tags
}

module "database" {
  source                        = "../modules/database"
  server_name                   = "sql-${local.prefix}-${local.suffix}"
  database_name                 = "sqldb-${local.prefix}"
  resource_group_name           = azurerm_resource_group.spoke.name
  location                      = var.location
  sku_name                      = var.sql_sku
  aad_admin_login               = var.sql_aad_admin_login
  aad_admin_object_id           = var.sql_aad_admin_object_id
  public_network_access_enabled = var.paas_public_network_access_enabled
  tags                          = var.tags
}

module "app_service" {
  source                        = "../modules/app-service"
  name                          = "app-${local.prefix}-${local.suffix}"
  resource_group_name           = azurerm_resource_group.spoke.name
  location                      = var.location
  sku_name                      = var.app_service_sku
  vnet_integration_subnet_id    = module.spoke.subnet_ids["appsvc"]
  public_network_access_enabled = var.paas_public_network_access_enabled
  tags                          = var.tags
}

# ---------------- Private DNS (in hub, linked to hub and spoke) ----------------
module "private_dns" {
  source              = "../modules/private-dns"
  resource_group_name = azurerm_resource_group.hub.name
  zones               = values(local.dns_zones)
  vnet_links = {
    hub   = module.hub.vnet_id
    spoke = module.spoke.vnet_id
  }
  tags = var.tags
}

# ---------------- Private endpoints (spoke pe subnet) ----------------
module "pe_key_vault" {
  source              = "../modules/private-endpoint"
  name                = "kv-${local.prefix}"
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  subnet_id           = module.spoke.subnet_ids["pe"]
  target_resource_id  = module.key_vault.id
  subresource_names   = ["vault"]
  private_dns_zone_id = module.private_dns.zone_ids[local.dns_zones.kv]
  tags                = var.tags
}

module "pe_storage" {
  source              = "../modules/private-endpoint"
  name                = "st-blob-${local.prefix}"
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  subnet_id           = module.spoke.subnet_ids["pe"]
  target_resource_id  = module.storage.id
  subresource_names   = ["blob"]
  private_dns_zone_id = module.private_dns.zone_ids[local.dns_zones.blob]
  tags                = var.tags
}

module "pe_sql" {
  source              = "../modules/private-endpoint"
  name                = "sql-${local.prefix}"
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  subnet_id           = module.spoke.subnet_ids["pe"]
  target_resource_id  = module.database.server_id
  subresource_names   = ["sqlServer"]
  private_dns_zone_id = module.private_dns.zone_ids[local.dns_zones.sql]
  tags                = var.tags
}

module "pe_app_service" {
  source              = "../modules/private-endpoint"
  name                = "app-${local.prefix}"
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  subnet_id           = module.spoke.subnet_ids["pe"]
  target_resource_id  = module.app_service.id
  subresource_names   = ["sites"]
  private_dns_zone_id = module.private_dns.zone_ids[local.dns_zones.web]
  tags                = var.tags
}

# ---------------- Edge: App Gateway + WAF (hub) ----------------
module "appgw" {
  source              = "../modules/app-gateway-waf"
  name                = "agw-${local.prefix}"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  subnet_id           = module.hub.subnet_ids["snet-appgw"]
  backend_fqdns       = [module.app_service.default_hostname]
  tags                = var.tags

  depends_on = [module.pe_app_service, module.private_dns]
}
