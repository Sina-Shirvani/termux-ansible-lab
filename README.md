# Terraform and Ansible Switch Lab

Generate IOS-style configuration files for two access switches and one core switch from a single Jinja template. The lab runs locally with Ansible Core in Termux or Debian inside Termux. It works without a switch or simulator connection.

Terraform tracks the simulated topology in local state. Ansible combines the applied switch names and management IPs with the lab's VLAN definitions to generate one IOS-style config per switch. The Terraform lab uses the built-in `terraform_data` resource and needs no cloud account.

## Run the Terraform-to-Ansible demo

Use Debian inside Termux with Terraform 1.4 or newer and Ansible Core installed. If you installed Ansible in a Debian virtual environment, activate it in the current session with `source ~/ansible-venv/bin/activate`. Run these commands from the repository root.

```bash
terraform -chdir=terraform init
terraform -chdir=terraform plan -out=switches.tfplan
```

On the first run, the plan should show three resources to add. Review it, then apply and export the topology.

```bash
terraform -chdir=terraform apply switches.tfplan
terraform -chdir=terraform output -json ansible_vars > terraform/ansible-switches.json
ansible-playbook switch_configs.yml -e @terraform/ansible-switches.json
ansible-playbook switch_configs.yml -e @terraform/ansible-switches.json
```

The second Ansible run should report `changed=0` and `failed=0`. Open `generated/Access-Switch-01.cfg` to see the management IP alongside the VLAN configuration.

To demo a targeted change, edit only the IP for `Access-Switch-01` in `terraform/main.tf` after the first apply. Save a fresh plan and check that it shows one resource changing in place. Apply it and export the JSON again. Preview the corresponding Ansible change:

```bash
ansible-playbook switch_configs.yml --check --diff -e @terraform/ansible-switches.json
```

The preview should show a one-line IP change in `generated/Access-Switch-01.cfg`. Terraform state, saved plans, the JSON export, and rendered configs are ignored by Git.

## Run the Ansible lab on its own

Activate your Ansible virtual environment if you use one, then run these commands from the repository root.

```bash
ansible-playbook switch_configs.yml
cat generated/Access-Switch-01.cfg
ansible-playbook switch_configs.yml
```

On a fresh checkout, the first run creates the output directory and renders three configs. The second run should report `changed=0` and `failed=0`.

- `vars/topology.yml` defines the switches, management addresses, and shared VLANs.
- `templates/switch.cfg.j2` renders the complete configuration for a switch.
- `hosts.ini` points Ansible at the local machine.
- `generated/` holds the new output. The checked-in `configs/` directory contains samples from the original lab.

Change only the management IP of `Access-Switch-01` in `vars/topology.yml`. After the initial render, preview the change with:

```bash
ansible-playbook switch_configs.yml --check --diff
```

The diff should show one address line changing in one file. Drop `--check` to write the update.

## Earlier exercises

```bash
ansible-playbook first-lab.yml
ansible-playbook vlan-lab.yml
ansible-playbook multi-vlan.yml -e @sw1-vlans.yml
```

These exercises run a local task, write a single VLAN config, and load a VLAN list from a separate file. The original `first_playbook.yml` router exercise uses a hard-coded native Termux path.
