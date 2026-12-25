variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "subnet_id" { type = string }
variable "size" {
  type    = string
  default = "Standard_B2s"
}
variable "admin_username" {
  type    = string
  default = "azureuser"
}
variable "admin_ssh_public_key" { type = string }
variable "attach_to_lb" {
  type    = bool
  default = false
}
variable "lb_backend_pool_id" {
  type    = string
  default = null
}
variable "tags" {
  type    = map(string)
  default = {}
}
