#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
OUTPUT_PATH="${1:-$PROJECT_ROOT/../technova-solutions-$(date -u '+%Y%m%dT%H%M%SZ').zip}"
OUTPUT_DIR="$(dirname -- "$OUTPUT_PATH")"
TEMP_ARCHIVE=""

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
for command_name in git python3 mktemp ln chmod dirname; do
  command -v "$command_name" >/dev/null 2>&1 || die "الأداة المطلوبة مش موجودة: $command_name"
done

git -C "$PROJECT_ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1 || die "المجلد مش Git repository."
git -C "$PROJECT_ROOT" diff-index --quiet HEAD -- || die "فيه تعديلات tracked غير محفوظة في Commit؛ اعملي Commit قبل تجهيز ZIP."
git -C "$PROJECT_ROOT" diff --cached --quiet || die "فيه تعديلات Staged مش داخلة في آخر Commit."
[[ ! -L "$OUTPUT_DIR" ]] || die "مجلد الإخراج لا يمكن يكون Symbolic Link."
mkdir -p -- "$OUTPUT_DIR"
[[ -d "$OUTPUT_DIR" && ! -L "$OUTPUT_DIR" ]] || die "مجلد الإخراج غير آمن."
[[ ! -e "$OUTPUT_PATH" && ! -L "$OUTPUT_PATH" ]] || die "ملف ZIP موجود بالفعل ومش هانستبدله."

TEMP_ARCHIVE="$(mktemp "$OUTPUT_DIR/.technova-package.XXXXXX")"
trap '[[ -z "$TEMP_ARCHIVE" ]] || rm -f -- "$TEMP_ARCHIVE"' EXIT

git -C "$PROJECT_ROOT" archive --format=zip --prefix=technova-solutions/ HEAD > "$TEMP_ARCHIVE"
[[ -s "$TEMP_ARCHIVE" ]] || die "ملف ZIP الناتج فارغ."
python3 -m zipfile -t "$TEMP_ARCHIVE" >/dev/null || die "فشل فحص سلامة ZIP."
chmod 0644 "$TEMP_ARCHIVE"
ln -- "$TEMP_ARCHIVE" "$OUTPUT_PATH" || die "تعذر إنشاء ZIP من غير استبدال ملف موجود."
rm -f -- "$TEMP_ARCHIVE"
TEMP_ARCHIVE=""

printf 'PACKAGE CREATED: %s\n' "$OUTPUT_PATH"
printf 'SOURCE COMMIT: %s\n' "$(git -C "$PROJECT_ROOT" rev-parse HEAD)"
printf 'CONTENT: committed Git files only; no untracked secrets or runtime backups.\n'
