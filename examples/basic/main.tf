module "vm" {
  source = "../../"

  vms = {
    web = {
      vm_id     = 101
      node_name = var.node_name

      cpu    = { cores = 2 }
      memory = { dedicated = 2048 }

      disks = {
        boot = {
          datastore_id = var.datastore_id
          interface    = "scsi0"
          size         = 20
        }
      }

      network_devices = {
        primary = { bridge = "vmbr0" }
      }
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
}
