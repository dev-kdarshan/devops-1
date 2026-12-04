variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["dev", "qa", "prod"], var.environment)
    error_message = "environment must be one of: dev, qa, prod."
  }
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "centralindia"
}

variable "location_code" {
  description = "Short region identifier used by the naming module, for example cin for Central India."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{2,6}$", var.location_code))
    error_message = "location_code must be 2-6 lowercase alphanumeric characters."
  }
}

variable "vnet_cidr" {
  description = "Virtual network address space."
  type        = string
}

variable "subnet_cidr" {
  description = "Subnet address range (must sit inside vnet_cidr)."
  type        = string
}

variable "vm_size" {
  description = "VM size (validated inside the linux-vm module)."
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "admin_username" {
  description = "Admin user on the VM."
  type        = string
  default     = "azureadmin"
}

variable "os_disk_type" {
  description = "OS disk type."
  type        = string
  default     = "Premium_LRS"
}

variable "os_disk_size_gb" {
  description = "OS disk size in GB."
  type        = number
  default     = 64
}

# Not in the tfvars files. Passed at run time (TF_VAR_... or pipeline variables).
variable "ssh_public_key" {
  description = "SSH public key for the admin user."
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "Your public IP in CIDR form, e.g. 203.0.113.10/32."
  type        = string
}
