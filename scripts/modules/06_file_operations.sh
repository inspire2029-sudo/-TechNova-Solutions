#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"
load_config
for cmd in mktemp cp mv rm cmp chmod; do require_command "$cmd"; done
usage() {
  cat <<'USAGE'
Usage:
  bash scripts/modules/06_file_operations.sh demo

Runs create, copy, move, rename and delete operations inside an isolated
temporary workspace. The workspace is removed automatically on exit.
USAGE
}
cleanup_workspace() {
  local root="${TMPDIR:-/tmp}"
  if [[ -n "${workspace:-}" && "$workspace" == "$root"/technova-fileops.* && -d "$workspace" && ! -L "$workspace" ]]; then
    rm -rf --one-file-system -- "$workspace"
  fi
}
run_demo() {
  local root="${TMPDIR:-/tmp}"
  [[ ! -L "$root" && -d "$root" ]] || die "مساحة الملفات المؤقتة غير آمنة: $root"
  workspace="$(mktemp -d "$root/technova-fileops.XXXXXX")"
  chmod 0700 -- "$workspace"
  trap cleanup_workspace EXIT
  local source_file="$workspace/source.txt"
  local copy_file="$workspace/copy.txt"
  local moved_file="$workspace/moved.txt"
  local renamed_file="$workspace/renamed.txt"

  printf 'TechNova file operations test record\n' > "$source_file"
  [[ -f "$source_file" && ! -L "$source_file" ]] || die "فشل إنشاء ملف الاختبار."
  log INFO "PASS: إنشاء ملف تجريبي."
  cp -- "$source_file" "$copy_file"
  cmp -s "$source_file" "$copy_file" || die "محتوى النسخة مختلف عن الأصل."
  log INFO "PASS: نسخ الملف ومقارنة المحتوى."
  mv -- "$copy_file" "$moved_file"
  [[ -f "$moved_file" && ! -e "$copy_file" ]] || die "فشل نقل الملف."
  log INFO "PASS: نقل الملف."
  mv -- "$moved_file" "$renamed_file"
  [[ -f "$renamed_file" && ! -e "$moved_file" ]] || die "فشل إعادة تسمية الملف."
  log INFO "PASS: إعادة تسمية الملف."
  rm -- "$renamed_file"
  [[ ! -e "$renamed_file" ]] || die "فشل حذف الملف التجريبي."
  log INFO "PASS: حذف الملف التجريبي."
  log INFO "اكتمل سيناريو عمليات الملفات، وتم تنظيف مساحة الاختبار تلقائيًا."
}
case "${1:-}" in
  demo) [[ "$#" -eq 1 ]] || { usage; exit 2; }; run_demo ;;
  -h|--help) usage ;;
  *) usage; exit 2 ;;
esac
