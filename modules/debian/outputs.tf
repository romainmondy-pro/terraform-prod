locals {
  ports = {
    "srv-web" = 80
    "super" = 3000
    "default" = 22
  }
  port = local.ports[var.type_vm]
  ipvm = proxmox_virtual_environment_vm.debian_vm.initialization[0].ip_config[0].ipv4[0].address
}


output "ipvm" {
  value = local.ipvm
}

output "namevm" {
  value = proxmox_virtual_environment_vm.debian_vm.name
}


output "access" {
  value = var.type_vm == "default" ? "ssh user@${local.ipvm}" : "http://${local.ipvm}:${local.port}"
}