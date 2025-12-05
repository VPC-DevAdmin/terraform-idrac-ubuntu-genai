# Ubuntu GenAI Endpoint via iDRAC

Terraform module that prepares a Dell server for Ubuntu installation over iDRAC using the Redfish provider.  
The module:

- Configures one iDRAC target via the `dell/redfish` provider  
- Sets a one–time boot from virtual media (ISO mounted with Redfish or the iDRAC console)  
- Triggers a reboot to start the Ubuntu installer  
- Exposes helpful outputs so you can confirm the system state  
- Ships helper scripts to mount the ISO and verify the installation  

This module does not run the OS installer itself. It prepares the system so that an Ubuntu 22.04.5 ISO mounted via iDRAC can boot and install.

---

## Usage

```hcl
terraform {
  required_version = ">= 1.4"

  required_providers {
    redfish = {
      source  = "dell/redfish"
      version = "1.6.0"
    }
  }
}

module "ubuntu_genai" {
  source  = "VPC-DevAdmin/ubuntu-genai/idrac"
  version = "0.1.0"

  # iDRAC access settings
  idrac_endpoint = "https://10.0.0.5"
  idrac_user     = "root"
  idrac_password = var.idrac_password  

  # Ubuntu host settings
  ubuntu_username = "ubuntu"
  ubuntu_password = var.ubuntu_password
  ubuntu_hostname = "genai-ubuntu-01"

  # Optional SSH keys
  ssh_keys = [
    "ssh-ed25519 AAAA... user@example"
  ]

  # Networking
  use_dhcp = true

  # When using static networking:
  # static_ip      = "10.0.0.50"
  # static_gateway = "10.0.0.1"
  # static_netmask = "24"
  # static_dns     = ["10.0.0.10", "10.0.0.11"]
}

