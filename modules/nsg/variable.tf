variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "rules" {
  type = list(object({
    name                       = string
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = optional(string, "*")
    destination_port_ranges    = list(string)
    source_address_prefix      = string
    destination_address_prefix = optional(string, "*")
  }))
  default = []
}
variable "subnet_ids" {
  type        = map(string)
  description = "Map of static key => subnet id to associate the NSG with"
}
variable "tags" {
  type    = map(string)
  default = {}
}
