variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "firewall_private_ip" { type = string }
variable "subnet_ids" {
  type        = map(string)
  description = "Map of static key => subnet id to attach the route table to"
}
variable "tags" {
  type    = map(string)
  default = {}
}
