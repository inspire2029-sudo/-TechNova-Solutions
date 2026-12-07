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
  die "Fault Injection مخصص لاختبار Ubuntu المعزول فقط."

workspace="$(mktemp -d "$PROJECT_ROOT/.acceptance-fault.XXXXXX")"
cleanup() {
  if [[ -n "${workspace:-}" && "$workspace" == "$PROJECT_ROOT"/.acceptance-fault.* && -d "$workspace" && ! -L "$workspace" ]]; then
    rm -rf -- "$workspace"
  fi
}
trap cleanup EXIT

mkdir -p "$workspace/config"
cp -- "$PROJECT_ROOT/config/company.conf" "$workspace/config/company.conf"
cp -a -- "$PROJECT_ROOT/scripts" "$workspace/scripts"

first_marker="$workspace/first-module-ran"
second_marker="$workspace/second-module-ran"
cat > "$workspace/scripts/modules/01_users_groups.sh" <<'MODULE'
#!/usr/bin/env bash
set -Eeuo pipefail
printf 'fault-injection-first-module\n' > "$TECHNOVA_FAULT_FIRST_MARKER"
printf 'ERROR: simulated module failure for fail-fast acceptance test\n' >&2
exit 42
MODULE
cat > "$workspace/scripts/modules/02_directories_files.sh" <<'MODULE'
#!/usr/bin/env bash
set -Eeuo pipefail
printf 'unexpected-second-module-execution\n' > "$TECHNOVA_FAULT_SECOND_MARKER"
MODULE

set +e
env \
  TECHNOVA_CONFIG="$workspace/config/company.conf" \
  TECHNOVA_COMPANY_ROOT="$workspace/company" \
  TECHNOVA_BACKUP_ROOT="$workspace/backups" \
  TECHNOVA_RESTORE_ROOT="$workspace/restore" \
  TECHNOVA_LOG_ROOT="$workspace/logs" \
  TECHNOVA_HOME_ROOT="$workspace/home" \
  TECHNOVA_FAULT_FIRST_MARKER="$first_marker" \
  TECHNOVA_FAULT_SECOND_MARKER="$second_marker" \
  bash "$workspace/scripts/setup.sh" > "$workspace/setup-output.log" 2>&1
status=$?
set -e

[[ "$status" -eq 42 ]] || die "Setup ما رجعش Exit Code 42 بعد فشل الوحدة الأولى؛ الفعلي: $status"
[[ -f "$first_marker" ]] || die "وحدة Fault Injection الأولى ما اتشغلتش."
[[ ! -e "$second_marker" ]] || die "Setup استمر وشغّل الوحدة الثانية بعد فشل الأولى."
grep -Fq "تشغيل الوحدة: 01_users_groups.sh" "$workspace/setup-output.log" ||
  die "سجل Setup ما أثبتش بداية الوحدة الأولى."
grep -Fq "ERROR: simulated module failure" "$workspace/setup-output.log" ||
  die "سجل Setup ما احتواش سياق فشل واضح."

printf 'PASS: injected module failure returns non-zero and stops Setup before the next module.\n'
printf 'PASS: Setup log records the failure path; no later module ran.\n'
