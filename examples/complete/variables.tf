variable "node_name" {
  description = "Proxmox node that hosts the example VM and image."
  type        = string
  default     = "node1"
}

variable "image_datastore_id" {
  description = "Datastore for the downloaded image and VM boot disk."
  type        = string
  default     = "local-lvm"
}

variable "snippet_datastore_id" {
  description = "Datastore that supports Proxmox snippets."
  type        = string
  default     = "local"
}

variable "image_url" {
  description = "URL from which Proxmox downloads the example disk image."
  type        = string
  default     = "https://example.com/system.qcow2"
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
