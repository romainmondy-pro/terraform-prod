terraform {
    required_providers {
        proxmox = {
            source = "bpg/proxmox"
            version = "0.42.0"
        }
    }
}

provider "proxmox" {
  endpoint = var.proxmox_source
  api_token = var.token 
  insecure = true
  ssh {
    agent = true
    username = var.user 
    password = var.password 
  }
}

module "debian_vm" {
  source = "./modules/debian"

  name_vm = "debian-exemple"
  
}