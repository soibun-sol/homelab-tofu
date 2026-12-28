# Builds the lnx01 rebuild test server on pve1.
# The API token comes from the PROXMOX_VE_API_TOKEN variable, never from this file.

terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.127.0"
    }
  }
}

provider "proxmox" {
  endpoint = "https://192.168.30.10:8006/"
}

resource "proxmox_virtual_environment_vm" "rebuild01" {
  name        = "rebuild01"
  description = "Rebuild test for lnx01, made by OpenTofu. Safe to delete."
  node_name   = "pve1"
  vm_id       = 330
  pool_id     = "tofu"
  on_boot     = false

  # The cloud image has no guest agent, so stop it instead of waiting for one.
  stop_on_destroy = true

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 2048
  }

  scsi_hardware = "virtio-scsi-single"

  disk {
    datastore_id = "local-lvm"
    import_from  = "local:import/rocky9-cloud.qcow2"
    interface    = "scsi0"
    size         = 20
    discard      = "on"
    backup       = false
  }

  network_device {
    bridge = "vmbr0"
  }

  operating_system {
    type = "l26"
  }

  # Cloud images log to the serial console.
  serial_device {}

  initialization {
    datastore_id = "local-lvm"

    dns {
      servers = ["192.168.30.1"]
    }

    ip_config {
      ipv4 {
        address = "192.168.30.63/24"
        gateway = "192.168.30.1"
      }
    }

    user_account {
      username = "keegan"
      keys     = [for k in split("\n", trimspace(file("${path.module}/authorized_keys"))) : trimspace(k)]
    }
  }
}

output "address" {
  value = "192.168.30.63"
}
