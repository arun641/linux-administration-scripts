#!/usr/bin/env bash
#
# ssh_hardening.sh — apply a safe SSH baseline.
# Disables root login and password auth, sets sane timeouts. Backs up first.
#
set -euo pipefail

CONF=/etc/ssh/sshd_config
[[ $EUID -ne 0 ]] && { echo "run as root" >&2; exit 1; }
[[ -f "$CONF" ]] || { echo "$CONF not found" >&2; exit 1; }

backup="${CONF}.bak.$(date +%Y%m%d-%H%M%S)"
cp "$CONF" "$backup"
echo "backed up sshd_config -> $backup"

set_opt() {
    local key="$1" val="$2"
    if grep -qiE "^\s*#?\s*${key}\b" "$CONF"; then
        sed -i -E "s|^\s*#?\s*${key}\b.*|${key} ${val}|I" "$CONF"
    else
        echo "${key} ${val}" >> "$CONF"
    fi
    echo "  set ${key} ${val}"
}

set_opt PermitRootLogin       no
set_opt PasswordAuthentication no
set_opt PubkeyAuthentication  yes
set_opt X11Forwarding         no
set_opt MaxAuthTries          4
set_opt ClientAliveInterval   300
set_opt ClientAliveCountMax   2
set_opt LoginGraceTime        30

echo "validating config..."
if sshd -t; then
    systemctl reload ssh 2>/dev/null || systemctl reload sshd
    echo "SSH hardened and reloaded. (Keep your current session open to verify access!)"
else
    echo "config test FAILED — restoring backup" >&2
    cp "$backup" "$CONF"
    exit 1
fi
