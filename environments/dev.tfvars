# subscription_id is passed via TF_VAR_subscription_id or -var to keep it out of git.
project            = "lz"
environment        = "dev"
location           = "uaenorth"
address_space      = ["10.10.0.0/16"]
app_service_sku    = "B1"
log_retention_days = 30

subnets = {
  app_integration   = "10.10.1.0/24"
  private_endpoints = "10.10.2.0/24"
  management        = "10.10.3.0/24"
}

tags = {
  owner = "platform-team"
}
