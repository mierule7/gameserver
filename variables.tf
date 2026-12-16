variable "libvirt_uri" {
  description = "Libvirt connection URI of the hypervisor"
  type        = string
  default     = "qemu+ssh://amirul@192.168.0.30/system"
}

variable "pool" {
  description = "Libvirt storage pool for the VM disks"
  type        = string
  default     = "default"
}

variable "network" {
  description = "Libvirt network the VMs attach to"
  type        = string
  default     = "default"
}

variable "base_image_path" {
  description = "Path ON THE HYPERVISOR of the clean Ubuntu cloud image"
  type        = string
  default     = "/var/lib/libvirt/images/ubuntu-jammy-base.qcow2"
}

variable "admin_user" {
  description = "Login user created by cloud-init"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "Public SSH key installed for admin_user on every VM"
  type        = string

  validation {
    condition     = can(regex("^ssh-", var.ssh_public_key))
    error_message = "ssh_public_key must be a public key that starts with ssh- (for example ssh-ed25519 AAAA...)."
  }
}

variable "ssh_jump_host" {
  description = "Jump host used in the ssh_commands output"
  type        = string
  default     = "amirul@192.168.0.30"
}

variable "wait_for_ip" {
  description = "Make apply wait until each VM has a DHCP lease"
  type        = bool
  default     = false
}

variable "k3s_nodes" {
  description = "k3s VMs and their sizes"
  type = map(object({
    memory_mib    = number
    vcpu          = number
    disk_size_gib = number
  }))
  default = {
    "k3s-server" = { memory_mib = 2560, vcpu = 2, disk_size_gib = 30 }
    "k3s-worker" = { memory_mib = 3584, vcpu = 2, disk_size_gib = 40 }
  }
}
