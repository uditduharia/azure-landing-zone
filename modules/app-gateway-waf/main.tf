locals {
  be_pool_name     = "bepool-default"
  be_settings_name = "behttp-default"
  fe_port_name     = "feport-80"
  fe_ip_name       = "feip-public"
  listener_name    = "listener-http"
  probe_name       = "probe-default"
  rule_name        = "rule-default"
}

resource "azurerm_public_ip" "this" {
  name                = "${var.name}-pip"
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_web_application_firewall_policy" "this" {
  name                = "${var.name}-waf-policy"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags

  policy_settings {
    enabled                     = true
    mode                        = "Prevention"
    request_body_check          = true
    file_upload_limit_in_mb     = 100
    max_request_body_size_in_kb = 128
  }

  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = "3.2"
    }
  }
}

resource "azurerm_application_gateway" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  firewall_policy_id  = azurerm_web_application_firewall_policy.this.id
  tags                = var.tags

  sku {
    name = "WAF_v2"
    tier = "WAF_v2"
  }

  autoscale_configuration {
    min_capacity = var.min_capacity
    max_capacity = var.max_capacity
  }

  gateway_ip_configuration {
    name      = "gateway-ip"
    subnet_id = var.subnet_id
  }

  frontend_port {
    name = local.fe_port_name
    port = 80
  }

  frontend_ip_configuration {
    name                 = local.fe_ip_name
    public_ip_address_id = azurerm_public_ip.this.id
  }

  backend_address_pool {
    name  = local.be_pool_name
    fqdns = var.backend_fqdns
  }

  probe {
    name                                      = local.probe_name
    protocol                                  = var.backend_protocol
    path                                      = "/"
    interval                                  = 30
    timeout                                   = 30
    unhealthy_threshold                       = 3
    pick_host_name_from_backend_http_settings = true

    match {
      status_code = ["200-499"]
    }
  }

  backend_http_settings {
    name                                = local.be_settings_name
    cookie_based_affinity               = "Disabled"
    port                                = var.backend_port
    protocol                            = var.backend_protocol
    request_timeout                     = 30
    pick_host_name_from_backend_address = true
    probe_name                          = local.probe_name
  }

  http_listener {
    name                           = local.listener_name
    frontend_ip_configuration_name = local.fe_ip_name
    frontend_port_name             = local.fe_port_name
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = local.rule_name
    rule_type                  = "Basic"
    priority                   = 100
    http_listener_name         = local.listener_name
    backend_address_pool_name  = local.be_pool_name
    backend_http_settings_name = local.be_settings_name
  }
}
