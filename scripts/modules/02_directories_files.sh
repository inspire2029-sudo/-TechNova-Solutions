#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"
load_config
require_root
require_ubuntu_target
for cmd in install chown chmod stat mktemp ln rm; do require_command "$cmd"; done

write_demo_file() {
  local department="$1" relative_path="$2" content="$3"
  local destination="$COMPANY_ROOT/$department/$relative_path"
  local parent owner group mode temporary_file

  [[ "$relative_path" =~ ^[A-Za-z0-9._-]+(/[A-Za-z0-9._-]+)*$ ]] || die "مسار ملف تجريبي غير صالح: $relative_path"
  case "/$relative_path/" in */../*|*/./*) die "مسار ملف تجريبي غير آمن: $relative_path" ;; esac
  parent="$(dirname -- "$destination")"
  assert_no_symlink_components "$destination"
  install -d -m 2770 -o root -g "$department" -- "$parent"

  if [[ ! -e "$destination" && ! -L "$destination" ]]; then
    temporary_file="$(umask 0077; mktemp "$parent/.technova-file.XXXXXXXX")"
    if ! printf '%s\n' "$content" > "$temporary_file"; then
      rm -f -- "$temporary_file"
      die "فشل كتابة ملف البيانات المؤقت: $relative_path"
    fi
    chown "root:$department" -- "$temporary_file"
    chmod 0660 -- "$temporary_file"
    if ! ln -- "$temporary_file" "$destination"; then
      rm -f -- "$temporary_file"
      die "المسار $destination ظهر أثناء الإنشاء؛ وقفنا من غير استبدال أي ملف."
    fi
    rm -- "$temporary_file"
    log INFO "اتعمل ملف بيانات تجريبي ونُشر ذريًا من غير استبدال: $destination"
  else
    [[ -f "$destination" && ! -L "$destination" ]] || die "المسار موجود لكنه مش ملفًا عاديًا: $destination"
    owner="$(stat -c '%U' -- "$destination")"
    group="$(stat -c '%G' -- "$destination")"
    mode="$(stat -c '%a' -- "$destination")"
    [[ "$owner" == "root" && "$group" == "$department" && "$mode" == "660" ]] ||
      die "الملف الموجود $destination محتاج مراجعة ملكية/صلاحيات؛ مش هنغيره تلقائيًا."
    log INFO "الملف موجود وبياناته وملكيته وصلاحياته محفوظة: $destination"
  fi
}

assert_no_symlink_components "$COMPANY_ROOT"
install -d -m 0711 -o root -g root -- "$COMPANY_ROOT"
chown root:root -- "$COMPANY_ROOT"
chmod 0711 -- "$COMPANY_ROOT"

for department in "${DEPARTMENTS[@]}"; do
  department_path="$COMPANY_ROOT/$department"
  assert_no_symlink_components "$department_path"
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
write_demo_file finance reports/q4-budget.csv "cost_center,budget_planned_usd,actual_usd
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
log INFO "اكتمل إنشاء هيكل الأقسام والبيانات التجريبية من غير استبدال أو تبنّي ملفات غير متوقعة."
