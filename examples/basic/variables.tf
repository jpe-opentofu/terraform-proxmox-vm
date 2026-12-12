variable "node_name" {
  description = "Proxmox node that hosts the example VM."
  type        = string
  default     = "node1"
}

variable "datastore_id" {
  description = "Datastore for the example VM disk."
  type        = string
  default     = "local-lvm"
}
