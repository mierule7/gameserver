# Web tier: the same module called once per name (for_each on a module)
module "web" {
  source   = "./modules/vm"
  for_each = var.web_names

  name          = each.key
  memory_mib    = 1024
  vcpu          = 1
  disk_size_gib = 10

  pool            = var.pool
  network         = var.network
  base_image_path = var.base_image_path
  admin_user      = var.admin_user
  ssh_public_key  = var.ssh_public_key
  wait_for_ip     = var.wait_for_ip
}

# Database: the same module again, with a bigger size
module "db" {
  source = "./modules/vm"

  name          = "db-0"
  memory_mib    = 2048
  vcpu          = 2
  disk_size_gib = 20

  pool            = var.pool
  network         = var.network
  base_image_path = var.base_image_path
  admin_user      = var.admin_user
  ssh_public_key  = var.ssh_public_key
  wait_for_ip     = var.wait_for_ip
}
