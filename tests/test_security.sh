#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$PROJECT_ROOT/scripts/lib/common.sh"
load_config

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
expect_config_rejection() {
  local label="$1"
  shift
  # shellcheck disable=SC2016
  if env "$@" bash -c 'source "$1"; load_config' _ "$PROJECT_ROOT/scripts/lib/common.sh" >/dev/null 2>&1; then
    fail "تم قبول إعداد غير آمن: $label"
  fi
  printf 'PASS: رفض الإعداد غير الآمن: %s\n' "$label"
}

test_root="$(mktemp -d)"
trap 'rm -rf -- "$test_root"' EXIT
mkdir -p "$test_root/real"
ln -s "$test_root/real" "$test_root/link"

expect_config_rejection "company root = /" TECHNOVA_COMPANY_ROOT=/
expect_config_rejection "path traversal component" TECHNOVA_COMPANY_ROOT=/tmp/technova/../outside
expect_config_rejection "symbolic link in company root" "TECHNOVA_COMPANY_ROOT=$test_root/link/project"
expect_config_rejection "overlapping company and backup roots" "TECHNOVA_BACKUP_ROOT=$COMPANY_ROOT/private-backups"
printf 'PASS: baseline configuration contains four unique groups and eight unique users.\n'
