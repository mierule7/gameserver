terraform {
  required_version = ">= 1.5.0"

  required_providers {
    libvirt = {
      source = "dmacvicar/libvirt"
      # Run `terraform version` and tighten this to the 0.9.x you have,
      # for example "~> 0.9.8". Commit .terraform.lock.hcl as well.
      version = ">= 0.9.0"
    }
  }
}

provider "libvirt" {
  uri = var.libvirt_uri
}
