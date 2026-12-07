#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/common.sh"
load_config
require_root
require_ubuntu_target
for cmd in find chown chmod setfacl getfacl; do require_command "$cmd"; done
[[ -d "$COMPANY_ROOT" ]] || die "هيكل الشركة مش موجود. شغّل وحدة إدارة الملفات الأول."
chown root:root "$COMPANY_ROOT"
chmod 0711 "$COMPANY_ROOT"
for department in "${DEPARTMENTS[@]}"; do
  department_path="$COMPANY_ROOT/$department"
  [[ -d "$department_path" ]] || die "مجلد القسم مش موجود: $department_path"
  [[ ! -L "$department_path" ]] || die "مجلد القسم لا يمكن يكون Symbolic Link: $department_path"
  find "$department_path" -xdev -type d -exec chown "root:$department" -- {} +
  find "$department_path" -xdev -type f -exec chown "root:$department" -- {} +
  find "$department_path" -xdev -type d -exec chmod 2770 -- {} +
  find "$department_path" -xdev -type f -exec chmod 0660 -- {} +
  while IFS= read -r -d '' directory; do
    setfacl -m 'u::rwx,g::rwx,o::---,m::rwx,d:u::rwx,d:g::rwx,d:o::---,d:m::rwx' -- "$directory"
  done < <(find "$department_path" -xdev -type d -print0)
  log INFO "اتضبطت ملكية وصلاحيات القسم: $department"
done
log INFO "اكتمل تطبيق سياسة الصلاحيات."
