#!/usr/bin/env bash
# Collect Linux audit events grouped by audit key into a timestamped report.

set -u
REPORT_DIR="${REPORT_DIR:-/opt/infra-ops/reports}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT="$REPORT_DIR/audit_report_$TIMESTAMP.txt"
mkdir -p "$REPORT_DIR"

{
    echo "======================================"
    echo "   LINUX SECURITY AUDIT REPORT"
    echo "======================================"
    echo "Generated: $(date)"
    echo
    echo "---- IDENTITY CHANGES ----"
    sudo ausearch -k identity_changes -ts today -i || true
    echo
    echo "---- PRIVILEGE CHANGES ----"
    sudo ausearch -k privilege_changes -ts today -i || true
    echo
    echo "---- SSH CONFIGURATION CHANGES ----"
    sudo ausearch -k ssh_config_changes -ts today -i || true
    echo
    echo "======================================"
    echo "      END OF AUDIT REPORT"
    echo "======================================"
} > "$REPORT" 2>&1

printf 'Audit report generated: %s\n' "$REPORT"
