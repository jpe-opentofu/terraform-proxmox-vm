mock_provider "proxmox" {
  mock_resource "proxmox_virtual_environment_file" {
    defaults = {
      id = "local:snippets/web-user-data.yaml"
    }
  }
}

run "vm_settings_reach_the_provider" {
  command = plan

  variables {
    vms = {
      web = {
        vm_id     = 101
        node_name = "node1"
        tags      = ["example"]
        started   = false
        on_boot   = false
        cpu       = { cores = 4, type = "x86-64-v2" }
        memory    = { dedicated = 4096 }
        disks = {
          boot = { datastore_id = "local-lvm", interface = "scsi0", size = 40 }
        }
        network_devices = {
          primary = { bridge = "vmbr0", firewall = true }
        }
        initialization = {
          datastore_id = "local-lvm"
          ip_config = {
            ipv4 = { address = "192.0.2.10/24", gateway = "192.0.2.1" }
          }
        }
      }
    }
  }

  assert {
    condition     = proxmox_virtual_environment_vm.vms["web"].vm_id == 101
    error_message = "vm_id must reach the VM resource."
  }

  assert {
    condition     = proxmox_virtual_environment_vm.vms["web"].cpu[0].cores == 4
    error_message = "cpu.cores must reach the VM resource."
  }

  assert {
    condition     = proxmox_virtual_environment_vm.vms["web"].disk[0].interface == "scsi0"
    error_message = "The boot disk must reach the VM resource."
  }

  assert {
    condition     = proxmox_virtual_environment_vm.vms["web"].on_boot == false && proxmox_virtual_environment_vm.vms["web"].started == false
    error_message = "The on_boot and started settings must reach the VM resource."
  }
}

run "image_download_is_attached_to_the_boot_disk" {
  command = plan

  variables {
    images = {
      system = {
        node_name    = "node1"
        datastore_id = "local-lvm"
        file_name    = "system.qcow2"
        url          = "https://example.com/system.qcow2"
      }
    }
    vms = {
      web = {
        vm_id     = 101
        node_name = "node1"
        image     = "system"
        disks = {
          boot = { datastore_id = "local-lvm", interface = "scsi0" }
        }
      }
    }
  }

  assert {
    condition     = proxmox_download_file.images["system"].content_type == "import"
    error_message = "Downloaded VM images must use content_type = import."
  }

  assert {
    condition     = proxmox_virtual_environment_vm.vms["web"].disk[0].import_from == "local-lvm:import/system.qcow2"
    error_message = "The image reference must reach disk.import_from on the boot disk."
  }
}

run "user_data_is_uploaded_and_attached" {
  # The snippet ID is only known after apply, so it is fixed here for the plan.
  override_resource {
    target = proxmox_virtual_environment_file.user_data
    values = {
      id = "local:snippets/web-user-data.yaml"
    }
  }

  command = plan

  variables {
    vms = {
      web = {
        vm_id     = 101
        node_name = "node1"
        user_data = {
          datastore_id = "local"
        }
      }
    }
    vm_user_data = {
      web = "#cloud-config\n"
    }
  }

  assert {
    condition     = proxmox_virtual_environment_file.user_data["web"].content_type == "snippets"
    error_message = "User data must be uploaded as a Proxmox snippet."
  }

  assert {
    condition     = proxmox_virtual_environment_vm.vms["web"].initialization[0].user_data_file_id == "local:snippets/web-user-data.yaml"
    error_message = "The uploaded user-data snippet must be attached to VM initialization."
  }
}

run "clone_migration_and_startup_settings_reach_the_vm" {
  command = plan

  variables {
    vms = {
      web = {
        vm_id     = 101
        node_name = "node1"
        migrate   = true
        clone     = { vm_id = 9000, full = true }
        startup   = { order = 20, up_delay = 15 }
      }
    }
  }

  assert {
    condition     = proxmox_virtual_environment_vm.vms["web"].clone[0].vm_id == 9000
    error_message = "The clone source must reach the VM resource."
  }

  assert {
    condition     = proxmox_virtual_environment_vm.vms["web"].migrate == true
    error_message = "migrate must reach the VM resource."
  }

  assert {
    condition     = proxmox_virtual_environment_vm.vms["web"].startup[0].order == 20
    error_message = "Startup configuration must reach the VM resource."
  }
}

run "unknown_image_reference_is_rejected" {
  command = plan

  variables {
    vms = {
      web = {
        vm_id     = 101
        node_name = "node1"
        image     = "missing"
        disks = {
          boot = { datastore_id = "local-lvm", interface = "scsi0" }
        }
      }
    }
  }

  expect_failures = [var.vms]
}
