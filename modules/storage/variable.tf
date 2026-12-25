variable "name" {
  type        = string
  description = "3-24 chars, lowercase letters and numbers only"
}
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "replication_type" {
  type    = string
  default = "LRS"
}
variable "public_network_access_enabled" {
  type    = bool
  default = false
}
variable "tags" {
  type    = map(string)
  default = {}
}
