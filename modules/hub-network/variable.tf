variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "address_space" {
  type        = list(string)
  description = "Hub address space, /22 or larger (first CIDR is used to carve subnets)"
}
variable "tags" {
  type    = map(string)
  default = {}
}
