output "ansible_vars" {
  description = "Applied switch names and management IPs in the format Ansible expects."

  value = {
    switches = [
      for switch in terraform_data.switch : {
        hostname = switch.output.hostname
        mgmt_ip  = switch.output.management_ip
      }
    ]
  }
}
