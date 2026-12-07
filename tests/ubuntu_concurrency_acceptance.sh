#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=../scripts/lib/common.sh
source "$PROJECT_ROOT/scripts/lib/common.sh"
load_config
require_root
require_ubuntu_target
[[ "${TECHNOVA_ALLOW_SYSTEM_TESTS:-}" == "YES" ]] ||
  die "Concurrent Acceptance مخصص لاختبار Ubuntu المعزول فقط."
for command_name in mktemp sed cp bash stat chown chmod grep find wc sha256sum tar; do require_command "$command_name"; done

workspace="$(mktemp -d "$PROJECT_ROOT/.acceptance-race.XXXXXX")"
cleanup() {
  if [[ -n "${workspace:-}" && "$workspace" == "$PROJECT_ROOT"/.acceptance-race.* && -d "$workspace" && ! -L "$workspace" ]]; then
    rm -rf -- "$workspace"
  fi
}
trap cleanup EXIT

pass() { printf 'PASS: %s\n' "$*"; }

race_config="$workspace/company.conf"
sed 's/^BACKUP_TIMESTAMP_FORMAT=.*/BACKUP_TIMESTAMP_FORMAT="+20991231T235959Z"/' \
  "$PROJECT_ROOT/config/company.conf" > "$race_config"
chmod 0600 "$race_config"

backup_root="$workspace/backups"
archive_name="technova_finance_20991231T235959Z.tar.gz"
[[ ! -e "$backup_root/$archive_name" && ! -L "$backup_root/$archive_name" ]] ||
  die "اسم الأرشيف الثابت مستخدم بالفعل؛ الاختبار هيتوقف من غير حذف أي ملف."
[[ ! -e "$backup_root/$archive_name.sha256" && ! -L "$backup_root/$archive_name.sha256" ]] ||
  die "اسم Checksum الاختباري مستخدم بالفعل."

backup_env=(
  "TECHNOVA_CONFIG=$race_config"
  "TECHNOVA_BACKUP_ROOT=$backup_root"
  "TECHNOVA_RESTORE_ROOT=$workspace/restore"
  "TECHNOVA_LOG_ROOT=$workspace/logs"
  "TECHNOVA_HOME_ROOT=$workspace/home"
)
env "${backup_env[@]}" bash "$PROJECT_ROOT/scripts/modules/04_backup.sh" --help >/dev/null

env "${backup_env[@]}" bash "$PROJECT_ROOT/scripts/modules/04_backup.sh" create finance > "$workspace/backup-one.log" 2>&1 &
backup_pid_one=$!
env "${backup_env[@]}" bash "$PROJECT_ROOT/scripts/modules/04_backup.sh" create finance > "$workspace/backup-two.log" 2>&1 &
backup_pid_two=$!

if wait "$backup_pid_one"; then backup_status_one=0; else backup_status_one=$?; fi
if wait "$backup_pid_two"; then backup_status_two=0; else backup_status_two=$?; fi
backup_successes=0
if (( backup_status_one == 0 )); then backup_successes=$((backup_successes + 1)); fi
if (( backup_status_two == 0 )); then backup_successes=$((backup_successes + 1)); fi
[[ "$backup_successes" -eq 1 ]] ||
  die "عمليتا Backup بنفس الاسم الثابت لازم ينتج عنهما نجاح واحد فقط؛ النتائج: $backup_status_one / $backup_status_two"

env "${backup_env[@]}" bash "$PROJECT_ROOT/scripts/modules/04_backup.sh" verify "$archive_name" ||
  die "الأرشيف الوحيد الناتج عن سباق Backup لم يجتز Verify."
archive_count="$(find "$backup_root" -maxdepth 1 -type f -name 'technova_*.tar.gz' -print | wc -l)"
[[ "$archive_count" -eq 1 ]] || die "عدد الأرشيفات المنشورة بعد السباق مش واحد."
[[ -f "$backup_root/$archive_name.sha256" ]] || die "ملف Checksum النهائي غير موجود."
temporary_count="$(find "$backup_root" -maxdepth 1 \( -name '.technova-backup.*' -o -name '.technova-checksum.*' \) -print | wc -l)"
[[ "$temporary_count" -eq 0 ]] || die "فيه ملفات مؤقتة متروكة بعد سباق Backup."
pass "concurrent Backup publication: exactly one archive won, checksum verified, no temporary files remained"
rm -f -- "$backup_root/$archive_name" "$backup_root/$archive_name.sha256"

company_probe="$workspace/concurrent-company"

# Keep the test COMPANY_ROOT separate from the default /home boundary.
file_creation_env=(
  "TECHNOVA_COMPANY_ROOT=$company_probe"
  "TECHNOVA_HOME_ROOT=$workspace/home"
)

env "${file_creation_env[@]}" bash "$PROJECT_ROOT/scripts/modules/02_directories_files.sh" > "$workspace/files-one.log" 2>&1 &
files_pid_one=$!
env "${file_creation_env[@]}" bash "$PROJECT_ROOT/scripts/modules/02_directories_files.sh" > "$workspace/files-two.log" 2>&1 &
files_pid_two=$!

if wait "$files_pid_one"; then files_status_one=0; else files_status_one=$?; fi
if wait "$files_pid_two"; then files_status_two=0; else files_status_two=$?; fi
(( files_status_one == 0 || files_status_two == 0 )) ||
  die "عمليتا إنشاء ملفات الشركة فشلتا معًا."

env "${file_creation_env[@]}" bash "$PROJECT_ROOT/scripts/modules/02_directories_files.sh" >/dev/null ||
  die "إعادة تشغيل Module الملفات بعد السباق فشلت."

file_count="$(find "$company_probe" -xdev -type f -print | wc -l)"
[[ "$file_count" -eq 8 ]] || die "عدد ملفات البيانات النهائية بعد سباق الإنشاء مش 8؛ الفعلي: $file_count"
[[ "$(grep -c 'IT-00' "$company_probe/it/assets/inventory.csv")" -eq 3 ]] ||
  die "ملف inventory.csv غير مكتمل بعد سباق الإنشاء."
[[ -z "$(find "$company_probe" -xdev -type l -print -quit)" ]] ||
  die "ظهر Symbolic Link غير متوقع في شجرة البيانات التجريبية."
[[ -z "$(find "$company_probe" -xdev -name '.technova-file.*' -print -quit)" ]] ||
  die "ملفات إنشاء مؤقتة متروكة بعد سباق إنشاء الملفات."

while IFS= read -r -d '' file_path; do
  department="$(stat -c '%G' "$file_path")"
  [[ "$department" =~ ^(it|hr|finance|marketing)$ ]] || die "قسم غير متوقع في ملف ناتج: $file_path"
  [[ "$(stat -c '%U:%G:%a' "$file_path")" == "root:$department:660" ]] ||
    die "ملكية أو صلاحية غير متوقعة بعد سباق الإنشاء: $file_path"
done < <(find "$company_probe" -xdev -type f -print0)
pass "concurrent demo-file creation: complete content, approved ownership/mode and no leftover temporary files"
