output "hub_vnet_id" { value = module.hub.vnet_id }
output "spoke_vnet_id" { value = module.spoke.vnet_id }
output "firewall_private_ip" { value = module.firewall.private_ip }
output "bastion_name" { value = module.bastion.name }
output "app_gateway_public_ip" { value = module.appgw.public_ip_address }
output "app_service_hostname" { value = module.app_service.default_hostname }
output "key_vault_uri" { value = module.key_vault.vault_uri }
output "lb_frontend_private_ip" { value = module.lb.frontend_private_ip }
