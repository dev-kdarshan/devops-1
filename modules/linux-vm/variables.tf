variable "name" {
  description = "VM name."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Existing resource group the VM is created in."
  type        = string
}

variable "size" {
  description = "VM size. Restricted to the sizes in the Azure free account offer."
  type        = string

  validation {
    condition     = contains(["Standard_B1s", "Standard_B2pts_v2", "Standard_B2ats_v2"], var.size)
    error_message = "Use only free-tier VM sizes: Standard_B1s, Standard_B2pts_v2 or Standard_B2ats_v2."
  }
}

variable "admin_username" {
  description = "Admin user created on the VM (SSH key login only)."
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key (contents of the .pub file)."
  type        = string

  validation {
    condition     = can(regex("^ssh-(rsa|ed25519) ", var.ssh_public_key))
    error_message = "ssh_public_key must be an ssh-rsa or ssh-ed25519 public key."
  }
}

variable "network_interface_id" {
  description = "ID of the NIC to attach (from the networking module)."
  type        = string
}

variable "os_disk_type" {
  description = "OS disk type."
  type        = string
  default     = "Premium_LRS"

  validation {
    condition     = contains(["Standard_LRS", "StandardSSD_LRS", "Premium_LRS"], var.os_disk_type)
    error_message = "os_disk_type must be Standard_LRS, StandardSSD_LRS or Premium_LRS."
  }
}

variable "os_disk_size_gb" {
  description = "OS disk size in GB."
  type        = number
  default     = 64
}

variable "tags" {
  description = "Tags applied to the VM."
  type        = map(string)
  default     = {}
}
