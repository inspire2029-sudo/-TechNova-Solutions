#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"
load_config
require_root
require_ubuntu_target
for cmd in tar gzip sha256sum install find sort date basename chmod chown; do require_command "$cmd"; done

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
  [[ ! -L "$BACKUP_ROOT" ]] || die "مجلد النسخ الاحتياطي لا يمكن يكون Symbolic Link."
  [[ "$name" == "$(basename -- "$name")" ]] || die "اسم الأرشيف لازم يكون اسم ملف فقط."
  [[ "$name" =~ ^technova_(it|hr|finance|marketing|all)_[0-9]{8}T[0-9]{6}Z\.tar\.gz$ ]] || die "اسم الأرشيف مش مطابق للنمط المعتمد."
  [[ -f "$BACKUP_ROOT/$name" && ! -L "$BACKUP_ROOT/$name" ]] || die "الأرشيف مش موجود أو مش ملف عادي داخل مجلد النسخ الاحتياطي."
}

verify_archive() {
  local name="$1" archive checksum kind entry count=0
  validate_archive_name "$name"
  archive="$BACKUP_ROOT/$name"
  checksum="$archive.sha256"
  [[ -f "$checksum" && ! -L "$checksum" ]] || die "ملف SHA-256 المصاحب للأرشيف مش موجود."
  (cd "$BACKUP_ROOT" && sha256sum --check --status "$(basename -- "$checksum")") || die "فشل التحقق من SHA-256."
  kind="${name#technova_}"
  kind="${kind%%_*}"
  while IFS= read -r entry; do
    [[ -n "$entry" ]] || continue
    count=$((count + 1))
    [[ "$entry" != /* ]] || die "الأرشيف فيه مسار مطلق غير آمن."
    case "/$entry/" in */../*) die "الأرشيف فيه مسار رجوع للخلف غير آمن." ;; esac
    case "$kind:$entry" in
      all:it|all:it/*|all:hr|all:hr/*|all:finance|all:finance/*|all:marketing|all:marketing/*) ;;
      it:it|it:it/*|hr:hr|hr:hr/*|finance:finance|finance:finance/*|marketing:marketing|marketing:marketing/*) ;;
      *) die "الأرشيف فيه مسار خارج القسم المتوقع: $entry" ;;
    esac
  done < <(tar -tzf "$archive")
  [[ "$count" -gt 0 ]] || die "الأرشيف مفيهوش محتويات."
  log INFO "نجح فحص SHA-256 ومحتويات الأرشيف: $name"
}

create_backup() {
  local requested="${1:-finance}" timestamp name archive department unexpected
  local targets=()
  [[ -d "$COMPANY_ROOT" && ! -L "$COMPANY_ROOT" ]] || die "جذر الشركة مش موجود أو غير آمن."
  if [[ "$requested" == "all" ]]; then targets=("${DEPARTMENTS[@]}")
  else require_safe_department "$requested"; targets=("$requested"); fi
  for department in "${targets[@]}"; do
    [[ -d "$COMPANY_ROOT/$department" && ! -L "$COMPANY_ROOT/$department" ]] || die "مجلد القسم مش موجود أو غير آمن: $department"
    unexpected="$(find "$COMPANY_ROOT/$department" -xdev ! -type d ! -type f -print -quit)"
    [[ -z "$unexpected" ]] || die "فيه عنصر مش ملف عادي أو مجلد داخل بيانات القسم: $unexpected"
  done
  [[ ! -L "$BACKUP_ROOT" ]] || die "مجلد النسخ الاحتياطي لا يمكن يكون Symbolic Link."
  install -d -m 0700 -o root -g root -- "$BACKUP_ROOT"
  timestamp="$(date -u "$BACKUP_TIMESTAMP_FORMAT")"
  name="technova_${requested}_${timestamp}.tar.gz"
  archive="$BACKUP_ROOT/$name"
  [[ ! -e "$archive" ]] || die "الأرشيف موجود بالفعل ومش هانستبدله."
  tar --create --gzip --file="$archive" --acls --xattrs --numeric-owner --directory="$COMPANY_ROOT" -- "${targets[@]}"
  chmod 0600 "$archive"
  chown root:root "$archive"
  (cd "$BACKUP_ROOT" && sha256sum -- "$name" > "$name.sha256")
  chmod 0600 "$archive.sha256"
  chown root:root "$archive.sha256"
  verify_archive "$name"
  log INFO "اتعملت النسخة الاحتياطية: $archive"
  printf '%s\n' "$name"
}

list_backups() {
  [[ ! -L "$BACKUP_ROOT" ]] || die "مجلد النسخ الاحتياطي لا يمكن يكون Symbolic Link."
  install -d -m 0700 -o root -g root -- "$BACKUP_ROOT"
  find "$BACKUP_ROOT" -maxdepth 1 -type f -name 'technova_*.tar.gz' -printf '%f\t%s bytes\n' | sort
}

restore_backup() {
  local name="$1" stamp destination archive
  verify_archive "$name"
  [[ ! -L "$RESTORE_ROOT" ]] || die "مسار الاستعادة لا يمكن يكون Symbolic Link."
  install -d -m 0700 -o root -g root -- "$RESTORE_ROOT"
  stamp="$(date -u "$BACKUP_TIMESTAMP_FORMAT")"
  destination="$RESTORE_ROOT/restore-$stamp"
  [[ ! -e "$destination" ]] || die "مجلد الاستعادة موجود بالفعل ومش هانكتب فوقه."
  install -d -m 0700 -o root -g root -- "$destination"
  archive="$BACKUP_ROOT/$name"
  tar --extract --gzip --file="$archive" --directory="$destination" --acls --no-same-owner --no-same-permissions
  chmod 0700 "$destination"
  log INFO "اتعملت الاستعادة في مجلد منفصل: $destination"
  log INFO "راجع المحتويات قبل أي نقل لبيانات التشغيل."
}

main() {
  local action="${1:-}"
  case "$action" in
    create) create_backup "${2:-finance}" ;;
    list) list_backups ;;
    verify) [[ "$#" -eq 2 ]] || { usage; exit 2; }; verify_archive "$2" ;;
    restore) [[ "$#" -eq 2 ]] || { usage; exit 2; }; restore_backup "$2" ;;
    -h|--help) usage ;;
    *) usage; exit 2 ;;
  esac
}
main "$@"
