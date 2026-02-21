variable "name_vm" {
  type = string
  default = "debian"
}

variable "node_vm" {
  type = string
  default = "promox"
}

variable "idclone" {
  type = number
  default = 108
}

variable "memory_vm" {
  type = number
  default = 512
}

variable "cpucores_vm" {
  type = number
  default = 1
}

variable "diskinterface_vm" {
  type = string
  default = "scsi0"
}

variable "disksize_vm" {
  type = number
  default = 20
}

variable "networkbridge_vm" {
  type = string
  default = "vmbr0"
}

variable "ip_vm" {
  type = string
  default = "dhcp"
}

variable "gateway_vm" {
  type = string
  default = ""
}

variable "type_vm" {
  type = string
  default = "default"
}