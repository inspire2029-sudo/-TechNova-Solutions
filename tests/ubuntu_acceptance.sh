#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../scripts/lib/common.sh
source "$PROJECT_ROOT/scripts/lib/common.sh"
load_config
require_root
require_ubuntu_target
[[ "${TECHNOVA_ALLOW_SYSTEM_TESTS:-}" == "YES" ]] || die "الاختبار ده بيغيّر النظام. استخدمه فقط داخل VM تجريبية قابلة للاسترجاع وبعد ضبط TECHNOVA_ALLOW_SYSTEM_TESTS=YES."
for cmd in runuser stat getent id find tail cmp rm ln cp sha256sum tar sleep cut getfacl chown chmod touch dirname grep groupadd groupdel useradd userdel usermod gpasswd; do require_command "$cmd"; done

mkdir -p "$PROJECT_ROOT/evidence"
evidence_file="$PROJECT_ROOT/evidence/ubuntu-acceptance-$(date -u '+%Y%m%dT%H%M%SZ').log"
exec > >(tee "$evidence_file") 2>&1
created_probe=""
symlink_probe=""
collision_archive=""
malicious_archive=""
malicious_workspace=""
probe_group="technova_accept_extra"
probe_account="technova_accept_probe"
cleanup_probe() {
  if id "$probe_account" >/dev/null 2>&1; then
    gpasswd -d "$probe_account" it >/dev/null 2>&1 || true
    userdel "$probe_account" >/dev/null 2>&1 || true
  fi
  if id haneen >/dev/null 2>&1 && id -nG haneen | grep -qw "$probe_group"; then
    gpasswd -d haneen "$probe_group" >/dev/null 2>&1 || true
  fi
  getent group "$probe_group" >/dev/null 2>&1 && groupdel "$probe_group" >/dev/null 2>&1 || true
  [[ -z "$created_probe" || ! -f "$created_probe" || -L "$created_probe" ]] || rm -f -- "$created_probe"
  [[ -z "$symlink_probe" || ! -L "$symlink_probe" ]] || rm -f -- "$symlink_probe"
  [[ -z "$collision_archive" || ! -e "$collision_archive" || -L "$collision_archive" ]] || rm -f -- "$collision_archive" "$collision_archive.sha256"
  [[ -z "$malicious_archive" || ! -e "$malicious_archive" || -L "$malicious_archive" ]] || rm -f -- "$malicious_archive" "$malicious_archive.sha256"
  [[ -z "$malicious_workspace" || ! -d "$malicious_workspace" || -L "$malicious_workspace" ]] || rm -rf -- "$malicious_workspace"
}
trap cleanup_probe EXIT
pass() { printf 'PASS: %s\n' "$*"; }
fail() { die "FAIL: $*"; }

printf 'Ubuntu acceptance run: %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
printf 'OS: %s\n' "$PRETTY_NAME"
printf 'Architecture: %s\n' "$(uname -m)"
printf 'Kernel: %s\n' "$(uname -r)"
[[ "$PRETTY_NAME" == "Ubuntu 26.04.1 LTS" ]] || fail "البيئة مش Ubuntu 26.04.1 LTS كما هو متوقع."
[[ "$(uname -m)" == "x86_64" ]] || fail "المعمارية مش AMD64/x86_64."
bash "$PROJECT_ROOT/scripts/technova.sh" setup
pass "unified CLI setup completed"

# A real pre-existing file is used to prove Setup does not overwrite content on a rerun.
preservation_file="$COMPANY_ROOT/marketing/.setup-preservation-probe"
printf 'preserve-me-%s\n' "$(date -u '+%s')" > "$preservation_file"
chown root:marketing -- "$preservation_file"
chmod 0660 -- "$preservation_file"
expected_content="$(<"$preservation_file")"
bash "$PROJECT_ROOT/scripts/technova.sh" setup >/dev/null
[[ "$(<"$preservation_file")" == "$expected_content" ]] || fail "إعادة Setup غيّرت ملفًا موجودًا مسبقًا."
rm -f -- "$preservation_file"
pass "setup.sh is safe to re-run and preserves existing file content"

