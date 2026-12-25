locals {
  links = {
    for p in setproduct(var.zones, keys(var.vnet_links)) :
    "${p[0]}|${p[1]}" => { zone = p[0], vnet = p[1] }
  }
}

resource "azurerm_private_dns_zone" "this" {
  for_each            = toset(var.zones)
  name                = each.value
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  for_each              = local.links
  name                  = "link-${each.value.vnet}"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.this[each.value.zone].name
  virtual_network_id    = var.vnet_links[each.value.vnet]
  registration_enabled  = false
  tags                  = var.tags
}
