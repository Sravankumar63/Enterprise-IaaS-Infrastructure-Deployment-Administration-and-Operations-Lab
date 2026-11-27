#!/usr/bin/env bash
# Collect a timestamped Linux system inventory report.

set -u
REPORT_DIR="${REPORT_DIR:-/opt/infra-ops/reports}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT="$REPORT_DIR/system_inventory_$TIMESTAMP.txt"
mkdir -p "$REPORT_DIR"

{
    echo "=========================================="
    echo "     LINUX SYSTEM INVENTORY REPORT"
    echo "=========================================="
    echo "Generated: $(date)"
    echo
    echo "---- SYSTEM INFORMATION ----"
    hostnamectl
    echo
    echo "---- OPERATING SYSTEM ----"
    cat /etc/os-release
    echo
    echo "---- KERNEL ----"
    uname -r
    echo
    echo "---- UPTIME ----"
    uptime
    echo
    echo "---- CPU INFORMATION ----"
    lscpu
    echo
    echo "---- MEMORY USAGE ----"
    free -h
    echo
    echo "---- DISK USAGE ----"
    df -h
    echo
    echo "---- NETWORK INTERFACES ----"
    ip -brief address
    echo
    echo "---- ACTIVE SERVICES ----"
    systemctl list-units --type=service --state=running --no-pager
    echo
    echo "=========================================="
    echo "      END OF INVENTORY"
    echo "=========================================="
} > "$REPORT"

printf 'Inventory report generated: %s\n' "$REPORT"
