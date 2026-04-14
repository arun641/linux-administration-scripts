# linux-administration-scripts

Production-grade Bash scripts I use for day-to-day Linux server administration:
**server hardening, user management, log parsing, and automated provisioning.**

Tested on Ubuntu 22.04/24.04 and RHEL/Rocky 8/9.

## Contents

```
hardening/
  ssh_hardening.sh      # apply a safe SSH baseline (key-only, no root login)
  firewall_setup.sh     # baseline UFW/firewalld rules
users/
  add_user.sh           # create a user with sudo + SSH key in one step
  audit_users.sh        # report sudoers, empty passwords, stale accounts
logs/
  log_parser.sh         # summarise auth failures / errors from system logs
provisioning/
  bootstrap.sh          # first-boot provisioning for a fresh server
```

## Usage

```bash
sudo ./hardening/ssh_hardening.sh            # backs up sshd_config first
sudo ./hardening/firewall_setup.sh --web     # allow ssh + http/https
sudo ./users/add_user.sh deploy --sudo --key "ssh-ed25519 AAAA..."
sudo ./users/audit_users.sh
sudo ./logs/log_parser.sh --auth --top 10
sudo ./provisioning/bootstrap.sh --hostname web01 --timezone Asia/Kolkata
```

> All scripts back up any file before editing and can be reviewed with `--help`.

## Conventions

- `set -euo pipefail` in every script.
- Idempotent where possible — safe to re-run.
- Config changes write a timestamped `.bak` before modifying.

## License

MIT
