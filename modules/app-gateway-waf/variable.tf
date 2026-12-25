variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "subnet_id" {
  type        = string
  description = "Dedicated snet-appgw subnet id"
}
variable "backend_fqdns" {
  type        = list(string)
  description = "Backend FQDNs (for example the App Service default hostname)"
}
variable "backend_port" {
  type    = number
  default = 443
}
variable "backend_protocol" {
  type    = string
  default = "Https"
}
variable "min_capacity" {
  type    = number
  default = 1
}
variable "max_capacity" {
  type    = number
  default = 2
}
variable "tags" {
  type    = map(string)
  default = {}
}
