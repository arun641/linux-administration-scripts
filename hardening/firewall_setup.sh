#!/usr/bin/env bash
#
# firewall_setup.sh — baseline firewall rules using UFW (Debian) or firewalld (RHEL).
# Default policy: deny incoming, allow outgoing, always allow SSH.
#
set -euo pipefail

[[ $EUID -ne 0 ]] && { echo "run as root" >&2; exit 1; }

WEB=0
while [[ $# -gt 0 ]]; do
    case "$1" in
        --web) WEB=1; shift ;;
        -h|--help) echo "Usage: $0 [--web]  (--web also opens 80/443)"; exit 0 ;;
        *) echo "unknown arg: $1" >&2; exit 1 ;;
    esac
done

if command -v ufw >/dev/null; then
    ufw --force reset
    ufw default deny incoming
    ufw default allow outgoing
    ufw allow OpenSSH
    (( WEB )) && { ufw allow 80/tcp; ufw allow 443/tcp; }
    ufw --force enable
    ufw status verbose
elif command -v firewall-cmd >/dev/null; then
    firewall-cmd --set-default-zone=public
    firewall-cmd --permanent --add-service=ssh
    (( WEB )) && { firewall-cmd --permanent --add-service=http; firewall-cmd --permanent --add-service=https; }
    firewall-cmd --reload
    firewall-cmd --list-all
else
    echo "no supported firewall (ufw/firewalld) found" >&2
    exit 1
fi
