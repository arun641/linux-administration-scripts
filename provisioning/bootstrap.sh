#!/usr/bin/env bash
#
# bootstrap.sh — first-boot provisioning for a fresh server.
# Sets hostname + timezone, updates packages, installs base tools,
# and enables unattended security upgrades.
#
#   bootstrap.sh --hostname web01 --timezone Asia/Kolkata
#
set -euo pipefail

[[ $EUID -ne 0 ]] && { echo "run as root" >&2; exit 1; }

HOSTNAME_NEW=""
TZ_NEW="UTC"
BASE_PKGS=(vim curl wget htop git unzip net-tools ca-certificates)

while [[ $# -gt 0 ]]; do
    case "$1" in
        --hostname) HOSTNAME_NEW="$2"; shift 2 ;;
        --timezone) TZ_NEW="$2"; shift 2 ;;
        -h|--help) echo "Usage: $0 --hostname NAME --timezone ZONE"; exit 0 ;;
        *) echo "unknown arg: $1" >&2; exit 1 ;;
    esac
done

if [[ -n "$HOSTNAME_NEW" ]]; then
    hostnamectl set-hostname "$HOSTNAME_NEW"
    echo "hostname set to $HOSTNAME_NEW"
fi

timedatectl set-timezone "$TZ_NEW"
echo "timezone set to $TZ_NEW"

if command -v apt-get >/dev/null; then
    apt-get update -qq
    DEBIAN_FRONTEND=noninteractive apt-get -y upgrade
    apt-get -y install "${BASE_PKGS[@]}" unattended-upgrades
    dpkg-reconfigure -f noninteractive unattended-upgrades || true
elif command -v dnf >/dev/null; then
    dnf -y upgrade
    dnf -y install "${BASE_PKGS[@]}" dnf-automatic
    systemctl enable --now dnf-automatic.timer || true
fi

echo "bootstrap complete on $(hostname)."
