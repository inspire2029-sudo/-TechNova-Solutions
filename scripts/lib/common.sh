#!/usr/bin/env bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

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

load_config() {
  local config_path="${TECHNOVA_CONFIG:-$PROJECT_ROOT/config/company.conf}"
  local dept username user_count=0
  local -a department_users
  local -A seen_users=()

  [[ -f "$config_path" && -r "$config_path" ]] || die "ملف الإعدادات غير موجود: $config_path"
  # shellcheck source=../../config/company.conf
  source "$config_path"

  : "${COMPANY_NAME:?}"
  : "${COMPANY_ROOT:?}"
  : "${BACKUP_ROOT:?}"
  : "${RESTORE_ROOT:?}"
  : "${LOG_ROOT:?}"
  : "${HOME_ROOT:?}"

  [[ "$COMPANY_ROOT" != "/" && "$BACKUP_ROOT" != "/" && "$RESTORE_ROOT" != "/" ]] ||
    die "مسارات التشغيل الأساسية لا يمكن تكون جذر النظام."
  [[ "${#DEPARTMENTS[@]}" -eq 4 ]] || die "عدد الأقسام لازم يكون أربعة."
  [[ -x "$LOGIN_SHELL" ]] || die "الـLogin Shell غير موجود: $LOGIN_SHELL"

  for dept in "${DEPARTMENTS[@]}"; do
    [[ -n "${DEPARTMENT_USERS[$dept]:-}" ]] || die "مفيش مستخدمين للقسم $dept."
    read -r -a department_users <<< "${DEPARTMENT_USERS[$dept]}"
    [[ "${#department_users[@]}" -eq 2 ]] || die "لازم يكون فيه مستخدمين بالضبط للقسم $dept."
    for username in "${department_users[@]}"; do
      [[ "$username" =~ ^[a-z_][a-z0-9_-]*$ ]] || die "اسم مستخدم غير صالح: $username"
      [[ -n "${USER_FULL_NAMES[$username]:-}" ]] || die "الاسم العربي مش معرف للحساب $username."
      [[ -z "${seen_users[$username]:-}" ]] || die "اسم المستخدم مكرر: $username."
      seen_users[$username]=1
      user_count=$((user_count + 1))
    done
  done
  [[ "$user_count" -eq 8 ]] || die "إجمالي الحسابات لازم يكون ثمانية."
}

require_ubuntu_target() {
  [[ -r /etc/os-release ]] || die "مش قادر أتحقق من نظام التشغيل."
  # shellcheck source=/dev/null
  source /etc/os-release
  [[ "${ID:-}" == "ubuntu" && "${VERSION_ID:-}" == "26.04" ]] ||
    die "بيئة التشغيل المطلوبة Ubuntu 26.04 LTS. النظام الحالي: ${PRETTY_NAME:-unknown}."
}

require_safe_department() {
  local requested="$1"
  local dept
  for dept in "${DEPARTMENTS[@]}"; do
    [[ "$requested" == "$dept" ]] && return 0
  done
  die "اسم القسم غير معتمد: $requested"
}
