resource "proxmox_download_file" "images" {
  for_each = var.images

  content_type = "import"
  datastore_id = each.value.datastore_id
  node_name    = each.value.node_name
  file_name    = each.value.file_name
  url          = each.value.url

  checksum                = each.value.checksum
  checksum_algorithm      = each.value.checksum_algorithm
  decompression_algorithm = each.value.decompression_algorithm
}

resource "proxmox_virtual_environment_file" "user_data" {
  for_each = {
    for name, vm in var.vms : name => vm
    if vm.user_data != null
  }

  content_type = "snippets"
  datastore_id = each.value.user_data.datastore_id
  node_name    = each.value.node_name

  source_raw {
    data      = each.value.user_data.content
    file_name = coalesce(each.value.user_data.file_name, "${each.key}-user-data.yaml")
  }
}

resource "proxmox_virtual_environment_vm" "vms" {
  for_each = var.vms

  vm_id       = each.value.vm_id
  name        = each.key
  node_name   = each.value.node_name
  description = each.value.description
  pool_id     = each.value.pool_id
  protection  = each.value.protection
  migrate     = each.value.migrate
  tags        = each.value.tags
  started     = each.value.started
  on_boot     = each.value.on_boot

  agent {
    enabled = each.value.agent.enabled
    timeout = each.value.agent.timeout
    trim    = each.value.agent.trim
    type    = each.value.agent.type
  }

  cpu {
    cores   = each.value.cpu.cores
    sockets = each.value.cpu.sockets
    type    = each.value.cpu.type
    units   = each.value.cpu.units
  }

  memory {
    dedicated = each.value.memory.dedicated
    floating  = each.value.memory.floating
  }

  dynamic "disk" {
    for_each = each.value.disks

    content {
      datastore_id = disk.value.datastore_id
      interface    = disk.value.interface
      size         = disk.value.size
      file_format  = disk.value.file_format
      iothread     = disk.value.iothread
      ssd          = disk.value.ssd
      discard      = disk.value.discard
      backup       = disk.value.backup
      replicate    = disk.value.replicate
      import_from = disk.key == "boot" && each.value.image != null ? (
        "${proxmox_download_file.images[each.value.image].datastore_id}:import/${proxmox_download_file.images[each.value.image].file_name}"
      ) : null
    }
  }

  dynamic "network_device" {
    for_each = each.value.network_devices

    content {
      bridge      = network_device.value.bridge
      model       = network_device.value.model
      vlan_id     = network_device.value.vlan_id
      firewall    = network_device.value.firewall
      mac_address = network_device.value.mac_address
    }
  }

  dynamic "clone" {
    for_each = each.value.clone == null ? [] : [each.value.clone]

    content {
      vm_id     = clone.value.vm_id
      full      = clone.value.full
      node_name = clone.value.node_name
    }
  }

  dynamic "initialization" {
    for_each = each.value.initialization != null || each.value.user_data != null ? [1] : []

    content {
      datastore_id = coalesce(
        try(each.value.initialization.datastore_id, null),
        try(each.value.user_data.datastore_id, null),
      )
      user_data_file_id = each.value.user_data == null ? null : proxmox_virtual_environment_file.user_data[each.key].id

      dynamic "dns" {
        for_each = try(each.value.initialization.dns, null) == null ? [] : [each.value.initialization.dns]

        content {
          domain  = dns.value.domain
          servers = dns.value.servers
        }
      }

      dynamic "ip_config" {
        for_each = try(each.value.initialization.ip_config, null) == null ? [] : [each.value.initialization.ip_config]

        content {
          dynamic "ipv4" {
            for_each = ip_config.value.ipv4 == null ? [] : [ip_config.value.ipv4]

            content {
              address = ipv4.value.address
              gateway = ipv4.value.gateway
            }
          }

          dynamic "ipv6" {
            for_each = ip_config.value.ipv6 == null ? [] : [ip_config.value.ipv6]

            content {
              address = ipv6.value.address
              gateway = ipv6.value.gateway
            }
          }
        }
      }

      dynamic "user_account" {
        for_each = try(each.value.initialization.user_account, null) == null ? [] : [each.value.initialization.user_account]

        content {
          username = user_account.value.username
          password = lookup(var.vm_passwords, each.key, null)
          keys     = user_account.value.keys
        }
      }
    }
  }

  dynamic "operating_system" {
    for_each = each.value.os_type == null ? [] : [each.value.os_type]

    content {
      type = operating_system.value
    }
  }

  dynamic "startup" {
    for_each = each.value.startup == null ? [] : [each.value.startup]

    content {
      order      = startup.value.order
      up_delay   = startup.value.up_delay
      down_delay = startup.value.down_delay
    }
  }
}
