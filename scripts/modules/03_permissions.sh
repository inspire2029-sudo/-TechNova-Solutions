#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"
load_config
require_root
require_ubuntu_target
for cmd in find chown chgrp chmod setfacl getfacl grep; do require_command "$cmd"; done
assert_no_symlink_components "$COMPANY_ROOT"
[[ -d "$COMPANY_ROOT" && ! -L "$COMPANY_ROOT" ]] || die "مسار الشركة مش موجود أو غير آمن."

chown root -- "$COMPANY_ROOT"
chgrp root -- "$COMPANY_ROOT"
chmod 0711 -- "$COMPANY_ROOT"

for department in "${DEPARTMENTS[@]}"; do
  department_path="$COMPANY_ROOT/$department"
  assert_no_symlink_components "$department_path"
  [[ -d "$department_path" && ! -L "$department_path" ]] || die "مجلد القسم مش موجود أو غير آمن: $department_path"
  symlink_path="$(find "$department_path" -xdev -type l -print -quit)"
  [[ -z "$symlink_path" ]] || die "اتوجد Symbolic Link جوه القسم؛ وقفنا قبل أي تغيير ملكية أو صلاحيات: $symlink_path"
  special_path="$(find "$department_path" -xdev ! -type d ! -type f -print -quit)"
  [[ -z "$special_path" ]] || die "اتوجد عنصر خاص غير مدعوم جوه القسم: $special_path"

  find "$department_path" -xdev -type d -exec chown root -- {} +
  find "$department_path" -xdev -type d -exec chgrp "$department" -- {} +
  find "$department_path" -xdev -type f -exec chown root -- {} +
  find "$department_path" -xdev -type f -exec chgrp "$department" -- {} +
  find "$department_path" -xdev -type d -exec chmod 2770 -- {} +
  find "$department_path" -xdev -type f -exec chmod 0660 -- {} +

  # Remove stale named ACL entries before applying the approved department policy.
  find "$department_path" -xdev -type d -exec setfacl -b -k -- {} +
  find "$department_path" -xdev -type f -exec setfacl -b -- {} +

  while IFS= read -r -d '' directory; do
    setfacl -m 'u::rwx,g::rwx,o::---,m::rwx,d:u::rwx,d:g::rwx,d:o::---,d:m::rwx' -- "$directory"
    acl_output="$(getfacl --omit-header --absolute-names -- "$directory")"
    for expected_acl in user::rwx group::rwx other::--- default:user::rwx default:group::rwx default:other::--- default:mask::rwx; do
      grep -Fqx -- "$expected_acl" <<< "$acl_output" || die "مراجعة ACL فشلت في $directory عند: $expected_acl"
    done
  done < <(find "$department_path" -xdev -type d -print0)

  [[ "$(stat -c '%U:%G' "$department_path")" == "root:$department" ]] || die "فشل التحقق من Owner:Group للقسم $department."
  [[ "$(stat -c '%a' "$department_path")" == "2770" ]] || die "فشل التحقق من Mode للقسم $department."
  log INFO "اتضبطت واتراجعت ملكية وصلاحيات وACL القسم: $department"
done
log INFO "اكتمل تطبيق سياسة الصلاحيات بعد مراجعة Symlinks والعناصر الخاصة."
