output "vnet_id" {
  description = "Virtual network ID."
  value       = azurerm_virtual_network.this.id
}

output "subnet_id" {
  description = "Subnet ID."
  value       = azurerm_subnet.this.id
}

output "nsg_id" {
  description = "Network security group ID."
  value       = azurerm_network_security_group.this.id
}

output "network_interface_id" {
  description = "NIC ID, attached to the VM by the linux-vm module."
  value       = azurerm_network_interface.this.id
}

output "public_ip_address" {
  description = "Public IP address of the VM."
  value       = azurerm_public_ip.this.ip_address
}
