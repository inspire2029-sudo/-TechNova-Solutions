#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"
load_config
require_root
require_ubuntu_target
for cmd in tar gzip sha256sum install find sort date basename chmod chown stat ln rm mktemp awk; do require_command "$cmd"; done

TEMP_BACKUP_DIR=""
RESTORE_IN_PROGRESS=""
cleanup() {
  if [[ -n "$TEMP_BACKUP_DIR" && "$TEMP_BACKUP_DIR" == "$BACKUP_ROOT"/.technova-tmp.* && -d "$TEMP_BACKUP_DIR" && ! -L "$TEMP_BACKUP_DIR" ]]; then
    rm -rf -- "$TEMP_BACKUP_DIR"
  fi
  if [[ -n "$RESTORE_IN_PROGRESS" && "$RESTORE_IN_PROGRESS" == "$RESTORE_ROOT"/restore-* && -d "$RESTORE_IN_PROGRESS" && ! -L "$RESTORE_IN_PROGRESS" ]]; then
    rm -rf -- "$RESTORE_IN_PROGRESS"
  fi
}
trap cleanup EXIT

usage() {
  cat <<'USAGE'
Usage:
  sudo bash scripts/modules/04_backup.sh create [finance|it|hr|marketing|all]
  sudo bash scripts/modules/04_backup.sh list
  sudo bash scripts/modules/04_backup.sh verify ARCHIVE_NAME
  sudo bash scripts/modules/04_backup.sh restore ARCHIVE_NAME
USAGE
}

validate_archive_name() {
  local name="$1"
  [[ "$name" == "$(basename -- "$name")" ]] || die "اسم الأرشيف لازم يكون اسم ملف فقط."
  [[ "$name" =~ ^technova_(it|hr|finance|marketing|all)_[0-9]{8}T[0-9]{6}Z\.tar\.gz$ ]] ||
    die "اسم الأرشيف مش مطابق للنمط المعتمد."
  [[ -f "$BACKUP_ROOT/$name" && ! -L "$BACKUP_ROOT/$name" ]] ||
    die "الأرشيف مش موجود أو مش ملفًا عاديًا داخل مجلد النسخ الاحتياطي."
}

