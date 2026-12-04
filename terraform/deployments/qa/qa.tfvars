# QA values. Use a separate state key: free-vm/qa.tfstate.
# ssh_public_key and allowed_ssh_cidr are passed at run time.
environment     = "qa"
location        = "australiaeast"
location_code   = "aue"
vnet_cidr       = "10.2.0.0/16"
subnet_cidr     = "10.2.1.0/24"
vm_size         = "Standard_B2ats_v2"
admin_username  = "azureadmin"
os_disk_type    = "Premium_LRS"
os_disk_size_gb = 64
