locals {
  # Fixed subnet names are required by Azure for Firewall and Bastion
  subnets = {
    AzureFirewallSubnet           = cidrsubnet(var.address_space[0], 4, 0) # /26
    AzureBastionSubnet            = cidrsubnet(var.address_space[0], 4, 1) # /26
    AzureFirewallManagementSubnet = cidrsubnet(var.address_space[0], 4, 2) # /26 (needed for Firewall Basic)
    snet-appgw                    = cidrsubnet(var.address_space[0], 5, 6) # /27
  }
}

resource "azurerm_virtual_network" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = var.address_space
  tags                = var.tags
}

resource "azurerm_subnet" "this" {
  for_each             = local.subnets
  name                 = each.key
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [each.value]
}
