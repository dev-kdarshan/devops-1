variable "environment" {
  description = "Environment name."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Resource group created for this environment."
  type        = string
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
