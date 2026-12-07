#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"
load_config
require_command find
require_command grep
usage() {
  cat <<'USAGE'
Usage:
  bash scripts/modules/05_search.sh files DEPARTMENT NAME_FRAGMENT
  bash scripts/modules/05_search.sh text DEPARTMENT LITERAL_TEXT
USAGE
}
[[ "$#" -ge 3 ]] || { usage; exit 2; }
action="$1"
department="$2"
shift 2
require_safe_department "$department"
department_path="$COMPANY_ROOT/$department"
assert_no_symlink_components "$department_path"
[[ -d "$department_path" && ! -L "$department_path" ]] || die "مجلد القسم مش موجود أو غير آمن: $department_path"
case "$action" in
  files)
    fragment="$*"
    [[ -n "$fragment" ]] || die "اكتب جزء من اسم الملف."
    matches="$(find "$department_path" -xdev -type f -iname "*$fragment*" -print)"
    if [[ -z "$matches" ]]; then log WARN "مفيش ملفات مطابقة داخل القسم $department."; exit 1; fi
    printf '%s\n' "$matches"
    ;;
  text)
    pattern="$*"
    [[ -n "$pattern" ]] || die "اكتب النص المطلوب البحث عنه."
    grep --recursive --line-number --ignore-case --fixed-strings --binary-files=without-match -- "$pattern" "$department_path"
    ;;
  *) usage; exit 2 ;;
esac
