#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DB_PATH="${SAKURA_DB_PATH:-$PROJECT_DIR/data/sakura.db}"
BACKUP_DIR="$PROJECT_DIR/backups"
STAMP="$(date -u +"%Y%m%dT%H%M%SZ")"

if [ ! -f "$DB_PATH" ]; then
  echo "Database not found at $DB_PATH"
  exit 1
fi

mkdir -p "$BACKUP_DIR"
cp "$DB_PATH" "$BACKUP_DIR/sakura-$STAMP.db"
echo "Backup created: $BACKUP_DIR/sakura-$STAMP.db"
