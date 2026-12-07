#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/common.sh"
load_config
for cmd in date uptime nproc free df ps awk sed hostname; do require_command "$cmd"; done
printf '\n%s\n' '============================================================'
printf '%s\n' 'TechNova Solutions — System Monitoring'
printf 'Collected at (UTC): %s\n' "$(date -u '+%Y-%m-%d %H:%M:%S')"
printf '%s\n' '============================================================'
printf '\n%s\n' '[SYSTEM]'
printf 'Hostname: %s\n' "$(hostname)"
printf 'Uptime: %s\n' "$(uptime -p 2>/dev/null || uptime)"
printf 'Logical CPU cores: %s\n' "$(nproc)"
printf 'Load average (1, 5, 15 min): %s\n' "$(awk '{print $1, $2, $3}' /proc/loadavg)"
printf '\n%s\n' '[MEMORY]'
free -h
printf '\n%s\n' '[FILESYSTEMS]'
if [[ -d "$COMPANY_ROOT" ]]; then df -hP / "$COMPANY_ROOT"; else df -hP /; printf 'Company path not created: %s\n' "$COMPANY_ROOT"; fi
printf '\n%s\n' '[TOP PROCESSES BY CPU]'
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | sed -n '1,8p'
printf '\nMonitoring report completed. القيم دي مقروءة من النظام وقت التشغيل.\n'