for department in "${DEPARTMENTS[@]}"; do
  group_entry="$(getent group "$department")" || fail "group $department missing"
  group_members="${group_entry##*:}"
  [[ -z "$group_members" ]] || fail "group $department has unapproved supplementary members: $group_members"
  department_path="$COMPANY_ROOT/$department"
  [[ "$(stat -c '%a' "$department_path")" == "2770" ]] || fail "mode on $department_path is not 2770"
  [[ "$(stat -c '%U:%G' "$department_path")" == "root:$department" ]] || fail "ownership mismatch on $department_path"
  read -r -a department_users <<< "${DEPARTMENT_USERS[$department]}"
  for username in "${department_users[@]}"; do
    entry="$(getent passwd "$username")" || fail "user $username missing"
    [[ "$(cut -d: -f6 <<< "$entry")" == "$HOME_ROOT/$username" ]] || fail "Home Directory mismatch for $username"
    [[ "$(cut -d: -f7 <<< "$entry")" == "$LOGIN_SHELL" ]] || fail "login shell mismatch for $username"
    [[ "$(id -gn "$username")" == "$department" ]] || fail "primary group mismatch for $username"
    [[ "$(stat -c '%U:%G' "$HOME_ROOT/$username")" == "$username:$department" ]] || fail "Home ownership mismatch for $username"
    [[ "$(stat -c '%a' "$HOME_ROOT/$username")" == "700" ]] || fail "Home mode mismatch for $username"
    [[ ! -L "$HOME_ROOT/$username" ]] || fail "Home Directory is a symbolic link for $username"
    read -r -a memberships <<< "$(id -nG "$username")"
    [[ "${#memberships[@]}" -eq 1 && "${memberships[0]}" == "$department" ]] || fail "$username has unapproved supplementary group memberships: ${memberships[*]}"
    runuser -u "$username" -- test -r "$department_path" || fail "$username cannot read own department"
    runuser -u "$username" -- test -w "$department_path" || fail "$username cannot write own department"
  done
  pass "user identity, shell, primary/supplementary groups, Home ownership and department access: $department"
done

for department in "${DEPARTMENTS[@]}"; do
  read -r -a department_users <<< "${DEPARTMENT_USERS[$department]}"
  for username in "${department_users[@]}"; do
    for other_department in "${DEPARTMENTS[@]}"; do
      [[ "$other_department" == "$department" ]] && continue
      if runuser -u "$username" -- test -x "$COMPANY_ROOT/$other_department"; then
        fail "$username unexpectedly traversed $other_department"
      fi
    done
    if runuser -u "$username" -- id -nG | grep -Eq '(^|[[:space:]])(sudo|wheel|adm)([[:space:]]|$)'; then
      fail "$username has a privileged administrative group membership"
    fi
  done
done
pass "cross-department isolation and absence of sudo/wheel/adm memberships"

# Existing employee accounts with an unexpected supplementary group must fail closed.
groupadd "$probe_group"
usermod --append --groups "$probe_group" haneen
if bash "$PROJECT_ROOT/scripts/modules/01_users_groups.sh" >/dev/null 2>&1; then
  fail "Users module accepted an existing employee with an extra supplementary group."
fi
gpasswd -d haneen "$probe_group" >/dev/null
getent group "$probe_group" | grep -Eq ':
  read -r -a department_users <<< "${DEPARTMENT_USERS[$department]}"
  probe_user="${department_users[0]}"
  created_probe="$COMPANY_ROOT/$department/.acceptance-probe-$probe_user"
  [[ ! -e "$created_probe" && ! -L "$created_probe" ]] || fail "acceptance probe path already exists: $created_probe"
  runuser -u "$probe_user" -- touch "$created_probe" || fail "$probe_user could not create a file in own department"
  [[ "$(stat -c '%G' "$created_probe")" == "$department" ]] || fail "SetGID group inheritance failed for $probe_user"
  [[ "$(stat -c '%a' "$created_probe")" == "660" ]] || fail "default ACL or mode inheritance failed for $probe_user"
  getfacl --omit-header -- "$COMPANY_ROOT/$department" | grep -Fqx 'default:other::---' || fail "Default ACL missing on $department"
  rm -- "$created_probe"
  created_probe=""
done
pass "SetGID, Default ACL inheritance and 0660 mode verified for all four departments"

