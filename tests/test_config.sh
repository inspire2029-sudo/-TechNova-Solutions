#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../scripts/lib/common.sh
source "$PROJECT_ROOT/scripts/lib/common.sh"
load_config
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
[[ "$COMPANY_NAME" == "TechNova Solutions" ]] || fail "اسم الشركة غير مطابق."
[[ "${#DEPARTMENTS[@]}" -eq 4 && "${DEPARTMENTS[*]}" == "it hr finance marketing" ]] || fail "قائمة الأقسام غير مطابقة."
[[ "${DEPARTMENT_USERS[it]}" == "haneen abrar" ]] || fail "توزيع IT غير صحيح."
[[ "${DEPARTMENT_USERS[hr]}" == "amina esraa" ]] || fail "توزيع HR غير صحيح."
[[ "${DEPARTMENT_USERS[finance]}" == "aya ahmed" ]] || fail "توزيع Finance غير صحيح."
[[ "${DEPARTMENT_USERS[marketing]}" == "adham yahya" ]] || fail "توزيع Marketing غير صحيح."
[[ "${#USER_FULL_NAMES[@]}" -eq 8 ]] || fail "عدد أسماء الموظفين مش ثمانية."
all_users=()
for dept in "${DEPARTMENTS[@]}"; do
  read -r -a department_users <<< "${DEPARTMENT_USERS[$dept]}"
  for username in "${department_users[@]}"; do all_users+=("$username"); done
done
[[ "${#all_users[@]}" -eq 8 ]] || fail "عدد حسابات الموظفين مش ثمانية."
unique_count="$(printf '%s\n' "${all_users[@]}" | sort -u | wc -l)"
[[ "$unique_count" -eq 8 ]] || fail "فيه اسم مستخدم مكرر."
printf 'PASS: configuration load, four approved departments and eight unique users.\n'
