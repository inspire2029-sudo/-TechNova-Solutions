#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$PROJECT_ROOT/scripts/lib/common.sh"
load_config
require_root
require_ubuntu_target
[[ "${TECHNOVA_ALLOW_SYSTEM_TESTS:-}" == "YES" ]] || die "الاختبار ده بيغيّر النظام. استخدمه فقط داخل VM تجريبية بعد ضبط TECHNOVA_ALLOW_SYSTEM_TESTS=YES."
for cmd in runuser stat getent id find tail cmp; do require_command "$cmd"; done

mkdir -p "$PROJECT_ROOT/evidence"
evidence_file="$PROJECT_ROOT/evidence/ubuntu-acceptance-$(date -u '+%Y%m%dT%H%M%SZ').log"
exec > >(tee "$evidence_file") 2>&1
pass() { printf 'PASS: %s\n' "$*"; }
fail() { die "FAIL: $*"; }

printf 'Ubuntu acceptance run: %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
printf 'OS: %s\n' "$PRETTY_NAME"
printf 'Kernel: %s\n' "$(uname -r)"
bash "$PROJECT_ROOT/scripts/setup.sh"
pass "setup.sh completed"

for department in "${DEPARTMENTS[@]}"; do
  getent group "$department" >/dev/null || fail "group $department missing"
  department_path="$COMPANY_ROOT/$department"
  [[ "$(stat -c '%a' "$department_path")" == "2770" ]] || fail "mode on $department_path is not 2770"
  for username in ${DEPARTMENT_USERS[$department]}; do
    getent passwd "$username" >/dev/null || fail "user $username missing"
    [[ "$(id -gn "$username")" == "$department" ]] || fail "primary group mismatch for $username"
    [[ "$(stat -c '%a' "$HOME_ROOT/$username")" == "700" ]] || fail "home mode mismatch for $username"
    runuser -u "$username" -- test -r "$department_path" || fail "$username cannot read own department"
    runuser -u "$username" -- test -w "$department_path" || fail "$username cannot write own department"
  done
done
pass "all eight users, four groups, primary memberships and home permissions verified"

for department in it hr marketing; do
  for username in ${DEPARTMENT_USERS[$department]}; do
    if runuser -u "$username" -- test -x "$COMPANY_ROOT/finance"; then fail "$username unexpectedly traversed Finance"; fi
  done
done
pass "non-Finance users are denied access to Finance"

bash "$PROJECT_ROOT/scripts/modules/05_search.sh" files it inventory >/dev/null
bash "$PROJECT_ROOT/scripts/modules/05_search.sh" text finance budget >/dev/null
pass "file and content search"

backup_output="$(bash "$PROJECT_ROOT/scripts/modules/04_backup.sh" create finance)"
archive_name="$(tail -n 1 <<< "$backup_output")"
[[ "$archive_name" == technova_finance_*.tar.gz ]] || fail "backup command did not return an archive name"
bash "$PROJECT_ROOT/scripts/modules/04_backup.sh" verify "$archive_name"
bash "$PROJECT_ROOT/scripts/modules/04_backup.sh" restore "$archive_name"
restored_file="$(find "$RESTORE_ROOT" -type f -path '*/finance/reports/q4-budget.csv' -print -quit)"
[[ -n "$restored_file" && -f "$restored_file" ]] || fail "restored Finance file not found"
cmp -s "$COMPANY_ROOT/finance/reports/q4-budget.csv" "$restored_file" || fail "restored Finance file differs from the original"
pass "Finance backup, SHA-256 verification, isolated restore and file comparison"

bash "$PROJECT_ROOT/scripts/system_monitor.sh" >/dev/null
pass "system monitoring script"
printf 'ACCEPTANCE RESULT: PASS\nEvidence: %s\n' "$evidence_file"
