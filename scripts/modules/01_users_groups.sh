#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"
load_config
require_root
require_ubuntu_target
for cmd in getent groupadd useradd usermod id install chown chmod passwd cut; do require_command "$cmd"; done

ensure_group() {
  local group="$1"
  if getent group "$group" >/dev/null; then log INFO "المجموعة موجودة بالفعل: $group"
  else groupadd -- "$group"; log INFO "تم إنشاء المجموعة: $group"; fi
}

ensure_user() {
  local username="$1" department="$2"
  local expected_home="$HOME_ROOT/$username" entry current_home current_group current_shell
  entry="$(getent passwd "$username" || true)"
  if [[ -z "$entry" ]]; then
    useradd --create-home --home-dir "$expected_home" --shell "$LOGIN_SHELL" --gid "$department" --comment "${USER_FULL_NAMES[$username]}" -- "$username"
    passwd -l "$username" >/dev/null
    log INFO "اتعمل الحساب $username واتقفل بكلمة مرور لحد ما مسؤول النظام يحدد كلمة مرور آمنة."
  else
    current_home="$(cut -d: -f6 <<< "$entry")"
    current_group="$(id -gn "$username")"
    current_shell="$(cut -d: -f7 <<< "$entry")"
    [[ "$current_home" == "$expected_home" ]] || die "الحساب $username موجود لكن Home Directory مختلف ($current_home). مش هاننقل بياناته تلقائيًا."
    if [[ "$current_group" != "$department" ]]; then usermod --gid "$department" "$username"; log WARN "اتصححت Primary Group للحساب $username."; fi
    if [[ "$current_shell" != "$LOGIN_SHELL" ]]; then usermod --shell "$LOGIN_SHELL" "$username"; fi
    if [[ "$(cut -d: -f5 <<< "$entry")" != "${USER_FULL_NAMES[$username]}" ]]; then usermod --comment "${USER_FULL_NAMES[$username]}" "$username"; fi
    log INFO "اتراجعت إعدادات الحساب الموجود: $username"
  fi
  install -d -m 0700 -o "$username" -g "$department" -- "$expected_home"
  chown "$username:$department" "$expected_home"
  chmod 0700 "$expected_home"
}

for department in "${DEPARTMENTS[@]}"; do ensure_group "$department"; done
for department in "${DEPARTMENTS[@]}"; do
  read -r -a department_users <<< "${DEPARTMENT_USERS[$department]}"
  for username in "${department_users[@]}"; do ensure_user "$username" "$department"; done
done
log INFO "اكتملت مراجعة المستخدمين والمجموعات."
