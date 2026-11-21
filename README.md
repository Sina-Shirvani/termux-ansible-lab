# Termux Ansible VLAN Lab

Generate IOS-style configuration files for two access switches and one core switch from a single Jinja template. The lab runs locally with Ansible Core in Termux or Debian inside Termux. It works without a switch or simulator connection.

## Run the three-switch lab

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
