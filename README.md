# homelab-tofu

OpenTofu (Terraform) code that builds a Rocky Linux 9 server on my Proxmox homelab.

I used it to test whether I could rebuild one of my servers from nothing. OpenTofu
created the machine in 12 seconds, Ansible set it up, and I restored the database
from the previous night's backup. The whole thing took 23 minutes. The Ansible side is in
[homelab-infra](https://github.com/soibun-sol/homelab-infra).

## What it does
- Clones a Rocky 9 cloud image into a new VM (2 cores, 2 GB memory, 20 GB disk)
- Sets its address, DNS and login user with cloud-init
- Lets in SSH keys only

## Security
- The API token is read from an environment variable and is never in this repo
- The token belongs to its own Proxmox user, limited to one resource pool, so it
  can't change my real servers
- State files and SSH keys are ignored by Git

## Use it
Put your public SSH keys in `authorized_keys`, one per line, then:

```bash
export PROXMOX_VE_API_TOKEN='user@pve!name=secret'
tofu init
tofu plan
tofu apply
tofu destroy
```

Addresses, storage names and the image path match my lab, so change them for yours.

Written with help from an AI assistant. I ran and tested every step on my own hardware.
