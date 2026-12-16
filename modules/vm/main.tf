# Everything needed for ONE VM. The root module calls this once per VM.

resource "libvirt_volume" "disk" {
  name     = "${var.name}.qcow2"
  pool     = var.pool
  capacity = var.disk_size_gib * 1024 * 1024 * 1024
  target   = { format = { type = "qcow2" } }

  backing_store = {
    path   = var.base_image_path
    format = { type = "qcow2" }
  }
}

resource "libvirt_cloudinit_disk" "init" {
  name = "${var.name}-cidata"

  user_data = templatefile("${path.module}/user-data.yaml.tftpl", {
    hostname = var.name
    username = var.admin_user
    ssh_key  = trimspace(var.ssh_public_key)
  })

  meta_data = yamlencode({
    "instance-id"    = var.name
    "local-hostname" = var.name
  })
}

resource "libvirt_volume" "init" {
  name = "${var.name}-init.iso"
  pool = var.pool

  create = {
    content = {
      url = libvirt_cloudinit_disk.init.path
    }
  }
}

resource "libvirt_domain" "this" {
  name    = var.name
  type    = "kvm"
  memory  = var.memory_mib * 1024 # the provider takes KiB
  vcpu    = var.vcpu
  running = true

  os = {
    type         = "hvm"
    type_arch    = "x86_64"
    type_machine = "q35"
  }

  devices = {
    disks = [
      {
        driver = {
          name = "qemu"
          type = "qcow2"
        }
        source = {
          volume = {
            pool   = libvirt_volume.disk.pool
            volume = libvirt_volume.disk.name
          }
        }
        target = {
          dev = "vda"
          bus = "virtio"
        }
      },
      {
        device = "cdrom"
        source = {
          file = {
            file = libvirt_volume.init.path
          }
        }
        target = {
          dev = "sda"
          bus = "sata"
        }
      }
    ]

    interfaces = [
      {
        source      = { network = { network = var.network } }
        model       = { type = "virtio" }
        wait_for_ip = var.wait_for_ip ? { timeout = 180, source = "lease" } : null
      }
    ]

    consoles = [
      {
        target = {
          type = "serial"
          port = 0
        }
      }
    ]
  }
}

data "libvirt_domain_interface_addresses" "this" {
  domain = libvirt_domain.this.name
  source = "lease"
}
