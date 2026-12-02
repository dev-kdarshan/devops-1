# Dev values. ssh_public_key and allowed_ssh_cidr are NOT here (passed at run time).
environment         = "dev"
location            = "centralindia"
resource_group_name = "rg-devops-lab"
vnet_cidr           = "10.0.0.0/16"
subnet_cidr         = "10.0.1.0/24"
vm_size             = "Standard_B2ats_v2"
admin_username      = "azureadmin"
os_disk_type        = "Premium_LRS"
os_disk_size_gb     = 64
