#!/usr/bin/env bash

COMMON_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd -- "$COMMON_DIR/../.." && pwd)"

log() {
  local level="$1"
  shift
  printf '%s [%s] %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$level" "$*"
}

die() {
  log ERROR "$*"
  exit 1
}

require_root() {
  [[ "$EUID" -eq 0 ]] || die "العملية دي محتاجة صلاحيات مسؤول النظام. استخدم Ubuntu VM مخصصة."
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "الأداة المطلوبة مش موجودة: $1"
}

validate_absolute_path_setting() {
  local name="$1" value="$2" component
  local -a path_parts=()
  [[ "$value" == /* && "$value" != "/" && "$value" != */ ]] ||
    die "قيمة $name لازم تكون مسارًا مطلقًا ومحددًا، ومينفعش تكون /."
  [[ "$value" != *$'\n'* && "$value" != *$'\r'* ]] || die "قيمة $name فيها محارف سطر غير مسموحة."
  [[ "$value" =~ ^(/[A-Za-z0-9._-]+)+$ ]] ||
    die "قيمة $name فيها محارف أو مكونات مسار غير مدعومة: $value"
  IFS='/' read -r -a path_parts <<< "$value"
  for component in "${path_parts[@]}"; do
    [[ "$component" != "." && "$component" != ".." ]] || die "قيمة $name تحتوي على . أو ..: $value"
  done
}

