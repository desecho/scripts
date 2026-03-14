# Scripts

Utility scripts for maintenance and ops tasks.

## cleanup-old-backups.sh

Deletes S3 database backup files older than 6 months from the `s3://scrap-db-backups` bucket. Cleans up backups in the `games`, `githubcontrib`, and `movies` directories.

Expects backup filenames ending in `DD-MM-YYYY.sql.gz`.

### Usage

```bash
# Preview what would be deleted
./cleanup-old-backups.sh --dry-run

# Delete old backups
./cleanup-old-backups.sh
```

### Requirements

- `s3cmd` configured with access to the target bucket
- macOS (uses BSD `date -v` syntax)
