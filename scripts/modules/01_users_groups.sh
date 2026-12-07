#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"
load_config
require_root
require_ubuntu_target
for cmd in getent groupadd useradd id install chmod passwd cut stat; do require_command "$cmd"; done

ensure_group() {
  local group="$1" entry
  entry="$(getent group "$group" || true)"
  if [[ -n "$entry" ]]; then
    [[ "${entry%%:*}" == "$group" ]] || die "تعارض في بيانات المجموعة: $group"
    local group_members="${entry##*:}"
    [[ -z "$group_members" ]] ||
      die "المجموعة $group فيها أعضاء إضافيين غير معتمدين: $group_members. راجع العضويات يدويًا قبل المتابعة."
    log INFO "المجموعة موجودة بالفعل ومن غير أعضاء إضافيين: $group"
  else
    groupadd -- "$group"
    getent group "$group" >/dev/null || die "تعذر التحقق من إنشاء المجموعة: $group"
    log INFO "تم إنشاء المجموعة: $group"
  fi
}

ensure_user() {
  local username="$1" department="$2"
  local expected_home="$HOME_ROOT/$username" entry current_home current_gid current_shell current_owner current_group current_mode
  local -a memberships=()

  assert_no_symlink_components "$HOME_ROOT"
  assert_no_symlink_components "$expected_home"
  entry="$(getent passwd "$username" || true)"

  if [[ -z "$entry" ]]; then
    [[ ! -e "$expected_home" && ! -L "$expected_home" ]] ||
      die "فيه مسار Home موجود قبل إنشاء الحساب $username؛ مش هانتبناه أو نغيّر ملكيته تلقائيًا: $expected_home"
    useradd --create-home --home-dir "$expected_home" --shell "$LOGIN_SHELL" \
      --gid "$department" --comment "${USER_FULL_NAMES[$username]}" -- "$username"
    passwd -l "$username" >/dev/null
    log INFO "اتعمل الحساب $username واتقفل بكلمة مرور لحد ما مسؤول النظام يحدد كلمة مرور منفصلة وآمنة."
  else
    current_home="$(cut -d: -f6 <<< "$entry")"
    current_gid="$(id -gn "$username")"
    current_shell="$(cut -d: -f7 <<< "$entry")"
    [[ "$current_home" == "$expected_home" ]] || die "الحساب $username موجود لكن Home Directory مختلف ($current_home). مش هاننقل بياناته تلقائيًا."
    [[ "$current_gid" == "$department" ]] || die "الحساب $username موجود بـPrimary Group مختلفة ($current_gid). راجع التعارض يدويًا بدل تغييرها آليًا."
    [[ "$current_shell" == "$LOGIN_SHELL" ]] || die "الحساب $username موجود بـShell مختلفة ($current_shell). راجع التعارض يدويًا."
    log INFO "اتراجعت بيانات الحساب الموجود من غير تغيير إعداداته: $username"
  fi

  entry="$(getent passwd "$username")"
  current_home="$(cut -d: -f6 <<< "$entry")"
  current_gid="$(id -gn "$username")"
  current_shell="$(cut -d: -f7 <<< "$entry")"
  [[ "$current_home" == "$expected_home" && "$current_gid" == "$department" && "$current_shell" == "$LOGIN_SHELL" ]] ||
    die "فشل التحقق النهائي من بيانات الحساب $username."

  read -r -a memberships <<< "$(id -nG "$username")"
  for current_group in "${memberships[@]}"; do
    [[ "$current_group" == "$department" ]] ||
      die "الحساب $username عضو في مجموعة إضافية غير معتمدة ($current_group). مش هنشيلها أو نحتفظ بيها تلقائيًا؛ راجعها يدويًا، خصوصًا sudo/adm/wheel."
  done

  assert_no_symlink_components "$expected_home"
  [[ -d "$expected_home" && ! -L "$expected_home" ]] || die "Home Directory مش مجلدًا عاديًا: $expected_home"
  current_owner="$(stat -c '%U' -- "$expected_home")"
  current_group="$(stat -c '%G' -- "$expected_home")"
  current_mode="$(stat -c '%a' -- "$expected_home")"
  [[ "$current_owner" == "$username" && "$current_group" == "$department" ]] ||
    die "ملكية Home Directory غير متوقعة للحساب $username: $current_owner:$current_group"
  if [[ "$current_mode" != "700" ]]; then
    chmod 0700 -- "$expected_home"
    log WARN "اتضبطت صلاحية Home Directory إلى 0700 للحساب $username."
  fi
}

for department in "${DEPARTMENTS[@]}"; do ensure_group "$department"; done
for department in "${DEPARTMENTS[@]}"; do
  read -r -a department_users <<< "${DEPARTMENT_USERS[$department]}"
  for username in "${department_users[@]}"; do ensure_user "$username" "$department"; done
done
log INFO "اكتملت مراجعة المستخدمين والمجموعات، من غير منح صلاحيات إدارية أو تعديل عضويات إضافية تلقائيًا."
