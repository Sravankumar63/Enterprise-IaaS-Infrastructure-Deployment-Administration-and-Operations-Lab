#!/usr/bin/env bash
# Generate a timestamped health report for the Ubuntu infrastructure host.

set -u
REPORT_DIR="${REPORT_DIR:-/opt/infra-ops/reports}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT="$REPORT_DIR/health_check_$TIMESTAMP.txt"
mkdir -p "$REPORT_DIR"

{
    echo "=================================="
    echo " SYSTEM HEALTH CHECK REPORT"
    echo "=================================="
    echo "Generated: $(date)"
    echo
    echo "---- CPU LOAD ----"
    uptime
    echo
    echo "---- MEMORY STATUS ----"
    free -h
    echo
    echo "---- DISK CAPACITY ----"
    df -h /
    echo
    echo "---- SSH SERVICE ----"
    systemctl is-active ssh || true
    echo
    echo "---- NGINX SERVICE ----"
    systemctl is-active nginx || true
    echo
    echo "---- FAILED SYSTEM SERVICES ----"
    systemctl --failed --no-pager || true
    echo
    echo "---- SYSTEM UPTIME ----"
    who -b
    echo
    echo "=================================="
    echo "   HEALTH CHECK COMPLETED"
    echo "=================================="
} > "$REPORT"

printf 'Health report generated: %s\n' "$REPORT"
