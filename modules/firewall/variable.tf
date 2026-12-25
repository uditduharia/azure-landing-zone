variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "sku_tier" {
  type    = string
  default = "Standard"
  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku_tier)
    error_message = "sku_tier must be Basic, Standard or Premium."
  }
}
variable "firewall_subnet_id" { type = string }
variable "management_subnet_id" {
  type        = string
  default     = null
  description = "AzureFirewallManagementSubnet id, required only for Basic tier"
}
variable "source_addresses" {
  type        = list(string)
  description = "Spoke CIDRs allowed to go out through the firewall"
}
variable "tags" {
  type    = map(string)
  default = {}
}
