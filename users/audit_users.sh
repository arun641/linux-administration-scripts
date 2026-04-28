#!/usr/bin/env bash
#
# audit_users.sh — quick security audit of local accounts.
# Reports: sudo/wheel members, accounts with empty passwords, UID 0 accounts,
# and users who have never logged in.
#
set -euo pipefail

echo "=== User audit on $(hostname) @ $(date '+%Y-%m-%d %H:%M') ==="

echo; echo "--- Accounts with sudo/wheel privileges ---"
getent group sudo wheel 2>/dev/null | awk -F: '{print $1": "$4}'

echo; echo "--- UID 0 accounts (should only be root) ---"
awk -F: '$3 == 0 {print $1}' /etc/passwd

echo; echo "--- Accounts with an EMPTY password (risk) ---"
if [[ -r /etc/shadow ]]; then
    awk -F: '($2 == "" ) {print $1}' /etc/shadow || echo "(none)"
else
    echo "(need root to read /etc/shadow)"
fi

echo; echo "--- Human accounts (UID >= 1000) and last login ---"
awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' /etc/passwd | while read -r u; do
    last_login=$(lastlog -u "$u" 2>/dev/null | tail -1 | awk '{ $1=""; print $0}')
    printf '  %-16s %s\n' "$u" "${last_login:-unknown}"
done

echo; echo "=== audit complete ==="