bash "$PROJECT_ROOT/scripts/technova.sh" search files it inventory >/dev/null
bash "$PROJECT_ROOT/scripts/technova.sh" search text finance budget >/dev/null
bash "$PROJECT_ROOT/scripts/technova.sh" files demo >/dev/null
pass "search and file operation workflows"

assert_no_symlink_components "$BACKUP_ROOT"
backup_output="$(bash "$PROJECT_ROOT/scripts/technova.sh" backup create finance)"
archive_name="$(tail -n 1 <<< "$backup_output")"
[[ "$archive_name" == technova_finance_*.tar.gz ]] || fail "backup command did not return an archive name"
archive_path="$BACKUP_ROOT/$archive_name"
checksum_path="$archive_path.sha256"
[[ "$(stat -c '%U:%G %a' "$BACKUP_ROOT")" == "root:root 700" ]] || fail "Backup root ownership/mode is not root:root 0700"
[[ "$(stat -c '%a' "$archive_path")" == "600" ]] || fail "Backup archive mode is not 0600"
[[ "$(stat -c '%a' "$checksum_path")" == "600" ]] || fail "Checksum mode is not 0600"
bash "$PROJECT_ROOT/scripts/technova.sh" backup verify "$archive_name"
bash "$PROJECT_ROOT/scripts/technova.sh" backup restore "$archive_name"
restored_file="$(find "$RESTORE_ROOT" -type f -path '*/finance/reports/q4-budget.csv' -print -quit)"
[[ -n "$restored_file" && -f "$restored_file" ]] || fail "restored Finance file not found"
cmp -s "$COMPANY_ROOT/finance/reports/q4-budget.csv" "$restored_file" || fail "restored Finance file differs from the original"
[[ "$(stat -c '%a' "$(dirname -- "$restored_file")")" == "700" ]] || fail "restored directory is not private"
[[ "$(stat -c '%a' "$restored_file")" == "600" ]] || fail "restored file is not private"
pass "Finance backup, SHA-256 verification, isolated restore and byte-for-byte comparison"

# A corrupted copy must be rejected without modifying the genuine archive.
sleep 1
corrupt_name="technova_finance_$(date -u '+%Y%m%dT%H%M%SZ').tar.gz"
collision_archive="$BACKUP_ROOT/$corrupt_name"
cp -- "$archive_path" "$collision_archive"
original_hash="$(sha256sum -- "$archive_path")"
original_hash="${original_hash%% *}"
printf '%s  %s\n' "$original_hash" "$corrupt_name" > "$collision_archive.sha256"
printf 'corruption-probe\n' >> "$collision_archive"
if bash "$PROJECT_ROOT/scripts/technova.sh" backup verify "$corrupt_name" >/dev/null 2>&1; then
  fail "Backup verification accepted a corrupted archive."
fi
rm -f -- "$collision_archive" "$collision_archive.sha256"
collision_archive=""
pass "corrupted archive is rejected by SHA-256 verification"

# A structurally checksum-valid archive containing a symbolic link must be rejected.
malicious_name="technova_it_20991231T235957Z.tar.gz"
malicious_archive="$BACKUP_ROOT/$malicious_name"
[[ ! -e "$malicious_archive" && ! -L "$malicious_archive" ]] || fail "malicious archive probe name already exists."
malicious_workspace="$(mktemp -d "$PROJECT_ROOT/.archive-link-probe.XXXXXX")"
mkdir -m 0700 "$malicious_workspace/it"
ln -s /etc/passwd "$malicious_workspace/it/pivot"
tar --create --gzip --file="$malicious_archive" --directory="$malicious_workspace" -- it
(cd "$BACKUP_ROOT" && sha256sum -- "$malicious_name" > "$malicious_name.sha256")
if bash "$PROJECT_ROOT/scripts/technova.sh" backup verify "$malicious_name" >/dev/null 2>&1; then
  fail "Backup verification accepted an archive containing a symbolic link."
fi
rm -f -- "$malicious_archive" "$malicious_archive.sha256"
malicious_archive=""
rm -rf -- "$malicious_workspace"
malicious_workspace=""
pass "checksum-valid archive containing a symbolic link is rejected"

