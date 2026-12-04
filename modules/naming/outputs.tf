output "resource_names" {
  description = "Map of standardized names for supported Azure resources."
  value       = local.resource_names
}

output "resource_group_name" {
  description = "Generated Azure Resource Group name."
  value       = local.resource_names.resource_group
}

output "virtual_network_name" {
  description = "Generated Azure Virtual Network name."
  value       = local.resource_names.virtual_network
}

output "subnet_name" {
  description = "Generated Azure subnet name."
  value       = local.resource_names.subnet
}

output "network_security_group_name" {
  description = "Generated Network Security Group name."
  value       = local.resource_names.network_security_group
}

output "network_interface_name" {
  description = "Generated Network Interface name."
  value       = local.resource_names.network_interface
}

output "virtual_machine_name" {
  description = "Generated Virtual Machine name."
  value       = local.resource_names.virtual_machine
}

output "public_ip_name" {
  description = "Generated Public IP name."
  value       = local.resource_names.public_ip
}
