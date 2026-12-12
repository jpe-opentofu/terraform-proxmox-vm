output "vm_ids" {
  description = "VM IDs created by this example."
  value       = module.vm.vm_ids
}

output "vm_names" {
  description = "VM names created by this example."
  value       = module.vm.vm_names
}

output "vm_ipv4_addresses" {
  description = "IPv4 addresses reported by the guest agent."
  value       = module.vm.vm_ipv4_addresses
}