# A checksum-valid archive containing a hard link must also be rejected.
malicious_name="technova_it_20991231T235958Z.tar.gz"
malicious_archive="$BACKUP_ROOT/$malicious_name"
[[ ! -e "$malicious_archive" && ! -L "$malicious_archive" ]] || fail "hard-link archive probe name already exists."
malicious_workspace="$(mktemp -d "$PROJECT_ROOT/.archive-hardlink-probe.XXXXXX")"
mkdir -m 0700 "$malicious_workspace/it"
printf 'hard-link target\\n' > "$malicious_workspace/it/source"
ln -- "$malicious_workspace/it/source" "$malicious_workspace/it/alias"
tar --create --gzip --file="$malicious_archive" --directory="$malicious_workspace" -- it
(cd "$BACKUP_ROOT" && sha256sum -- "$malicious_name" > "$malicious_name.sha256")
if bash "$PROJECT_ROOT/scripts/technova.sh" backup verify "$malicious_name" >/dev/null 2>&1; then
  fail "Backup verification accepted an archive containing a hard link."
fi
rm -f -- "$malicious_archive" "$malicious_archive.sha256"
malicious_archive=""
rm -rf -- "$malicious_workspace"
malicious_workspace=""
pass "checksum-valid archive containing a hard link is rejected"

# Creating a backup with a symbolic link in its source tree must fail closed.
symlink_probe="$COMPANY_ROOT/it/.acceptance-symlink-probe"
ln -s /etc/passwd "$symlink_probe"
if bash "$PROJECT_ROOT/scripts/technova.sh" backup create it >/dev/null 2>&1; then
  fail "Backup accepted a source tree containing a symbolic link."
fi
rm -f -- "$symlink_probe"
symlink_probe=""
pass "backup creation rejects symbolic links in source data"

bash "$PROJECT_ROOT/scripts/technova.sh" monitor >/dev/null
pass "system monitoring script"
printf 'ACCEPTANCE RESULT: PASS\nEvidence: %s\n' "$evidence_file"
 || fail "Supplementary-group probe cleanup failed."
groupdel "$probe_group"
pass "existing employee with an unapproved supplementary group is rejected"

# A pre-existing extra member in a department group must also stop setup.
useradd --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin --gid nogroup "$probe_account"
usermod --append --groups it "$probe_account"
if bash "$PROJECT_ROOT/scripts/modules/01_users_groups.sh" >/dev/null 2>&1; then
  fail "Users module accepted an unapproved supplementary member in the it group."
fi
gpasswd -d "$probe_account" it >/dev/null
userdel "$probe_account"
pass "department group with an unapproved extra member is rejected"

for department in "${DEPARTMENTS[@]}"; do
  read -r -a department_users <<< "${DEPARTMENT_USERS[$department]}"
  probe_user="${department_users[0]}"
  created_probe="$COMPANY_ROOT/$department/.acceptance-probe-$probe_user"
  [[ ! -e "$created_probe" && ! -L "$created_probe" ]] || fail "acceptance probe path already exists: $created_probe"
  runuser -u "$probe_user" -- touch "$created_probe" || fail "$probe_user could not create a file in own department"
  [[ "$(stat -c '%G' "$created_probe")" == "$department" ]] || fail "SetGID group inheritance failed for $probe_user"
  [[ "$(stat -c '%a' "$created_probe")" == "660" ]] || fail "default ACL or mode inheritance failed for $probe_user"
  getfacl --omit-header -- "$COMPANY_ROOT/$department" | grep -Fqx 'default:other::---' || fail "Default ACL missing on $department"
  rm -- "$created_probe"
  created_probe=""
done
pass "SetGID, Default ACL inheritance and 0660 mode verified for all four departments"

bash "$PROJECT_ROOT/scripts/technova.sh" search files it inventory >/dev/null
bash "$PROJECT_ROOT/scripts/technova.sh" search text finance budget >/dev/null
bash "$PROJECT_ROOT/scripts/technova.sh" files demo >/dev/null
pass "search and file operation workflows"

