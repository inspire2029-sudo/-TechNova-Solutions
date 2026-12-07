#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
source "$SCRIPT_DIR/lib/common.sh"
load_config
require_root
require_ubuntu_target
for cmd in date tee install getent groupadd useradd usermod id passwd cut find chown chmod setfacl getfacl; do require_command "$cmd"; done
install -d -m 0750 -o root -g root -- "$LOG_ROOT"
exec > >(tee -a "$LOG_ROOT/setup.log") 2>&1
log INFO "بدء إعداد TechNova Solutions على Ubuntu 26.04 LTS."
log INFO "مسار الشركة: $COMPANY_ROOT"
modules=(
  "$PROJECT_ROOT/scripts/modules/01_users_groups.sh"
  "$PROJECT_ROOT/scripts/modules/02_directories_files.sh"
  "$PROJECT_ROOT/scripts/modules/03_permissions.sh"
)
for module in "${modules[@]}"; do
  [[ -f "$module" ]] || die "وحدة مطلوبة مش موجودة: $module"
  log INFO "تشغيل الوحدة: $(basename -- "$module")"
  bash "$module"
done
log INFO "اكتملت مرحلة Setup الأساسية."
log INFO "البحث والنسخ الاحتياطي ومراقبة النظام ليهم أوامر مستقلة؛ راجع دليل التشغيل."
