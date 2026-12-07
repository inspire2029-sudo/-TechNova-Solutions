#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../scripts/lib/common.sh
source "$PROJECT_ROOT/scripts/lib/common.sh"
load_config
require_root
require_ubuntu_target
[[ "${TECHNOVA_ALLOW_SYSTEM_TESTS:-}" == "YES" ]] || die "الاختبار ده بيغيّر النظام. استخدمه فقط داخل VM تجريبية بعد ضبط TECHNOVA_ALLOW_SYSTEM_TESTS=YES."
for cmd in runuser stat getent id find tail cmp rm; do require_command "$cmd"; done

mkdir -p "$PROJECT_ROOT/evidence"
evidence_file="$PROJECT_ROOT/evidence/ubuntu-acceptance-$(date -u '+%Y%m%dT%H%M%SZ').log"
exec > >(tee "$evidence_file") 2>&1
created_probe=""
cleanup_probe() {
  if [[ -n "$created_probe" && -f "$created_probe" && ! -L "$created_probe" ]]; then
    rm -f -- "$created_probe"
  fi
}
trap cleanup_probe EXIT
pass() { printf 'PASS: %s\n' "$*"; }
fail() { die "FAIL: $*"; }

printf 'Ubuntu acceptance run: %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
printf 'OS: %s\n' "$PRETTY_NAME"
printf 'Kernel: %s\n' "$(uname -r)"
bash "$PROJECT_ROOT/scripts/setup.sh"
pass "setup.sh completed"

# A second run must not duplicate or damage the provisioned state.
bash "$PROJECT_ROOT/scripts/setup.sh" >/dev/null
pass "setup.sh is safe to re-run"

for department in "${DEPARTMENTS[@]}"; do
  getent group "$department" >/dev/null || fail "group $department missing"
  department_path="$COMPANY_ROOT/$department"
  [[ "$(stat -c '%a' "$department_path")" == "2770" ]] || fail "mode on $department_path is not 2770"
  read -r -a department_users <<< "${DEPARTMENT_USERS[$department]}"
  for username in "${department_users[@]}"; do
    getent passwd "$username" >/dev/null || fail "user $username missing"
    [[ "$(id -gn "$username")" == "$department" ]] || fail "primary group mismatch for $username"
    [[ "$(stat -c '%a' "$HOME_ROOT/$username")" == "700" ]] || fail "home mode mismatch for $username"
    runuser -u "$username" -- test -r "$department_path" || fail "$username cannot read own department"
    runuser -u "$username" -- test -w "$department_path" || fail "$username cannot write own department"
  done

  probe_user="${department_users[0]}"
  created_probe="$department_path/.acceptance-probe-$probe_user"
  [[ ! -e "$created_probe" && ! -L "$created_probe" ]] || fail "acceptance probe path already exists: $created_probe"
  runuser -u "$probe_user" -- touch "$created_probe" || fail "$probe_user could not create a file in own department"
  [[ "$(stat -c '%G' "$created_probe")" == "$department" ]] || fail "SetGID group inheritance failed for $probe_user"
  [[ "$(stat -c '%a' "$created_probe")" == "660" ]] || fail "default ACL or mode inheritance failed for $probe_user"
  rm -- "$created_probe"
  created_probe=""
  pass "department access and new-file group/mode inheritance: $department"
done
pass "all eight users, four groups, primary memberships and home permissions verified"

for department in it hr marketing; do
  read -r -a department_users <<< "${DEPARTMENT_USERS[$department]}"
  for username in "${department_users[@]}"; do
    if runuser -u "$username" -- test -x "$COMPANY_ROOT/finance"; then
      fail "$username unexpectedly traversed Finance"
    fi
  done
done
pass "non-Finance users are denied access to Finance"

bash "$PROJECT_ROOT/scripts/modules/05_search.sh" files it inventory >/dev/null
bash "$PROJECT_ROOT/scripts/modules/05_search.sh" text finance budget >/dev/null
bash "$PROJECT_ROOT/scripts/modules/06_file_operations.sh" demo >/dev/null
pass "search and file operation workflows"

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
