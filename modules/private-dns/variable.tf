variable "resource_group_name" { type = string }
variable "zones" {
  type        = list(string)
  description = "Private DNS zone names, e.g. privatelink.vaultcore.azure.net"
}
variable "vnet_links" {
  type        = map(string)
  description = "Map of static key (hub, spoke) => VNet id to link every zone to"
}
variable "tags" {
  type    = map(string)
  default = {}
}
