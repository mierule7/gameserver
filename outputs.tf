locals {
  vm_ips = merge(
    { for k, m in module.web : k => m.ip },
    { (module.db.name) = module.db.ip }
  )
}

output "vm_ips" {
  description = "DHCP address of each VM"
  value       = local.vm_ips
}

output "ssh_commands" {
  description = "Ready-to-paste SSH commands, going through the hypervisor as a jump host"
  value = {
    for name, ip in local.vm_ips :
    name => ip == "no-ip" ? "no IP yet: wait a minute, then run terraform apply -refresh-only" : "ssh -J ${var.ssh_jump_host} ${var.admin_user}@${ip}"
  }
}
