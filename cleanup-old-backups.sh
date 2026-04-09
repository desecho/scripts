#!/usr/bin/env bash
set -euo pipefail

BUCKET="s3://scrap-db-backups"
DIRS=("games" "githubcontrib" "movies" "shows")
MAX_AGE_MONTHS=6
DRY_RUN=false

if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
  echo "DRY RUN — no files will be deleted."
fi

cutoff=$(date -v-${MAX_AGE_MONTHS}m +%Y%m%d)
echo "Deleting backups older than $(date -v-${MAX_AGE_MONTHS}m +%Y-%m-%d)..."

delete_count=0

for dir in "${DIRS[@]}"; do
  s3cmd ls "${BUCKET}/${dir}/" | awk '{print $NF}' | while read -r f; do
    base=$(basename "$f" .sql.gz)
    datepart=$(echo "$base" | grep -oE '[0-9]{2}-[0-9]{2}-[0-9]{4}$') || continue
    day=$(echo "$datepart" | cut -d- -f1)
    month=$(echo "$datepart" | cut -d- -f2)
    year=$(echo "$datepart" | cut -d- -f3)
    file_date="${year}${month}${day}"

    if [[ "$file_date" -lt "$cutoff" ]]; then
      if $DRY_RUN; then
        echo "[dry-run] would delete $f"
      else
        s3cmd del "$f"
      fi
    fi
  done
done

echo "Done."
