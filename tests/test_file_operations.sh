#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
test_root="$(mktemp -d)"
trap 'rm -rf -- "$test_root"' EXIT
output="$(TMPDIR="$test_root" bash "$PROJECT_ROOT/scripts/modules/06_file_operations.sh" demo)"
for expected in \
  "PASS: إنشاء ملف تجريبي." \
  "PASS: نسخ الملف ومقارنة المحتوى." \
  "PASS: نقل الملف." \
  "PASS: إعادة تسمية الملف." \
  "PASS: حذف الملف التجريبي."
do
  grep -Fq "$expected" <<< "$output" || {
    printf 'FAIL: missing expected operation result: %s\n' "$expected" >&2
    exit 1
  }
done
[[ -z "$(find "$test_root" -mindepth 1 -maxdepth 1 -print -quit)" ]] || {
  printf 'FAIL: temporary workspace was not cleaned up.\n' >&2
  exit 1
}
printf 'PASS: create, copy, move, rename, delete and workspace cleanup.\n'
