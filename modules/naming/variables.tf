variable "workload" {
  description = "Short workload or application identifier used in Azure resource names."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]+(-[a-z0-9]+)*$", var.workload))
    error_message = "workload must contain lowercase letters and numbers, with optional single hyphens between segments."
  }
}

variable "environment" {
  description = "Deployment environment identifier."
  type        = string

  validation {
    condition     = contains(["dev", "qa", "prod"], var.environment)
    error_message = "environment must be one of: dev, qa, prod."
  }
}

variable "location_code" {
  description = "Short Azure region code used in names, for example cin for Central India."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{2,6}$", var.location_code))
    error_message = "location_code must be 2-6 lowercase alphanumeric characters."
  }
}

variable "instance" {
  description = "Zero-padded instance number, for example 001."
  type        = string
  default     = "001"

  validation {
    condition     = can(regex("^[0-9]{3}$", var.instance))
    error_message = "instance must be exactly three digits, for example 001."
  }
}
