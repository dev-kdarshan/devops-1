locals {
  tags = {
    environment = var.environment
    project     = "azure-free-vm"
    managed_by  = "terraform"
  }
}
