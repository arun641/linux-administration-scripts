#!/usr/bin/env bash
#
# add_user.sh — create a user, optionally grant sudo and install an SSH key.
#
#   add_user.sh <username> [--sudo] [--key "ssh-ed25519 AAAA..."]
#
set -euo pipefail

[[ $EUID -ne 0 ]] && { echo "run as root" >&2; exit 1; }
[[ $# -lt 1 ]] && { echo "Usage: $0 <username> [--sudo] [--key \"<pubkey>\"]" >&2; exit 1; }

USER_NAME="$1"; shift
GRANT_SUDO=0
PUBKEY=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --sudo) GRANT_SUDO=1; shift ;;
        --key)  PUBKEY="$2"; shift 2 ;;
        *) echo "unknown arg: $1" >&2; exit 1 ;;
    esac
done

if id "$USER_NAME" >/dev/null 2>&1; then
    echo "user $USER_NAME already exists"
else
    adduser --disabled-password --gecos "" "$USER_NAME"
    echo "created user $USER_NAME"
fi

if (( GRANT_SUDO )); then
    usermod -aG sudo "$USER_NAME" 2>/dev/null || usermod -aG wheel "$USER_NAME"
    echo "granted sudo to $USER_NAME"
fi

if [[ -n "$PUBKEY" ]]; then
    home="/home/${USER_NAME}"
    install -d -m 700 -o "$USER_NAME" -g "$USER_NAME" "${home}/.ssh"
    echo "$PUBKEY" >> "${home}/.ssh/authorized_keys"
    chmod 600 "${home}/.ssh/authorized_keys"
    chown "$USER_NAME":"$USER_NAME" "${home}/.ssh/authorized_keys"
    echo "installed SSH key for $USER_NAME"
fi

echo "done."
