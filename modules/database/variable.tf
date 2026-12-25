variable "server_name" { type = string }
variable "database_name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "sku_name" {
  type    = string
  default = "Basic"
}
variable "max_size_gb" {
  type    = number
  default = 2
}
variable "aad_admin_login" {
  type        = string
  description = "UPN or display name of the Entra ID user/group that will be SQL admin"
}
variable "aad_admin_object_id" { type = string }
variable "public_network_access_enabled" {
  type    = bool
  default = false
}
variable "tags" {
  type    = map(string)
  default = {}
}
