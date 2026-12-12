# terraform-proxmox-vm

OpenTofu module for managing Proxmox VE QEMU virtual machines, downloaded disk
images, and optional cloud-init user-data snippets.

The module does not configure the Proxmox provider. Configure `bpg/proxmox` in
the calling root module and pass the provider to this module.

## Usage

```hcl
module "vm" {
  source = "git::https://github.com/jpe-opentofu/terraform-proxmox-vm.git?ref=v0"

  vms = {
    web = {
      vm_id     = 101
      node_name = "node1"

      cpu    = { cores = 2 }
      memory = { dedicated = 2048 }

      disks = {
        boot = {
          datastore_id = "local-lvm"
          interface    = "scsi0"
          size         = 20
        }
      }

      network_devices = {
        primary = { bridge = "vmbr0" }
      }

      initialization = {
        datastore_id = "local-lvm"
        ip_config = {
          ipv4 = {
            address = "192.0.2.10/24"
            gateway = "192.0.2.1"
          }
        }
      }
    }
  }
}
```

Set `image` on a VM to a key in `images` to download and import that image on
the VM's node. The referenced image, VM, and `boot` disk must use the same node
and datastore. A VM can use a clone source instead of a downloaded image.

Set `user_data` to upload a cloud-init snippet for that VM. The VM's
`initialization` object can also configure DNS, IP addresses, and a guest user.
The snippet datastore must support the Proxmox `snippets` content type.

## Inputs and outputs

<!-- BEGIN_TF_DOCS -->
## Requirements

The following requirements are needed by this module:

- terraform (>= 1.9)

- proxmox (>= 0.125.2)

## Providers

The following providers are used by this module:

- proxmox (>= 0.125.2)

## Modules

No modules.

## Resources

The following resources are used by this module:

- [proxmox_download_file.images](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/download_file) (resource)
- [proxmox_virtual_environment_file.user_data](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/virtual_environment_file) (resource)
- [proxmox_virtual_environment_vm.vms](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/virtual_environment_vm) (resource)

## Required Inputs

No required inputs.

## Optional Inputs

The following input variables are optional (have default values):

### images

Description: Images to download to Proxmox nodes for use as VM boot disks.

Type:

```hcl
map(object({
    node_name               = string
    datastore_id            = string
    file_name               = string
    url                     = string
    checksum                = optional(string)
    checksum_algorithm      = optional(string)
    decompression_algorithm = optional(string)
  }))
```

Default: `{}`

### vm\_passwords

Description: Cloud-init user account passwords keyed by VM key; separate from vms so they stay sensitive.

Type: `map(string)`

Default: `{}`

### vm\_user\_data

Description: Cloud-init user-data content keyed by VM key, for each VM that sets user\_data; separate from vms so it stays sensitive.

Type: `map(string)`

Default: `{}`

### vms

Description: Virtual machines to create, keyed by their Proxmox VM name.

Type:

```hcl
map(object({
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
```

Default: `{}`

## Outputs

The following outputs are exported:

### vm\_ids

Description: Map of VM names to their Proxmox VM IDs.

### vm\_ipv4\_addresses

Description: IPv4 addresses reported by the QEMU agent, grouped by VM and network interface.

### vm\_names

Description: Map of VM keys to the VM names.
<!-- END_TF_DOCS -->

## Examples

- [Basic](examples/basic) creates a VM with a boot disk and one network device.
- [Complete](examples/complete) downloads an image, configures cloud-init, and
  uploads a user-data snippet.
