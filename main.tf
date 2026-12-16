# k3s nodes: the same module called once per entry in var.k3s_nodes
module "k3s" {
  source   = "./modules/vm"
  for_each = var.k3s_nodes

  name          = each.key
  memory_mib    = each.value.memory_mib
  vcpu          = each.value.vcpu
  disk_size_gib = each.value.disk_size_gib

  pool            = var.pool
  network         = var.network
  base_image_path = var.base_image_path
  admin_user      = var.admin_user
  ssh_public_key  = var.ssh_public_key
  wait_for_ip     = var.wait_for_ip
}

locals {
  vm_ips = { for k, m in module.k3s : k => m.ip }
}