#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEMP_ROOT"' EXIT
export TECHNOVA_COMPANY_ROOT="$TEMP_ROOT/company"
mkdir -p "$TECHNOVA_COMPANY_ROOT/it/assets" "$TECHNOVA_COMPANY_ROOT/hr/records"
printf 'inventory record\nswitch maintenance\n' > "$TECHNOVA_COMPANY_ROOT/it/assets/inventory.txt"
printf 'asset,serial\nLaptop,IT-001\n' > "$TECHNOVA_COMPANY_ROOT/it/assets/assets.csv"
printf 'employee onboarding policy\n' > "$TECHNOVA_COMPANY_ROOT/hr/policy.txt"
ln -s "$TECHNOVA_COMPANY_ROOT/hr/policy.txt" "$TECHNOVA_COMPANY_ROOT/it/assets/policy-link.txt"

file_output="$(bash "$PROJECT_ROOT/scripts/modules/05_search.sh" files it inventory)"
grep -Fq 'inventory.txt' <<< "$file_output"

extension_output="$(bash "$PROJECT_ROOT/scripts/modules/05_search.sh" extension it .csv)"
grep -Fq 'assets.csv' <<< "$extension_output"

text_output="$(bash "$PROJECT_ROOT/scripts/modules/05_search.sh" text it maintenance)"
grep -Fq 'switch maintenance' <<< "$text_output"

missing_output="$(bash "$PROJECT_ROOT/scripts/modules/05_search.sh" missing hr records/missing.csv)"
grep -Fq 'MISSING:' <<< "$missing_output"

for unsafe_path in "../etc/passwd" "/etc/passwd" "records/../policy.txt" "records/./missing.csv" "records//missing.csv" "assets/policy-link.txt"; do
  if bash "$PROJECT_ROOT/scripts/modules/05_search.sh" missing it "$unsafe_path" >/dev/null 2>&1; then
    printf 'FAIL: unsafe or linked path was accepted: %s\n' "$unsafe_path" >&2
    exit 1
  fi
done

if bash "$PROJECT_ROOT/scripts/modules/05_search.sh" missing hr policy.txt >/dev/null 2>&1; then
  printf 'FAIL: an existing file was reported as missing.\n' >&2
  exit 1
fi
if bash "$PROJECT_ROOT/scripts/modules/05_search.sh" files it not-present >/dev/null 2>&1; then
  printf 'FAIL: a missing filename search unexpectedly returned success.\n' >&2
  exit 1
fi
if bash "$PROJECT_ROOT/scripts/modules/05_search.sh" extension it invalid/ext >/dev/null 2>&1; then
  printf 'FAIL: an invalid extension was accepted.\n' >&2
  exit 1
fi
if bash "$PROJECT_ROOT/scripts/modules/05_search.sh" extension it no-such-extension >/dev/null 2>&1; then
  printf 'FAIL: a missing extension unexpectedly returned success.\n' >&2
  exit 1
fi
if bash "$PROJECT_ROOT/scripts/modules/05_search.sh" files sales inventory >/dev/null 2>&1; then
  printf 'FAIL: an unapproved department was accepted.\n' >&2
  exit 1
fi

printf 'PASS: filename/extension/content search, missing-path detection, no-match behavior, traversal/symlink rejection and department validation.\n'
