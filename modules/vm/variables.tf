variable "name" {
  description = "VM name, also used as its hostname"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*$", var.name))
    error_message = "name must be lowercase letters, digits and hyphens (it becomes the hostname)."
  }
}

variable "memory_mib" {
  description = "Memory in MiB"
  type        = number
  default     = 1024

  validation {
    condition     = var.memory_mib >= 512
    error_message = "A VM needs at least 512 MiB of memory."
  }
}

variable "vcpu" {
  description = "Number of virtual CPUs"
  type        = number
  default     = 1
}

variable "disk_size_gib" {
  description = "Disk size in GiB (the base image is about 2.2 GiB)"
  type        = number
  default     = 10

  validation {
    condition     = var.disk_size_gib >= 3
    error_message = "disk_size_gib must be at least 3."
  }
}

variable "pool" {
  description = "Libvirt storage pool"
  type        = string
  default     = "default"
}

variable "network" {
  description = "Libvirt network to attach to"
  type        = string
  default     = "default"
}

variable "base_image_path" {
  description = "Path ON THE HYPERVISOR of the clean cloud image used as the backing file"
  type        = string
}

variable "admin_user" {
  description = "Login user created by cloud-init"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "Public SSH key installed for admin_user"
  type        = string
}

variable "wait_for_ip" {
  description = "Wait for a DHCP lease during apply"
  type        = bool
  default     = false
}
