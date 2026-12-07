#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"
load_config

usage() {
  cat <<'USAGE'
TechNova Solutions — command interface

Usage:
  bash scripts/technova.sh setup
  bash scripts/technova.sh search files DEPARTMENT NAME_FRAGMENT
  bash scripts/technova.sh search extension DEPARTMENT EXTENSION
  bash scripts/technova.sh search text DEPARTMENT LITERAL_TEXT
  bash scripts/technova.sh search missing DEPARTMENT RELATIVE_PATH
  bash scripts/technova.sh files demo
  sudo bash scripts/technova.sh backup create [DEPARTMENT|all]
  sudo bash scripts/technova.sh backup list
  sudo bash scripts/technova.sh backup verify ARCHIVE_NAME
  sudo bash scripts/technova.sh backup restore ARCHIVE_NAME
  bash scripts/technova.sh monitor
  bash scripts/technova.sh test

This interface is intended for Ubuntu Server 26.04.1 LTS (AMD64).
Administrative operations must run only in a dedicated project VM.
USAGE
}

action="${1:-}"
if [[ "$action" == "-h" || "$action" == "--help" || -z "$action" ]]; then usage; exit 0; fi
require_ubuntu_target
shift || true
case "$action" in
  setup)
    [[ "$#" -eq 0 ]] || { usage; exit 2; }
    exec bash "$SCRIPT_DIR/setup.sh"
    ;;
  search)
    [[ "$#" -ge 3 ]] || { usage; exit 2; }
    exec bash "$SCRIPT_DIR/modules/05_search.sh" "$@"
    ;;
  files)
    [[ "$#" -eq 1 && "$1" == "demo" ]] || { usage; exit 2; }
    exec bash "$SCRIPT_DIR/modules/06_file_operations.sh" demo
    ;;
  backup)
    require_root
    [[ "$#" -ge 1 ]] || { usage; exit 2; }
    exec bash "$SCRIPT_DIR/modules/04_backup.sh" "$@"
    ;;
  monitor)
    [[ "$#" -eq 0 ]] || { usage; exit 2; }
    exec bash "$SCRIPT_DIR/system_monitor.sh"
    ;;
  test)
    [[ "$#" -eq 0 ]] || { usage; exit 2; }
    exec bash "$PROJECT_ROOT/tests/run.sh"
    ;;
  -h|--help|'') usage ;;
  *) usage; exit 2 ;;
esac
