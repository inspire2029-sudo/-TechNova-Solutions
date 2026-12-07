#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"
printf '%s\n' '[1/9] Bash syntax validation'
while IFS= read -r -d '' script; do
  bash -n "$script"
  printf 'PASS: %s\n' "$script"
done < <(find scripts tests -type f -name '*.sh' -print0)
printf '\n%s\n' '[2/9] Configuration tests'
bash tests/test_config.sh
printf '\n%s\n' '[3/9] Security configuration tests'
bash tests/test_security.sh
printf '\n%s\n' '[4/9] Search module tests'
bash tests/test_search.sh
printf '\n%s\n' '[5/9] File operations tests'
bash tests/test_file_operations.sh
printf '\n%s\n' '[6/9] System monitoring tests'
bash tests/test_monitor.sh
printf '\n%s\n' '[7/9] Unified CLI smoke test'
bash tests/test_cli.sh
printf '\n%s\n' '[8/9] Repository ZIP packaging test'
bash tests/test_package.sh
printf '\n%s\n' '[9/9] ShellCheck'
if command -v shellcheck >/dev/null 2>&1; then
  find scripts tests -type f -name '*.sh' -print0 | xargs -0 shellcheck --severity=warning
else
  printf '%s\n' 'BLOCKED: ShellCheck is not installed; the lint stage did not run.'
  if [[ "${REQUIRE_SHELLCHECK:-0}" == "1" ]]; then exit 2; fi
fi
printf '\n%s\n' 'All runnable safe local checks completed.'
printf '%s\n' 'NOTE: User/group, permissions, Backup/Restore acceptance must run only in Ubuntu 26.04.1 VM.'
