output "resource_group_name" {
  description = "Resource group of this environment."
  value       = azurerm_resource_group.main.name
}

output "vm_name" {
  description = "VM name."
  value       = module.linux_vm.name
}

output "public_ip_address" {
  description = "Public IP of the VM."
  value       = module.networking.public_ip_address
}

output "ssh_command" {
  description = "Command to connect to the VM."
  value       = "ssh ${var.admin_username}@${module.networking.public_ip_address}"
}
