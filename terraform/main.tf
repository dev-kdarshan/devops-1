# Root module: only creates the resource group and calls the modules.

resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

module "networking" {
  source = "../modules/networking"

  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  vnet_name           = local.names.vnet
  vnet_cidr           = var.vnet_cidr
  subnet_name         = local.names.subnet
  subnet_cidr         = var.subnet_cidr
  nsg_name            = local.names.nsg
  allowed_ssh_cidr    = var.allowed_ssh_cidr
  nic_name            = local.names.nic
  public_ip_name      = local.names.public_ip
  tags                = local.tags
}

module "linux_vm" {
  source = "../modules/linux-vm"

  name                 = local.names.vm
  location             = var.location
  resource_group_name  = azurerm_resource_group.main.name
  size                 = var.vm_size
  admin_username       = var.admin_username
  ssh_public_key       = var.ssh_public_key
  network_interface_id = module.networking.network_interface_id
  os_disk_type         = var.os_disk_type
  os_disk_size_gb      = var.os_disk_size_gb
  tags                 = local.tags
}
