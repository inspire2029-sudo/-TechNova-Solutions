#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"
load_config
require_root
require_ubuntu_target
require_command install

write_demo_file() {
  local department="$1" relative_path="$2" content="$3"
  local destination="$COMPANY_ROOT/$department/$relative_path"
  local parent
  [[ "$relative_path" != /* && "$relative_path" != *".."* ]] || die "مسار ملف تجريبي غير آمن: $relative_path"
  parent="$(dirname -- "$destination")"
  [[ ! -L "$parent" ]] || die "مجلد البيانات المتوقع عادي لكنه Symbolic Link: $parent"
  install -d -m 2770 -o root -g "$department" -- "$parent"
  [[ ! -L "$destination" ]] || die "المسار المتوقع ملف عادي لكنه Symbolic Link: $destination"
  if [[ ! -e "$destination" ]]; then
    printf '%s\n' "$content" > "$destination"
    log INFO "اتعمل ملف بيانات تجريبي: $destination"
  else
    [[ -f "$destination" ]] || die "المسار موجود لكنه مش ملف عادي: $destination"
    log INFO "الملف موجود؛ حفاظًا على البيانات مش هانكتب فوقه: $destination"
  fi
  chown "root:$department" "$destination"
  chmod 0660 "$destination"
}

[[ ! -L "$COMPANY_ROOT" ]] || die "جذر الشركة لا يمكن يكون Symbolic Link."
install -d -m 0711 -o root -g root -- "$COMPANY_ROOT"

for department in "${DEPARTMENTS[@]}"; do
  department_path="$COMPANY_ROOT/$department"
  [[ ! -L "$department_path" ]] || die "مجلد القسم لا يمكن يكون Symbolic Link: $department_path"
  install -d -m 2770 -o root -g "$department" -- "$department_path"
done

write_demo_file it assets/inventory.csv "asset_id,asset_type,status
IT-001,Laptop,In Service
IT-002,Network Switch,In Service
IT-003,Printer,Under Maintenance"

write_demo_file it operations/access-review.txt "TechNova Solutions - IT Operations
Purpose: Sample access review record.
Review cycle: Quarterly
Data classification: Internal
All records in this file are synthetic."

write_demo_file hr policies/onboarding-policy.txt "TechNova Solutions - HR Onboarding Policy
1. Confirm the approved employee record.
2. Assign the employee to the correct departmental group.
3. Grant only the access required for the role.
4. Review access when responsibilities change.
Data classification: Internal."

write_demo_file hr records/staffing-summary.csv "department,approved_positions,open_positions
IT,12,2
HR,5,1
Finance,6,0
Marketing,8,2"

write_demo_file finance reports/q4-budget.csv "cost_center,planned_usd,actual_usd
FIN-OPS,12000,10850
FIN-SYSTEMS,8000,7650
FIN-TRAINING,2500,1900"

write_demo_file finance policies/expense-policy.txt "TechNova Solutions - Finance Expense Policy
All expenses require documented approval.
Supporting records must be retained according to company policy.
Access is restricted to authorized Finance employees and system administrators.
This is synthetic demonstration content."

write_demo_file marketing campaigns/campaign-plan.txt "TechNova Solutions - Sample Campaign Plan
Campaign: Responsible Technology Week
Objective: Increase awareness of secure digital practices.
Channels: Internal newsletter, website, community event.
Status: Draft."

write_demo_file marketing analytics/channel-summary.csv "channel,visits,conversions
Website,4200,168
Newsletter,1800,126
Community Event,650,52"

log INFO "اكتمل إنشاء هيكل الأقسام والبيانات التجريبية من غير استبدال الملفات الموجودة."
