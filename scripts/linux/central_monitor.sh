#!/usr/bin/env bash
# Combine Ubuntu service/health information and selected Windows report metadata.

set -u
REPORT_DIR="${REPORT_DIR:-/opt/infra-ops/reports}"
WINDOWS_DIR="${WINDOWS_DIR:-$REPORT_DIR/windows}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT="$REPORT_DIR/central_monitor_$TIMESTAMP.txt"
mkdir -p "$REPORT_DIR"

{
    echo "=========================================="
    echo " CENTRAL INFRASTRUCTURE MONITORING REPORT"
    echo "=========================================="
    echo "Generated: $(date)"
    echo
    echo "========== UBUNTU SERVER =========="
    echo "Hostname: $(hostname)"
    echo "Uptime: $(uptime -p)"
    echo
    echo "Memory:"
    free -h
    echo
    echo "Disk:"
    df -h /
    echo
    echo "Critical Services:"
    for service in ssh nginx auditd; do
        printf "%-12s : %s\n" "$service" "$(systemctl is-active "$service" 2>/dev/null || true)"
    done
    echo
    echo "========== WINDOWS MONITORING =========="
    echo "Received Windows reports:"
    if [[ -d "$WINDOWS_DIR" ]]; then
        find "$WINDOWS_DIR" -maxdepth 1 -type f -printf '%f\n' | sort
    else
        echo "Windows report directory not found: $WINDOWS_DIR"
    fi
    echo
    echo "Windows Security Event Report:"
    SECURITY_FILE=$(find "$WINDOWS_DIR" -maxdepth 1 -name 'windows_security_*.csv' -type f 2>/dev/null | sort | tail -n 1)
    if [[ -n "$SECURITY_FILE" ]]; then
        echo "Source: $(basename "$SECURITY_FILE")"
        echo "Event records: $(( $(wc -l < "$SECURITY_FILE") - 1 ))"
        head -n 6 "$SECURITY_FILE"
    else
        echo "No Windows Security report available."
    fi
    echo
    echo "PowerShell Event Report:"
    PS_FILE=$(find "$WINDOWS_DIR" -maxdepth 1 -name 'powershell_events_*.csv' -type f 2>/dev/null | sort | tail -n 1)
    if [[ -n "$PS_FILE" ]]; then
        echo "Source: $(basename "$PS_FILE")"
        echo "Event records: $(( $(wc -l < "$PS_FILE") - 1 ))"
    else
        echo "No PowerShell report available."
    fi
    echo
    echo "=========================================="
    echo " END OF CENTRAL MONITORING REPORT"
    echo "=========================================="
} > "$REPORT"

printf 'Central monitoring report generated: %s\n' "$REPORT"
