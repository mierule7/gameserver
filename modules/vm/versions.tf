# A module must declare its own provider source. Without this block Terraform
# assumes hashicorp/libvirt, which does not exist, and init fails.
# The provider CONFIGURATION (the uri) stays in the root module only.
terraform {
  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = ">= 0.9.0"
    }
  }
}
