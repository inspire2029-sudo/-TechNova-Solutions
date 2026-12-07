#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"
printf '%s\n' '[1/5] Bash syntax validation'
while IFS= read -r -d '' script; do
  bash -n "$script"
  printf 'PASS: %s\n' "$script"
done < <(find scripts tests -type f -name '*.sh' -print0)
printf '\n%s\n' '[2/5] Configuration tests'
bash tests/test_config.sh
printf '\n%s\n' '[3/5] Search module tests'
bash tests/test_search.sh
printf '\n%s\n' '[4/5] File operations tests'
bash tests/test_file_operations.sh
printf '\n%s\n' '[5/5] ShellCheck'
if command -v shellcheck >/dev/null 2>&1; then
  find scripts tests -type f -name '*.sh' -print0 | xargs -0 shellcheck --severity=warning
else
  printf '%s\n' 'SKIP: ShellCheck is not installed; install it to run static linting.'
fi
printf '\n%s\n' 'All runnable local checks completed.'
