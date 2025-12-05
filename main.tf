terraform {
  required_providers {
    redfish = {
      source  = "dell/redfish"
      version = "1.6.0"
    }
  }
}

provider "redfish" {
  redfish_servers = {
    server1 = {
      user         = var.idrac_user
      password     = var.idrac_password
      endpoint     = var.idrac_endpoint
      ssl_insecure = var.idrac_ssl_insecure
    }
  }
}

# Ubuntu 22.04.5 Desktop Installation
# ISO URL: http://releases.ubuntu.com/22.04.5/ubuntu-22.04.5-desktop-amd64.iso
# 
# Configuration:
#   - iDRAC credentials are read from terraform.tfvars OR environment variables
#   - Environment variables: TF_VAR_idrac_endpoint, TF_VAR_idrac_user, TF_VAR_idrac_password
#   - For mount-iso.sh: Use IDRAC_IP (or IDRAC_HOST), IDRAC_USER (or IDRAC_USERNAME), IDRAC_PASS (or IDRAC_PASSWORD)
# 
# Note: Run ./mount-iso.sh before terraform apply to mount the ISO via Redfish API

resource "redfish_boot_source_override" "boot_from_virtual_media" {
  redfish_server {
    redfish_alias = "server1"
  }
  
  system_id = "System.Embedded.1"
  
  boot_source_override_enabled = "Once"
  boot_source_override_target  = "Cd"
  # boot_source_override_mode not supported on 17G servers
  reset_type                   = "ForceRestart"
}

resource "redfish_power" "reboot_for_install" {
  redfish_server {
    redfish_alias = "server1"
  }
  
  system_id = "System.Embedded.1"
  
  desired_power_action = "ForceRestart"
  maximum_wait_time    = 120
  
  depends_on = [redfish_boot_source_override.boot_from_virtual_media]
}

output "installation_ready" {
  value = {
    boot_configured      = redfish_boot_source_override.boot_from_virtual_media.boot_source_override_target == "Cd"
    boot_override_type   = redfish_boot_source_override.boot_from_virtual_media.boot_source_override_enabled
    boot_target          = redfish_boot_source_override.boot_from_virtual_media.boot_source_override_target
    iso_url              = "http://releases.ubuntu.com/22.04.5/ubuntu-22.04.5-desktop-amd64.iso"
    ready_to_reboot      = redfish_boot_source_override.boot_from_virtual_media.boot_source_override_target == "Cd"
    note                 = "Run ./mount-iso.sh before terraform apply. Boot mode (UEFI/Legacy) not configurable via Terraform on 17G servers."
  }
  description = "Ubuntu installation readiness status"
}

output "installation_config" {
  value = {
    username  = var.ubuntu_username
    hostname  = var.ubuntu_hostname
    use_dhcp  = var.use_dhcp
    static_ip = var.use_dhcp ? "N/A (DHCP)" : var.static_ip
  }
  description = "Ubuntu installation configuration (password is sensitive)"
}

output "verification_commands" {
  value = {
    check_hostname = "curl -sk -u <idrac_user>:<idrac_password> ${var.idrac_endpoint}/redfish/v1/Systems/System.Embedded.1 | jq -r '.HostName'"
    check_boot     = "curl -sk -u <idrac_user>:<idrac_password> ${var.idrac_endpoint}/redfish/v1/Systems/System.Embedded.1/Boot | jq -r '.BootSourceOverrideEnabled'"
    idrac_console  = "${var.idrac_endpoint} (login: <idrac_user>/<idrac_password>, then open Virtual Console)"
    mount_iso_script = "./mount-iso.sh"
    run_script        = "./verify-installation.sh"
  }
  description = "Commands and methods to verify Ubuntu installation (replace <idrac_user> and <idrac_password> with actual values)"
}
