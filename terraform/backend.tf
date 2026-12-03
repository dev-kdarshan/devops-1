# Remote state in Azure Storage, using Entra ID (no storage keys).
# The storage account is created once, by hand, BEFORE `terraform init` (see README).
# The state key is NOT set here. It is passed at init time so dev and prod
# get separate state files:
#   terraform init -backend-config="key=free-vm/dev.tfstate"
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "sttfstatedevopslab"
    container_name       = "tfstate"
    use_azuread_auth     = true
  }
}
