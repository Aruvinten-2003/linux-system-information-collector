#!/bin/bash
set -eu
umask 077
export LC_ALL=C
export PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin

# Store snapshots on the Linux filesystem, even when VS Code runs on Windows.
dir="${HOME:?Set HOME to your Linux home directory}/system-collector/reports"
mkdir -p "$dir"
chmod 700 "$dir"
stamp=$(date +%Y-%m-%d_%H-%M-%S)
file=$(mktemp "$dir/report_${stamp}_XXXXXX.txt")
status=0

# The first argument is the heading. The rest are the command and its arguments.
section() {
    printf '\n[%s]\n' "$1"
    shift
    if ! "$@"; then
        printf 'CHECK FAILED: %s\n' "$*"
        status=1
    fi
}

# Preserve errors next to their checks and keep going after individual failures.
{
    printf 'Linux snapshot | %s\n' "$(date -Is)"
    section "User" whoami
    section "Operating system" grep '^PRETTY_NAME=' /etc/os-release
    section "Kernel" uname -r
    section "Local addresses" ip -brief address
    section "CPU sample" vmstat 1 2
    section "Memory" free -h
    section "Root disk" df -h /
    section "Login sessions" who
    section "Established TCP" ss -tn state established
    printf '\nEnd of report\n'
} > "$file" 2>&1

printf 'Saved: %s\n' "$file"
if (( status )); then
    printf 'Review CHECK FAILED in the report.\n' >&2
fi
exit "$status"
