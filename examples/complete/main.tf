module "vm" {
  source = "../../"

  images = {
    system = {
      node_name    = var.node_name
      datastore_id = var.image_datastore_id
      file_name    = "system.qcow2"
      url          = var.image_url
    }
  }

  vms = {
    web = {
      vm_id     = 101
      node_name = var.node_name
      image     = "system"
      tags      = ["example", "cloud-init"]

      cpu    = { cores = 2, sockets = 1 }
      memory = { dedicated = 2048 }

      disks = {
        boot = {
          datastore_id = var.image_datastore_id
          interface    = "scsi0"
        }
      }

      network_devices = {
        primary = { bridge = "vmbr0", firewall = true }
      }

      initialization = {
        datastore_id = var.snippet_datastore_id
        dns = {
          domain  = "example.com"
          servers = ["192.0.2.1"]
        }
        ip_config = {
          ipv4 = { address = "192.0.2.10/24", gateway = "192.0.2.1" }
        }
        user_account = {
          username = "debian"
          keys     = []
        }
      }

      user_data = {
        datastore_id = var.snippet_datastore_id
        content      = <<-CLOUD_CONFIG
          #cloud-config
          package_update: false
        CLOUD_CONFIG
      }
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
}
