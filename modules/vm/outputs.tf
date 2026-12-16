output "name" {
  description = "VM name"
  value       = libvirt_domain.this.name
}

output "ip" {
  description = "DHCP address of the VM (no-ip until it has booted and a refresh has run)"
  value = (
    length(data.libvirt_domain_interface_addresses.this.interfaces) > 0 &&
    length(data.libvirt_domain_interface_addresses.this.interfaces[0].addrs) > 0
    ? data.libvirt_domain_interface_addresses.this.interfaces[0].addrs[0].addr
    : "no-ip"
  )
}
