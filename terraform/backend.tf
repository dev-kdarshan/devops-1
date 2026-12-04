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
