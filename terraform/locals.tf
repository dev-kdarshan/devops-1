locals {
  workload = "devopslab"

  names = {
    vnet      = "vnet-${local.workload}"
    subnet    = "snet-${local.workload}"
    nsg       = "nsg-${local.workload}"
    nic       = "nic-${local.workload}"
    public_ip = "pip-${local.workload}"
    vm        = "vm-${local.workload}"
  }

  tags = {
    environment = var.environment
    project     = "azure-free-vm"
    managed_by  = "terraform"
  }
}
