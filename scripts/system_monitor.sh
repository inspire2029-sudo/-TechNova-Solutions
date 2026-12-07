#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"
load_config

for cmd in date uptime nproc free df ps awk sed hostname sleep w du sort; do
    require_command "$cmd"
done

cpu_snapshot() {
    awk '/^cpu / {
        total = 0
        for (i = 2; i <= 9 && i <= NF; i++) total += $i
        idle = $5 + $6
        printf "%.0f %.0f\n", total, idle
        exit
    }' /proc/stat
}

read -r total_before idle_before < <(cpu_snapshot)
sleep 1
read -r total_after idle_after < <(cpu_snapshot)

delta_total=$((total_after - total_before))
delta_idle=$((idle_after - idle_before))
cpu_usage="unavailable"

if (( delta_total > 0 && delta_idle >= 0 && delta_idle <= delta_total )); then
    cpu_usage="$(awk -v total="$delta_total" -v idle="$delta_idle" \
        'BEGIN { printf "%.1f%%", 100 * (total - idle) / total }')"
fi

printf '\n%s\n' '============================================================'
printf '%s\n' 'TechNova Solutions — System Monitoring'
printf 'Collected at (UTC): %s\n' "$(date -u '+%Y-%m-%d %H:%M:%S')"
printf '%s\n' '============================================================'

printf '\n%s\n' '[SYSTEM]'
printf 'Hostname: %s\n' "$(hostname)"
printf 'Uptime: %s\n' "$(uptime -p 2>/dev/null || uptime)"
printf 'Logical CPU cores: %s\n' "$(nproc)"
printf 'CPU utilization (one-second sample): %s\n' "$cpu_usage"
printf 'Load average (1, 5, 15 min): %s\n' "$(awk '{print $1, $2, $3}' /proc/loadavg)"

printf '\n%s\n' '[MEMORY]'
free -h

printf '\n%s\n' '[LOGGED-IN USERS AND SESSIONS]'
session_report="$(PROCPS_USERLEN=16 w -h 2>&1 || true)"

if [[ -n "$session_report" ]]; then
    printf '%s\n' "$session_report"
else
    printf '%s\n' 'No interactive terminal sessions reported.'
fi

printf '\n%s\n' '[FILESYSTEMS]'
if [[ -d "$COMPANY_ROOT" ]]; then
    df -hP / "$COMPANY_ROOT"
else
    df -hP /
    printf 'Company path not created: %s\n' "$COMPANY_ROOT"
fi

printf '\n%s\n' '[DEPARTMENT DIRECTORY USAGE]'
if [[ ! -d "$COMPANY_ROOT" || -L "$COMPANY_ROOT" ]]; then
    printf 'Company directory unavailable: %s\n' "$COMPANY_ROOT"
elif (( EUID != 0 )); then
    printf '%s\n' \
        'Department directory usage requires root.' \
        'Run: sudo bash scripts/technova.sh monitor'
else
    for department in "${DEPARTMENTS[@]}"; do
        department_path="$COMPANY_ROOT/$department"

        if [[ -d "$department_path" && ! -L "$department_path" ]]; then
            du -sh -- "$department_path"
        else
            printf 'Department directory unavailable: %s\n' "$department_path"
        fi
    done

    printf '\n%s\n' '[DIRECTORY BREAKDOWN]'
    du -h --max-depth=2 -- "$COMPANY_ROOT" | sort -h
fi

printf '\n%s\n' '[TOP PROCESSES BY CPU]'
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | sed -n '1,8p'

printf '\nMonitoring report completed. القيم دي مقروءة من النظام وقت التشغيل.\n'