validate_archive_contents() {
  local archive="$1" kind="$2" entries listing entry clean_entry line entry_type count=0
  entries="$(tar --list --gzip --file="$archive")" || die "تعذر قراءة قائمة محتويات الأرشيف."
  [[ -n "$entries" ]] || die "الأرشيف مفيهوش محتويات."
  while IFS= read -r entry; do
    [[ -n "$entry" ]] || continue
    clean_entry="${entry%/}"
    [[ "$clean_entry" != /* ]] || die "الأرشيف فيه مسار مطلق غير آمن."
    case "/$clean_entry/" in */../*|*/./*|*//* ) die "الأرشيف فيه مسار غير آمن: $entry" ;; esac
    case "$kind:$clean_entry" in
      all:it|all:it/*|all:hr|all:hr/*|all:finance|all:finance/*|all:marketing|all:marketing/*) ;;
      it:it|it:it/*|hr:hr|hr:hr/*|finance:finance|finance:finance/*|marketing:marketing|marketing:marketing/*) ;;
      *) die "الأرشيف فيه مسار خارج القسم المتوقع: $entry" ;;
    esac
    [[ "$clean_entry" =~ ^(it|hr|finance|marketing)(/[A-Za-z0-9._-]+)*$ ]] ||
      die "اسم عنصر داخل الأرشيف فيه محارف أو مكونات غير مدعومة: $entry"
    count=$((count + 1))
  done <<< "$entries"
  [[ "$count" -gt 0 ]] || die "الأرشيف مفيهوش عناصر صالحة."

  # Only regular files and directories are accepted; links and special nodes are rejected.
  listing="$(tar --list --verbose --gzip --file="$archive")" || die "تعذر فحص أنواع عناصر الأرشيف."
  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    entry_type="${line:0:1}"
    [[ "$entry_type" == "-" || "$entry_type" == "d" ]] ||
      die "الأرشيف يحتوي على Link أو عنصر خاص غير مسموح: ${line:0:80}"
  done <<< "$listing"
}

verify_archive_files() {
  local archive="$1" checksum="$2" name="$3" kind="$4"
  local checksum_line expected_hash checksum_name actual_hash
  [[ -f "$archive" && ! -L "$archive" ]] || die "ملف الأرشيف غير صالح."
  [[ -f "$checksum" && ! -L "$checksum" ]] || die "ملف SHA-256 المصاحب للأرشيف مش موجود."
  checksum_line="$(<"$checksum")"
  [[ "$checksum_line" =~ ^([0-9a-f]{64})[[:space:]]+(.+)$ ]] || die "صيغة ملف SHA-256 غير صالحة."
  expected_hash="${BASH_REMATCH[1]}"
  checksum_name="${BASH_REMATCH[2]}"
  [[ "$checksum_name" == "$name" ]] || die "ملف SHA-256 بيشير لاسم مختلف عن الأرشيف."
  actual_hash="$(sha256sum -- "$archive")"
  actual_hash="${actual_hash%% *}"
  [[ "$actual_hash" == "$expected_hash" ]] || die "فشل التحقق من SHA-256."
  validate_archive_contents "$archive" "$kind"
}

verify_archive() {
  local name="$1" kind
  validate_archive_name "$name"
  kind="${name#technova_}"
  kind="${kind%%_*}"
  verify_archive_files "$BACKUP_ROOT/$name" "$BACKUP_ROOT/$name.sha256" "$name" "$kind"
  log INFO "نجح فحص SHA-256 وأنواع ومسارات محتويات الأرشيف: $name"
}

create_backup() {
  local requested="${1:-finance}" timestamp name archive checksum temp_archive temp_checksum department unexpected kind
  local targets=()
  assert_no_symlink_components "$COMPANY_ROOT"
  [[ -d "$COMPANY_ROOT" && ! -L "$COMPANY_ROOT" ]] || die "جذر الشركة مش موجود أو غير آمن."
  if [[ "$requested" == "all" ]]; then
    targets=("${DEPARTMENTS[@]}")
  else
    require_safe_department "$requested"
    targets=("$requested")
  fi
  for department in "${targets[@]}"; do
    assert_no_symlink_components "$COMPANY_ROOT/$department"
    [[ -d "$COMPANY_ROOT/$department" && ! -L "$COMPANY_ROOT/$department" ]] || die "مجلد القسم مش موجود أو غير آمن: $department"
    unexpected="$(find "$COMPANY_ROOT/$department" -xdev ! -type d ! -type f -print -quit)"
    [[ -z "$unexpected" ]] || die "فيه Symbolic Link أو عنصر مش ملف عادي/مجلد داخل بيانات القسم: $unexpected"
  done

  assert_no_symlink_components "$BACKUP_ROOT"
  install -d -m 0700 -o root -g root -- "$BACKUP_ROOT"
  chmod 0700 -- "$BACKUP_ROOT"
  chown root:root -- "$BACKUP_ROOT"
  timestamp="$(date -u "$BACKUP_TIMESTAMP_FORMAT")"
  name="technova_${requested}_${timestamp}.tar.gz"
  archive="$BACKUP_ROOT/$name"
  checksum="$archive.sha256"
  [[ ! -e "$archive" && ! -L "$archive" && ! -e "$checksum" && ! -L "$checksum" ]] ||
    die "فيه نسخة بنفس الاسم بالفعل؛ مش هنستبدل أي Backup موجود."

  TEMP_BACKUP_DIR="$(mktemp -d "$BACKUP_ROOT/.technova-tmp.XXXXXX")"
  chmod 0700 -- "$TEMP_BACKUP_DIR"
  temp_archive="$TEMP_BACKUP_DIR/$name"
  temp_checksum="$temp_archive.sha256"
  tar --create --gzip --file="$temp_archive" --acls --xattrs --numeric-owner \
    --directory="$COMPANY_ROOT" -- "${targets[@]}" || die "فشل إنشاء الأرشيف؛ النسخة المؤقتة هتتنضف."
  chmod 0600 -- "$temp_archive"
  (cd "$TEMP_BACKUP_DIR" && sha256sum -- "$name" > "$name.sha256") || die "فشل إنشاء SHA-256."
  chmod 0600 -- "$temp_checksum"
  kind="$requested"
  verify_archive_files "$temp_archive" "$temp_checksum" "$name" "$kind"

  # Hard links publish complete files atomically and refuse to overwrite an existing name.
  ln -- "$temp_archive" "$archive" || die "تعذر نشر الأرشيف؛ ممكن يكون فيه اسم متعارض."
  if ! ln -- "$temp_checksum" "$checksum"; then
    rm -f -- "$archive"
    die "تعذر نشر ملف SHA-256؛ اتشالت النسخة المنشورة غير المكتملة."
  fi
  log INFO "اتعملت النسخة الاحتياطية واتراجعت: $archive"
  printf '%s\n' "$name"
}

list_backups() {
  assert_no_symlink_components "$BACKUP_ROOT"
  install -d -m 0700 -o root -g root -- "$BACKUP_ROOT"
  chmod 0700 -- "$BACKUP_ROOT"
  find "$BACKUP_ROOT" -maxdepth 1 -type f -name 'technova_*.tar.gz' -printf '%f\t%s bytes\n' | sort
}

restore_backup() {
  local name="$1" stamp destination archive unexpected
  verify_archive "$name"
  assert_no_symlink_components "$RESTORE_ROOT"
  install -d -m 0700 -o root -g root -- "$RESTORE_ROOT"
  chmod 0700 -- "$RESTORE_ROOT"
  stamp="$(date -u "$BACKUP_TIMESTAMP_FORMAT")"
  destination="$RESTORE_ROOT/restore-$stamp"
  [[ ! -e "$destination" && ! -L "$destination" ]] || die "مجلد الاستعادة موجود بالفعل؛ مش هنكتب فوقه."
  install -d -m 0700 -o root -g root -- "$destination"
  RESTORE_IN_PROGRESS="$destination"
  archive="$BACKUP_ROOT/$name"
  tar --extract --gzip --file="$archive" --directory="$destination" \
    --acls --xattrs --no-same-owner --no-same-permissions --no-overwrite-dir ||
    die "فشلت الاستعادة؛ المجلد الجزئي هيتشال تلقائيًا."
  unexpected="$(find "$destination" -xdev ! -type d ! -type f -print -quit)"
  [[ -z "$unexpected" ]] || die "الاستعادة نتج عنها عنصر غير متوقع: $unexpected"
  find "$destination" -xdev -type d -exec chmod 0700 -- {} +
  find "$destination" -xdev -type f -exec chmod 0600 -- {} +
  chown -R root:root -- "$destination"
  RESTORE_IN_PROGRESS=""
  log INFO "اتعملت الاستعادة في مجلد منفصل ومحمي: $destination"
  log INFO "راجع المحتويات قبل أي نقل لبيانات التشغيل."
}

main() {
  local action="${1:-}"
  case "$action" in
    create) [[ "$#" -le 2 ]] || { usage; exit 2; }; create_backup "${2:-finance}" ;;
    list) [[ "$#" -eq 1 ]] || { usage; exit 2; }; list_backups ;;
    verify) [[ "$#" -eq 2 ]] || { usage; exit 2; }; verify_archive "$2" ;;
    restore) [[ "$#" -eq 2 ]] || { usage; exit 2; }; restore_backup "$2" ;;
    -h|--help) usage ;;
    *) usage; exit 2 ;;
  esac
}
main "$@"
