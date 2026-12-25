variable "location" { type = string }
variable "env" { type = string }
variable "project" {
  type    = string
  default = "lz"
}

variable "hub_address_space" { type = list(string) }
variable "spoke_address_space" { type = list(string) }

variable "firewall_sku_tier" {
  type    = string
  default = "Standard"
}
variable "bastion_sku" {
  type    = string
  default = "Basic"
}
variable "vm_size" {
  type    = string
  default = "Standard_B2s"
}
variable "app_service_sku" {
  type    = string
  default = "B1"
}
variable "sql_sku" {
  type    = string
  default = "Basic"
}

variable "sql_aad_admin_login" { type = string }
variable "sql_aad_admin_object_id" { type = string }

variable "admin_ssh_public_key" {
  type        = string
  description = "SSH public key for the VM. Pass via TF_VAR_admin_ssh_public_key"
}

variable "paas_public_network_access_enabled" {
  type        = bool
  default     = false
  description = "Keep false for private-only. Set true temporarily if the build agent cannot reach PaaS data planes."
}

variable "tags" {
  type    = map(string)
  default = {}
}
