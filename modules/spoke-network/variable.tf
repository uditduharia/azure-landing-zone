variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "address_space" {
  type        = list(string)
  description = "Spoke address space, /22 or larger"
}
variable "hub_vnet_id" { type = string }
variable "hub_vnet_name" { type = string }
variable "hub_resource_group_name" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}
