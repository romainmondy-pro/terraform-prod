terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
      version = "0.42.0"
    }
  }
}

resource "proxmox_virtual_environment_vm" "debian_vm" {
  name = var.name_vm
  node_name = var.node_vm

  keyboard_layout = "fr"

  clone {
    vm_id = var.idclone
    full = true
  }
  memory {
    dedicated = var.memory_vm
  }
  cpu {
    cores = var.cpucores_vm
  }
  disk {
    interface = var.diskinterface_vm
    size = var.disksize_vm
  }
  network_device {
    bridge = var.networkbridge_vm
  }
  agent {
    enabled = true
  }
  initialization {
    user_data_file_id = proxmox_virtual_environment_file.type_vm.id
    ip_config {
        ipv4 {
            address = var.ip_vm
            gateway = var.gateway_vm
        }
    }
  }
}

resource "proxmox_virtual_environment_file" "type_vm" {
  content_type = "snippets"
  datastore_id = "terraform"
  node_name = var.node_vm

  source_file {
    path = "${path.module}/../cloud-init/${var.type_vm}.yaml"
  }
}