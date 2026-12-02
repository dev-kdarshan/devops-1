variable "location" {
  description = "Azure region for all networking resources."
  type        = string
}

variable "resource_group_name" {
  description = "Existing resource group the resources are created in."
  type        = string
}

variable "vnet_name" {
  description = "Virtual network name."
  type        = string
}

variable "vnet_cidr" {
  description = "Address space of the virtual network, e.g. 10.0.0.0/16."
  type        = string
}

variable "subnet_name" {
  description = "Subnet name."
  type        = string
}

variable "subnet_cidr" {
  description = "Address range of the subnet, e.g. 10.0.1.0/24."
  type        = string
}

variable "nsg_name" {
  description = "Network security group name."
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "Source CIDR allowed to reach SSH (port 22), e.g. 203.0.113.10/32."
  type        = string

  validation {
    condition     = can(cidrhost(var.allowed_ssh_cidr, 0))
    error_message = "allowed_ssh_cidr must be a valid CIDR, e.g. 203.0.113.10/32."
  }
}

variable "nic_name" {
  description = "Network interface name."
  type        = string
}

variable "public_ip_name" {
  description = "Public IP name."
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
