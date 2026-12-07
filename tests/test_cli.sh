#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
output="$(bash "$PROJECT_ROOT/scripts/technova.sh" --help)"
grep -Fq "TechNova Solutions — command interface" <<< "$output"
grep -Fq "bash scripts/technova.sh setup" <<< "$output"
grep -Fq "bash scripts/technova.sh monitor" <<< "$output"
printf 'PASS: unified CLI help lists the setup and monitoring commands.\n'
