#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEMP_ROOT"' EXIT
PACKAGE="$TEMP_ROOT/technova-test.zip"

bash "$PROJECT_ROOT/scripts/package.sh" "$PACKAGE" >/dev/null
python3 - "$PACKAGE" <<'PY'
import sys
import zipfile

archive_path = sys.argv[1]
required = {
    "technova-solutions/README.md",
    "technova-solutions/config/company.conf",
    "technova-solutions/scripts/technova.sh",
    "technova-solutions/tests/ubuntu_acceptance.sh",
    "technova-solutions/.github/workflows/ci.yml",
}
forbidden_suffixes = (".tar", ".tar.gz", ".tgz", ".sha256", ".pem", ".key")
with zipfile.ZipFile(archive_path) as archive:
    corrupt_member = archive.testzip()
    if corrupt_member:
        raise SystemExit(f"FAIL: corrupt ZIP member: {corrupt_member}")
    names = set(archive.namelist())
    missing = sorted(required - names)
    if missing:
        raise SystemExit(f"FAIL: required project files missing from ZIP: {missing}")
    forbidden = sorted(name for name in names if name.endswith(forbidden_suffixes))
    if forbidden:
        raise SystemExit(f"FAIL: runtime backup or secret-like files included: {forbidden}")
    if any(name.startswith("technova-solutions/.git/") for name in names):
        raise SystemExit("FAIL: .git internals must not be packaged.")
print("PASS: ZIP integrity, required source files and exclusion policy.")
PY

if bash "$PROJECT_ROOT/scripts/package.sh" "$PACKAGE" >/dev/null 2>&1; then
  printf 'FAIL: package script replaced an existing archive.\n' >&2
  exit 1
fi
printf 'PASS: package generation, integrity, required files, exclusions and no-overwrite behavior.\n'
