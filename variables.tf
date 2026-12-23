variable "subscription_id" {
  description = "Target Azure subscription ID."
  type        = string
}

variable "project" {
  description = "Short project name used in resource names (lowercase letters and digits)."
  type        = string
  default     = "lz"

  validation {
    condition     = can(regex("^[a-z0-9]{2,8}$", var.project))
    error_message = "project must be 2-8 lowercase letters or digits."
  }
}

variable "environment" {
  description = "Environment name."
  type        = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test or prod."
  }
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "uaenorth"
}

variable "address_space" {
  description = "VNet address space."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "subnets" {
  description = "Subnet CIDRs by role."
  type = object({
    app_integration   = string
    private_endpoints = string
    management        = string
  })
  default = {
    app_integration   = "10.10.1.0/24"
    private_endpoints = "10.10.2.0/24"
    management        = "10.10.3.0/24"
  }
}

variable "management_source_cidrs" {
  description = "CIDRs allowed to reach the management subnet over SSH/RDP (e.g. office or VPN range)."
  type        = list(string)
  default     = []
}

variable "app_service_sku" {
  description = "App Service plan SKU (P0v3/P1v3 recommended for VNet integration in production)."
  type        = string
  default     = "B1"
}

variable "log_retention_days" {
  description = "Log Analytics retention in days."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Extra tags applied to every resource."
  type        = map(string)
  default     = {}
}
