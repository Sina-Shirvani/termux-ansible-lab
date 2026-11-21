terraform {
  required_version = ">= 1.4.0"
}

variable "switches" {
  description = "Switch hostnames and management IPs for the local lab."
  type        = map(string)

  default = {
    Access-Switch-01 = "10.10.1.11"
    Access-Switch-02 = "10.10.1.12"
    Core-Switch-01   = "10.10.1.1"
  }
}

resource "terraform_data" "switch" {
  for_each = var.switches

  input = {
    hostname      = each.key
    management_ip = each.value
  }
}
