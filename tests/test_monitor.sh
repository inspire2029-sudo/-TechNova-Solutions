#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
output="$(bash "$PROJECT_ROOT/scripts/system_monitor.sh")"

for expected in \
    "TechNova Solutions — System Monitoring" \
    "CPU utilization (one-second sample):" \
    "[MEMORY]" \
    "[LOGGED-IN USERS AND SESSIONS]" \
    "[FILESYSTEMS]" \
    "[DEPARTMENT DIRECTORY USAGE]" \
    "[TOP PROCESSES BY CPU]" \
    "Monitoring report completed."
do
    grep -Fq "$expected" <<< "$output" || {
        printf 'FAIL: monitoring output missing: %s\n' "$expected" >&2
        exit 1
    }
done

if [[ -d /srv/technova && ! -L /srv/technova ]]; then
    if (( EUID == 0 )); then
        grep -Fq "[DIRECTORY BREAKDOWN]" <<< "$output" || {
            echo "FAIL: root monitoring output missing directory breakdown." >&2
            exit 1
        }
    else
        grep -Fq "Department directory usage requires root." <<< "$output" || {
            echo "FAIL: non-root monitoring did not explain the restriction." >&2
            exit 1
        }

        if grep -Fq "[DIRECTORY BREAKDOWN]" <<< "$output"; then
            echo "FAIL: non-root monitoring unexpectedly reported protected directory usage." >&2
            exit 1
        fi
    fi
fi

printf 'PASS: monitoring output includes system metrics, sessions, filesystem capacity, protected department usage behavior and process data.\n'
