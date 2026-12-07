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
  bash scripts/modules/05_search.sh extension DEPARTMENT EXTENSION
  bash scripts/modules/05_search.sh text DEPARTMENT LITERAL_TEXT
  bash scripts/modules/05_search.sh missing DEPARTMENT RELATIVE_PATH
USAGE
}

validate_relative_path() {
  local relative_path="$1" current component
  local -a components=()
  [[ -n "$relative_path" && "$relative_path" != /* && "$relative_path" != *$'\n'* ]] ||
    die "المسار المطلوب لازم يكون Relative Path صالح."
  case "/$relative_path/" in
    */../*|*/./*|*//*|*/..|*/.)
      die "المسار النسبي يحتوي على مكونات غير آمنة: $relative_path"
      ;;
  esac

  current="$department_path"
  IFS=/ read -r -a components <<< "$relative_path"
  for component in "${components[@]}"; do
    [[ -n "$component" && "$component" != "." && "$component" != ".." ]] ||
      die "المسار يحتوي على جزء فارغ أو غير مسموح."
    current="$current/$component"
    [[ ! -L "$current" ]] || die "المسار بيمر من خلال Symbolic Link غير مسموح: $current"
  done
  resolved_path="$current"
}

[[ "$#" -ge 3 ]] || { usage; exit 2; }
action="$1"
department="$2"
shift 2
require_safe_department "$department"
department_path="$COMPANY_ROOT/$department"
assert_no_symlink_components "$department_path"
[[ -d "$department_path" && ! -L "$department_path" ]] ||
  die "مجلد القسم مش موجود أو غير آمن: $department_path"

case "$action" in
  files)
    fragment="$*"
    [[ -n "$fragment" ]] || die "اكتب جزء من اسم الملف."
    matches="$(find "$department_path" -xdev -type f -iname "*$fragment*" -print)"
    if [[ -z "$matches" ]]; then
      log WARN "مفيش ملفات مطابقة داخل القسم $department."
      exit 1
    fi
    printf '%s\n' "$matches"
    ;;
  extension)
    [[ "$#" -eq 1 ]] || die "اكتب امتدادًا واحدًا فقط."
    extension="$1"
extension="${extension#.}"
    [[ "$extension" =~ ^[A-Za-z0-9][A-Za-z0-9._+-]*$ ]] ||
      die "اكتب امتدادًا صالحًا، زي csv أو .csv."
    matches="$(find "$department_path" -xdev -type f -iname "*.$extension" -print)"
    if [[ -z "$matches" ]]; then
      log WARN "مفيش ملفات بالامتداد .$extension داخل القسم $department."
      exit 1
    fi
    printf '%s\n' "$matches"
    ;;
  text)
    pattern="$*"
    [[ -n "$pattern" ]] || die "اكتب النص المطلوب البحث عنه."
    grep --recursive --line-number --ignore-case --fixed-strings \
      --binary-files=without-match -- "$pattern" "$department_path"
    ;;
  missing)
    [[ "$#" -eq 1 ]] || die "اكتب مسار الملف النسبي المطلوب التحقق من غيابه."
    validate_relative_path "$1"
    if [[ -e "$resolved_path" || -L "$resolved_path" ]]; then
      log WARN "العنصر موجود بالفعل ومش مفقود: $resolved_path"
      exit 1
    fi
    printf 'MISSING: %s\n' "$resolved_path"
    ;;
  *)
    usage
    exit 2
    ;;
esac
