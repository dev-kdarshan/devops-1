locals {
  name_suffix = "${var.workload}-${var.environment}-${var.location_code}-${var.instance}"

  resource_names = {
    resource_group         = "rg-${local.name_suffix}"
    virtual_network        = "vnet-${local.name_suffix}"
    subnet                 = "snet-${local.name_suffix}"
    network_security_group = "nsg-${local.name_suffix}"
    network_interface      = "nic-${local.name_suffix}"
    virtual_machine        = "vm-${local.name_suffix}"
    public_ip              = "pip-${local.name_suffix}"
  }
}

  # Storage Account naming is intentionally excluded.
  # state Storage Account is managed separately and must remain unchanged.