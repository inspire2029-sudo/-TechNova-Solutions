#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
output="$(bash "$PROJECT_ROOT/scripts/technova.sh" --help)"
grep -Fq "TechNova Solutions — command interface" <<< "$output"
grep -Fq "Ubuntu Server 26.04.1 LTS (AMD64)" <<< "$output"
printf 'PASS: unified CLI help is available without running administrative operations.\n'
