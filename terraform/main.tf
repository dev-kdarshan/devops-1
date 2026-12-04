# Root module: creates the environment resource group and composes reusable modules.

module "naming" {
  source = "../modules/naming"

  workload      = "devops"
  environment   = var.environment
  location_code = var.location_code
  instance      = "001"
}

resource "azurerm_resource_group" "main" {
  name     = module.naming.resource_group_name
  location = var.location
  tags     = local.tags
}

module "networking" {
  source = "../modules/networking"

  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  vnet_name           = module.naming.virtual_network_name
  vnet_cidr           = var.vnet_cidr
  subnet_name         = module.naming.subnet_name
  subnet_cidr         = var.subnet_cidr
  nsg_name            = module.naming.network_security_group_name
  allowed_ssh_cidr    = var.allowed_ssh_cidr
  nic_name            = module.naming.network_interface_name
  public_ip_name      = module.naming.public_ip_name
  tags                = local.tags
}

module "linux_vm" {
  source = "../modules/linux-vm"

  name                 = module.naming.virtual_machine_name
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
