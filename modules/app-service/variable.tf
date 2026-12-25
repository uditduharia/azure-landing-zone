variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "sku_name" {
  type    = string
  default = "B1"
}
variable "vnet_integration_subnet_id" { type = string }
variable "node_version" {
  type    = string
  default = "20-lts"
}
variable "public_network_access_enabled" {
  type    = bool
  default = false
}
variable "tags" {
  type    = map(string)
  default = {}
}
