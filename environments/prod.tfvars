project            = "lz"
environment        = "prod"
location           = "uaenorth"
address_space      = ["10.20.0.0/16"]
app_service_sku    = "P1v3"
log_retention_days = 90

subnets = {
  app_integration   = "10.20.1.0/24"
  private_endpoints = "10.20.2.0/24"
  management        = "10.20.3.0/24"
}

management_source_cidrs = ["203.0.113.0/24"] # example VPN range - replace

tags = {
  owner       = "platform-team"
  criticality = "high"
}
