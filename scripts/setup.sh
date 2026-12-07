#!/usr/bin/env bash
set -Eeuo pipefail
umask 027
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"
load_config
require_root
require_ubuntu_target
for cmd in date tee install getent groupadd useradd id passwd cut find chown chgrp chmod setfacl getfacl stat; do require_command "$cmd"; done

assert_no_symlink_components "$LOG_ROOT"
install -d -m 0750 -o root -g root -- "$LOG_ROOT"
log_file="$LOG_ROOT/setup.log"
assert_no_symlink_components "$log_file"
if [[ ! -e "$log_file" ]]; then
  install -m 0640 -o root -g root /dev/null "$log_file"
fi
[[ -f "$log_file" && ! -L "$log_file" ]] || die "ملف سجل Setup مش ملفًا عاديًا: $log_file"
[[ "$(stat -c '%U:%G' "$log_file")" == "root:root" ]] || die "ملكية ملف سجل Setup غير متوقعة."
chmod 0640 -- "$log_file"
exec > >(tee -a "$log_file") 2>&1
log INFO "بدء إعداد TechNova Solutions على Ubuntu 26.04.1 LTS AMD64."
log INFO "مسار الشركة: $COMPANY_ROOT"
modules=(
  "$PROJECT_ROOT/scripts/modules/01_users_groups.sh"
  "$PROJECT_ROOT/scripts/modules/02_directories_files.sh"
  "$PROJECT_ROOT/scripts/modules/03_permissions.sh"
)
for module in "${modules[@]}"; do
  [[ -f "$module" && ! -L "$module" ]] || die "وحدة مطلوبة مش موجودة أو غير آمنة: $module"
  log INFO "تشغيل الوحدة: $(basename -- "$module")"
  bash "$module"
done
log INFO "اكتملت تهيئة الحسابات والمجلدات والصلاحيات."
log INFO "البحث والنسخ الاحتياطي وعمليات الملفات والمراقبة متاحة عبر scripts/technova.sh."
