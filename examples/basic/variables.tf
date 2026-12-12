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

variable "proxmox_endpoint" {
  description = "Proxmox VE API endpoint, for example https://pve.example.com:8006/."
  type        = string
}

variable "proxmox_api_token" {
  description = "Proxmox VE API token in the form user@realm!tokenid=secret."
  type        = string
  sensitive   = true
}
