variable "images" {
  description = "Images to download to Proxmox nodes for use as VM boot disks."
  type = map(object({
    node_name               = string
    datastore_id            = string
    file_name               = string
    url                     = string
    checksum                = optional(string)
    checksum_algorithm      = optional(string)
    decompression_algorithm = optional(string)
  }))
  default = {}

  validation {
    condition = alltrue([
      for image in values(var.images) :
      image.decompression_algorithm == null || contains(["gz", "lzo", "zst", "bz2"], image.decompression_algorithm)
    ])
    error_message = "images.<key>.decompression_algorithm must be gz, lzo, zst, or bz2."
  }
}

variable "vms" {
  description = "Virtual machines to create, keyed by their Proxmox VM name."
  type = map(object({
    vm_id       = number
    node_name   = string
    description = optional(string)
    pool_id     = optional(string)
    protection  = optional(bool)
    migrate     = optional(bool)
    tags        = optional(list(string), [])
    started     = optional(bool, true)
    on_boot     = optional(bool, true)
    os_type     = optional(string)
    startup = optional(object({
      order      = optional(number)
      up_delay   = optional(number)
      down_delay = optional(number)
    }))

    cpu = optional(object({
      cores   = optional(number, 2)
      sockets = optional(number, 1)
      type    = optional(string)
      units   = optional(number)
    }), {})

    memory = optional(object({
      dedicated = optional(number, 2048)
      floating  = optional(number)
    }), {})

    disks = optional(map(object({
      datastore_id = string
      interface    = string
      size         = optional(number)
      file_format  = optional(string)
      iothread     = optional(bool)
      ssd          = optional(bool)
      discard      = optional(string)
      backup       = optional(bool)
      replicate    = optional(bool)
    })), {})

    network_devices = optional(map(object({
      bridge      = string
      model       = optional(string)
      vlan_id     = optional(number)
      firewall    = optional(bool)
      mac_address = optional(string)
    })), {})

    clone = optional(object({
      vm_id     = number
      full      = optional(bool)
      node_name = optional(string)
    }))
    image = optional(string)

    initialization = optional(object({
      datastore_id = optional(string)
      dns = optional(object({
        domain  = optional(string)
        servers = optional(list(string))
      }))
      ip_config = optional(object({
        ipv4 = optional(object({
          address = optional(string)
          gateway = optional(string)
        }))
        ipv6 = optional(object({
          address = optional(string)
          gateway = optional(string)
        }))
      }))
      user_account = optional(object({
        username = optional(string)
        keys     = optional(list(string), [])
      }))
    }))

    user_data = optional(object({
      datastore_id = string
      file_name    = optional(string)
    }))

    agent = optional(object({
      enabled = optional(bool, true)
      timeout = optional(string)
      trim    = optional(bool)
      type    = optional(string)
    }), {})
  }))
  default = {}

  validation {
    condition = length(distinct([
      for vm in values(var.vms) : vm.vm_id
    ])) == length(var.vms)
    error_message = "Each VM must have a unique vm_id."
  }

  validation {
    condition = alltrue([
      for vm in values(var.vms) :
      vm.initialization == null || vm.user_data != null || try(vm.initialization.datastore_id != null, false)
    ])
    error_message = "Set initialization.datastore_id when using initialization without a user_data snippet."
  }

  validation {
    condition = alltrue([
      for vm in values(var.vms) :
      vm.image == null || try(
        vm.clone == null &&
        contains(keys(var.images), vm.image) &&
        contains(keys(vm.disks), "boot") &&
        vm.node_name == var.images[vm.image].node_name &&
        vm.disks["boot"].datastore_id == var.images[vm.image].datastore_id,
        false,
      )
    ])
    error_message = "A VM image reference must exist in images, use a matching node and datastore, and have a boot disk; it cannot be combined with clone."
  }
}

variable "vm_user_data" {
  description = "Cloud-init user-data content keyed by VM key, for each VM that sets user_data; separate from vms so it stays sensitive."
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "vm_passwords" {
  description = "Cloud-init user account passwords keyed by VM key; separate from vms so they stay sensitive."
  type        = map(string)
  default     = {}
  sensitive   = true
}