assert_no_symlink_components "$BACKUP_ROOT"
backup_output="$(bash "$PROJECT_ROOT/scripts/technova.sh" backup create finance)"
archive_name="$(tail -n 1 <<< "$backup_output")"
[[ "$archive_name" == technova_finance_*.tar.gz ]] || fail "backup command did not return an archive name"
archive_path="$BACKUP_ROOT/$archive_name"
checksum_path="$archive_path.sha256"
[[ "$(stat -c '%U:%G %a' "$BACKUP_ROOT")" == "root:root 700" ]] || fail "Backup root ownership/mode is not root:root 0700"
[[ "$(stat -c '%a' "$archive_path")" == "600" ]] || fail "Backup archive mode is not 0600"
[[ "$(stat -c '%a' "$checksum_path")" == "600" ]] || fail "Checksum mode is not 0600"
bash "$PROJECT_ROOT/scripts/technova.sh" backup verify "$archive_name"
bash "$PROJECT_ROOT/scripts/technova.sh" backup restore "$archive_name"
restored_file="$(find "$RESTORE_ROOT" -type f -path '*/finance/reports/q4-budget.csv' -print -quit)"
[[ -n "$restored_file" && -f "$restored_file" ]] || fail "restored Finance file not found"
cmp -s "$COMPANY_ROOT/finance/reports/q4-budget.csv" "$restored_file" || fail "restored Finance file differs from the original"
[[ "$(stat -c '%a' "$(dirname -- "$restored_file")")" == "700" ]] || fail "restored directory is not private"
[[ "$(stat -c '%a' "$restored_file")" == "600" ]] || fail "restored file is not private"
pass "Finance backup, SHA-256 verification, isolated restore and byte-for-byte comparison"

# A corrupted copy must be rejected without modifying the genuine archive.
sleep 1
corrupt_name="technova_finance_$(date -u '+%Y%m%dT%H%M%SZ').tar.gz"
collision_archive="$BACKUP_ROOT/$corrupt_name"
cp -- "$archive_path" "$collision_archive"
original_hash="$(sha256sum -- "$archive_path")"
original_hash="${original_hash%% *}"
printf '%s  %s\n' "$original_hash" "$corrupt_name" > "$collision_archive.sha256"
printf 'corruption-probe\n' >> "$collision_archive"
if bash "$PROJECT_ROOT/scripts/technova.sh" backup verify "$corrupt_name" >/dev/null 2>&1; then
  fail "Backup verification accepted a corrupted archive."
fi
rm -f -- "$collision_archive" "$collision_archive.sha256"
collision_archive=""
pass "corrupted archive is rejected by SHA-256 verification"

# A structurally checksum-valid archive containing a symbolic link must be rejected.
malicious_name="technova_it_20991231T235957Z.tar.gz"
malicious_archive="$BACKUP_ROOT/$malicious_name"
[[ ! -e "$malicious_archive" && ! -L "$malicious_archive" ]] || fail "malicious archive probe name already exists."
malicious_workspace="$(mktemp -d "$PROJECT_ROOT/.archive-link-probe.XXXXXX")"
mkdir -m 0700 "$malicious_workspace/it"
ln -s /etc/passwd "$malicious_workspace/it/pivot"
tar --create --gzip --file="$malicious_archive" --directory="$malicious_workspace" -- it
(cd "$BACKUP_ROOT" && sha256sum -- "$malicious_name" > "$malicious_name.sha256")
if bash "$PROJECT_ROOT/scripts/technova.sh" backup verify "$malicious_name" >/dev/null 2>&1; then
  fail "Backup verification accepted an archive containing a symbolic link."
fi
rm -f -- "$malicious_archive" "$malicious_archive.sha256"
malicious_archive=""
rm -rf -- "$malicious_workspace"
malicious_workspace=""
pass "checksum-valid archive containing a symbolic link is rejected"

# Creating a backup with a symbolic link in its source tree must fail closed.
symlink_probe="$COMPANY_ROOT/it/.acceptance-symlink-probe"
ln -s /etc/passwd "$symlink_probe"
if bash "$PROJECT_ROOT/scripts/technova.sh" backup create it >/dev/null 2>&1; then
  fail "Backup accepted a source tree containing a symbolic link."
fi
rm -f -- "$symlink_probe"
symlink_probe=""
pass "backup creation rejects symbolic links in source data"

bash "$PROJECT_ROOT/scripts/technova.sh" monitor >/dev/null
pass "system monitoring script"
printf 'ACCEPTANCE RESULT: PASS\nEvidence: %s\n' "$evidence_file"