assert_no_symlink_components() {
  local path="$1" current="/" component
  local -a parts=()
  [[ "$path" == /* ]] || die "المسار لازم يكون مطلقًا: $path"
  IFS='/' read -r -a parts <<< "$path"
  for component in "${parts[@]}"; do
    [[ -n "$component" ]] || continue
    current="${current%/}/$component"
    [[ ! -L "$current" ]] || die "المسار مرفوض لأنه يحتوي على Symbolic Link: $current"
  done
}

paths_are_disjoint() {
  local left_name="$1" left="$2" right_name="$3" right="$4"
  [[ "$left" != "$right" && "$left" != "$right/"* && "$right" != "$left/"* ]] ||
    die "المساران $left_name و$right_name متداخلان بشكل غير آمن: $left / $right"
}

load_config() {
  local config_path="${TECHNOVA_CONFIG:-$PROJECT_ROOT/config/company.conf}"
  local dept username user_count=0 component
  local -a department_users path_names=(COMPANY_ROOT BACKUP_ROOT RESTORE_ROOT LOG_ROOT HOME_ROOT)
  local -A seen_users=() seen_departments=()

  [[ -f "$config_path" && -r "$config_path" && ! -L "$config_path" ]] ||
    die "ملف الإعدادات غير موجود أو غير آمن: $config_path"
  # ملف الإعدادات جزء موثوق من المشروع لأنه Bash source، وماينفعش يتاخد من مصدر غير موثوق.
  # shellcheck source=../../config/company.conf
  source "$config_path"

  : "${COMPANY_NAME:?}" "${COMPANY_ROOT:?}" "${BACKUP_ROOT:?}" "${RESTORE_ROOT:?}" "${LOG_ROOT:?}" "${HOME_ROOT:?}"
  [[ "$COMPANY_NAME" == "TechNova Solutions" ]] || die "اسم الشركة غير مطابق للإعداد المعتمد."
  [[ "$LOGIN_SHELL" == "/bin/bash" && -x "$LOGIN_SHELL" ]] || die "الـLogin Shell المعتمد لازم يكون /bin/bash وموجودًا."
  [[ "$BACKUP_PREFIX" == "technova" ]] || die "بادئة النسخ الاحتياطي غير مطابقة."

  for component in "${path_names[@]}"; do
    validate_absolute_path_setting "$component" "${!component}"
    assert_no_symlink_components "${!component}"
  done
  paths_are_disjoint COMPANY_ROOT "$COMPANY_ROOT" BACKUP_ROOT "$BACKUP_ROOT"
  paths_are_disjoint COMPANY_ROOT "$COMPANY_ROOT" RESTORE_ROOT "$RESTORE_ROOT"
  paths_are_disjoint COMPANY_ROOT "$COMPANY_ROOT" LOG_ROOT "$LOG_ROOT"
  paths_are_disjoint COMPANY_ROOT "$COMPANY_ROOT" HOME_ROOT "$HOME_ROOT"
  paths_are_disjoint BACKUP_ROOT "$BACKUP_ROOT" RESTORE_ROOT "$RESTORE_ROOT"
  paths_are_disjoint BACKUP_ROOT "$BACKUP_ROOT" LOG_ROOT "$LOG_ROOT"
  paths_are_disjoint BACKUP_ROOT "$BACKUP_ROOT" HOME_ROOT "$HOME_ROOT"
  paths_are_disjoint RESTORE_ROOT "$RESTORE_ROOT" LOG_ROOT "$LOG_ROOT"
  paths_are_disjoint RESTORE_ROOT "$RESTORE_ROOT" HOME_ROOT "$HOME_ROOT"
  paths_are_disjoint LOG_ROOT "$LOG_ROOT" HOME_ROOT "$HOME_ROOT"

  [[ "${#DEPARTMENTS[@]}" -eq 4 && "${DEPARTMENTS[*]}" == "it hr finance marketing" ]] ||
    die "المجموعات المعتمدة لازم تكون it وhr وfinance وmarketing فقط وبالترتيب المحدد."
  for dept in "${DEPARTMENTS[@]}"; do
    [[ "$dept" =~ ^[a-z][a-z0-9_-]*$ ]] || die "اسم مجموعة غير صالح: $dept"
    [[ -z "${seen_departments[$dept]:-}" ]] || die "اسم مجموعة مكرر: $dept"
    seen_departments[$dept]=1
    [[ -n "${DEPARTMENT_USERS[$dept]:-}" ]] || die "مفيش مستخدمين للقسم $dept."
    read -r -a department_users <<< "${DEPARTMENT_USERS[$dept]}"
    [[ "${#department_users[@]}" -eq 2 ]] || die "لازم يكون فيه مستخدمين بالضبط للقسم $dept."
    for username in "${department_users[@]}"; do
      [[ "$username" =~ ^[a-z_][a-z0-9_-]*$ ]] || die "اسم مستخدم غير صالح: $username"
      [[ -n "${USER_FULL_NAMES[$username]:-}" ]] || die "الاسم العربي مش معرف للحساب $username."
      [[ -z "${seen_users[$username]:-}" ]] || die "اسم المستخدم مكرر: $username."
      seen_users[$username]="$dept"
      user_count=$((user_count + 1))
    done
  done
  [[ "$user_count" -eq 8 && "${#USER_FULL_NAMES[@]}" -eq 8 ]] || die "إجمالي الحسابات وأسمائها لازم يكون ثمانية."
  for username in "${!USER_FULL_NAMES[@]}"; do
    [[ -n "${seen_users[$username]:-}" ]] || die "فيه اسم معرف من غير قسم: $username"
  done
}

require_ubuntu_target() {
  [[ -r /etc/os-release ]] || die "مش قادر أتحقق من نظام التشغيل."
  # shellcheck source=/dev/null
  source /etc/os-release
  [[ "${ID:-}" == "ubuntu" && "${VERSION_ID:-}" == "26.04" ]] ||
    die "بيئة التشغيل المطلوبة Ubuntu 26.04 LTS. النظام الحالي: ${PRETTY_NAME:-unknown}."
  [[ "$(uname -m)" == "x86_64" ]] || die "المعمارية المطلوبة AMD64/x86_64. الحالية: $(uname -m)."
}

require_safe_department() {
  local requested="$1" dept
  for dept in "${DEPARTMENTS[@]}"; do
    [[ "$requested" == "$dept" ]] && return 0
  done
  die "اسم القسم غير معتمد: $requested"
}
