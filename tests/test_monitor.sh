#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
output="$(bash "$PROJECT_ROOT/scripts/system_monitor.sh")"
for expected in \
  "TechNova Solutions — System Monitoring" \
  "CPU utilization (one-second sample):" \
  "[MEMORY]" \
  "[FILESYSTEMS]" \
  "[TOP PROCESSES BY CPU]" \
  "Monitoring report completed."
do
  grep -Fq "$expected" <<< "$output" || {
    printf 'FAIL: monitoring output missing: %s\n' "$expected" >&2
    exit 1
  }
done
printf 'PASS: live system monitoring output includes CPU, memory, filesystems and processes.\n'
