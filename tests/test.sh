#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
bash -n collector.sh
bash -n reports.sh

# Give the tests their own home, including a space to exercise path quoting.
tmp=$(mktemp -d)
export HOME="$tmp/test home"
dir="$HOME/system-collector/reports"
cleanup() {
    rm -f -- "$dir"/report_*.txt
    rmdir -- "$dir" "$HOME/system-collector" "$HOME" "$tmp" 2>/dev/null || true
}
trap cleanup EXIT

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

if bash reports.sh latest 2>/dev/null; then fail 'Expected no reports'; fi
first=$(bash collector.sh)
first=${first#Saved: }
[[ -f $first && $first == "$dir"/report_*.txt ]] || fail 'Unexpected report path'
[[ $(stat -c %a "$dir") == 700 ]] || fail 'Directory permissions'
[[ $(stat -c %a "$first") == 600 ]] || fail 'Report permissions'
[[ $(grep -c '^\[' "$first") == 9 ]] || fail 'Expected nine sections'
[[ $(grep -A1 '^\[Kernel\]$' "$first" | tail -1) == "$(uname -r)" ]] || fail 'Kernel'
[[ $(tail -1 "$first") == 'End of report' ]] || fail 'Incomplete snapshot'
if grep -q 'CHECK FAILED' "$first"; then fail 'A real check failed'; fi
if bash reports.sh compare 2>/dev/null; then fail 'Expected only one report'; fi
echo 'PASS: Nine live checks, report format and private permissions'

# Simulate an unavailable command in a child shell only.
ip() { echo 'Simulated ip error' >&2; return 1; }
export -f ip
status=0
second=$(bash collector.sh 2>/dev/null) || status=$?
second=${second#Saved: }
[[ $status == 1 && -f $second && $first != "$second" && -f $first ]] || fail 'Failed run'
grep -qx 'Simulated ip error' "$second" || fail 'Missing command error'
grep -qx 'CHECK FAILED: ip -brief address' "$second" || fail 'Missing failure label'
grep -qx '\[Established TCP\]' "$second" || fail 'Stopped after a failed check'
[[ $(tail -1 "$second") == 'End of report' ]] || fail 'Incomplete second report'
echo 'PASS: Separate reports and recovery after a simulated failure'

[[ $(bash reports.sh latest) == "$(cat "$second")" ]] || fail 'Latest report'
changes=$(bash reports.sh compare) || fail 'Comparison exit status'
grep -q '^+CHECK FAILED: ip ' <<< "$changes" || fail 'Comparison order'
echo 'PASS: Report display and comparison'
