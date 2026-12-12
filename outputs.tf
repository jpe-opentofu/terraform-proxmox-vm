output "vm_ids" {
  description = "Map of VM names to their Proxmox VM IDs."
  value       = { for name, vm in proxmox_virtual_environment_vm.vms : name => vm.vm_id }
}

output "vm_names" {
  description = "Map of VM keys to the VM names."
  value       = { for name, vm in proxmox_virtual_environment_vm.vms : name => vm.name }
}

output "vm_ipv4_addresses" {
  description = "IPv4 addresses reported by the QEMU agent, grouped by VM and network interface."
  value       = { for name, vm in proxmox_virtual_environment_vm.vms : name => try(vm.ipv4_addresses, []) }
}
