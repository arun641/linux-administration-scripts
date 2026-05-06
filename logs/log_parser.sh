#!/usr/bin/env bash
#
# log_parser.sh — summarise interesting events from system logs.
# Focuses on authentication failures and service errors.
#
#   log_parser.sh [--auth] [--errors] [--top N]
#
set -uo pipefail

TOP=10
DO_AUTH=0
DO_ERR=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        --auth)   DO_AUTH=1; shift ;;
        --errors) DO_ERR=1; shift ;;
        --top)    TOP="$2"; shift 2 ;;
        -h|--help) echo "Usage: $0 [--auth] [--errors] [--top N]"; exit 0 ;;
        *) echo "unknown arg: $1" >&2; exit 1 ;;
    esac
done
# default: do both
(( DO_AUTH == 0 && DO_ERR == 0 )) && { DO_AUTH=1; DO_ERR=1; }

use_journal() { command -v journalctl >/dev/null; }

if (( DO_AUTH )); then
    echo "=== Top $TOP source IPs for FAILED SSH logins ==="
    { use_journal && journalctl -u ssh -u sshd --no-pager 2>/dev/null \
        || cat /var/log/auth.log 2>/dev/null; } \
      | grep -i "failed password" \
      | grep -oE 'from [0-9.]+' | awk '{print $2}' \
      | sort | uniq -c | sort -rn | head -n "$TOP" \
      || echo "(no failed logins found / need root)"
fi

if (( DO_ERR )); then
    echo; echo "=== Recent service ERRORS (last $TOP) ==="
    if use_journal; then
        journalctl -p err -b --no-pager 2>/dev/null | tail -n "$TOP" || echo "(need root)"
    else
        grep -iE 'error|fail|critical' /var/log/syslog 2>/dev/null | tail -n "$TOP" \
            || echo "(need root)"
    fi
fi
