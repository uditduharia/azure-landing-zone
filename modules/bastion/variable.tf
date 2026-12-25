variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "subnet_id" {
  type        = string
  description = "AzureBastionSubnet id"
}
variable "sku" {
  type    = string
  default = "Basic"
}
variable "tags" {
  type    = map(string)
  default = {}
}
