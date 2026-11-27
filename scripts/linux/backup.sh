#!/usr/bin/env bash
# Create a timestamped archive of Nginx configuration and infrastructure scripts.

set -u
BACKUP_DIR="${BACKUP_DIR:-/opt/infra-ops/backups}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="$BACKUP_DIR/infra_backup_$TIMESTAMP.tar.gz"
mkdir -p "$BACKUP_DIR"

if tar -czf "$BACKUP_FILE" /etc/nginx /opt/infra-ops/scripts; then
    printf 'Backup created successfully: %s\n' "$BACKUP_FILE"
else
    echo "Backup failed" >&2
    rm -f "$BACKUP_FILE"
    exit 1
fi
