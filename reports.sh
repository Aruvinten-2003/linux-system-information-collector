#!/bin/bash
set -eu
export LC_ALL=C

case ${1:-} in
    latest|compare) ;;
    *) echo 'Usage: bash reports.sh latest|compare' >&2; exit 2 ;;
esac

dir="${HOME:?Set HOME to your Linux home directory}/system-collector/reports"
# Compare modification times so the random filename suffix never decides the order.
latest=
previous=
for file in "$dir"/report_*.txt; do
    [[ -f $file ]] || continue
    if [[ -z $latest || $file -nt $latest ]]; then
        previous=$latest
        latest=$file
    elif [[ -z $previous || $file -nt $previous ]]; then
        previous=$file
    fi
done

if [[ -z $latest ]]; then
    echo 'No reports yet. Run the collector first.' >&2
    exit 1
fi

if [[ $1 == latest ]]; then
    cat -- "$latest"
elif [[ -z $previous ]]; then
    echo 'Run the collector again to get two reports to compare.' >&2
    exit 1
else
    # diff returns 1 for differences and a higher code for errors.
    diff -u -- "$previous" "$latest" || [[ $? == 1 ]]
fi
