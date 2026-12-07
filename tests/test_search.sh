#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEMP_ROOT"' EXIT
export TECHNOVA_COMPANY_ROOT="$TEMP_ROOT/company"
mkdir -p "$TECHNOVA_COMPANY_ROOT/it" "$TECHNOVA_COMPANY_ROOT/hr"
printf 'inventory record\nswitch maintenance\n' > "$TECHNOVA_COMPANY_ROOT/it/inventory.txt"
printf 'asset,serial\nLaptop,IT-001\n' > "$TECHNOVA_COMPANY_ROOT/it/assets.csv"
printf 'employee onboarding policy\n' > "$TECHNOVA_COMPANY_ROOT/hr/policy.txt"
file_output="$(bash "$PROJECT_ROOT/scripts/modules/05_search.sh" files it inventory)"
grep -Fq 'inventory.txt' <<< "$file_output"
extension_output="$(bash "$PROJECT_ROOT/scripts/modules/05_search.sh" files it .csv)"
grep -Fq 'assets.csv' <<< "$extension_output"
text_output="$(bash "$PROJECT_ROOT/scripts/modules/05_search.sh" text it maintenance)"
grep -Fq 'switch maintenance' <<< "$text_output"
if bash "$PROJECT_ROOT/scripts/modules/05_search.sh" files it missing >/dev/null 2>&1; then
  printf 'FAIL: a missing filename search unexpectedly returned success.\n' >&2; exit 1
fi
if bash "$PROJECT_ROOT/scripts/modules/05_search.sh" files sales inventory >/dev/null 2>&1; then
  printf 'FAIL: an unapproved department was accepted.\n' >&2; exit 1
fi
printf 'PASS: filename and extension search, literal content search, no-match behavior and department validation.\n'
