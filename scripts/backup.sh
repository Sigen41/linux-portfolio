#!/bin/bash

# Allow test directories to be supplied through environment variables
SOURCE_DIR="${SOURCE_DIR:-$HOME/project-data}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/backup}"

LOG_FILE="$BACKUP_DIR/backup.log"
DATE=$(date '+%Y-%m-%d_%H-%M-%S')

BACKUP_FILE="$BACKUP_DIR/project-data-$DATE.tar.gz"
TEMP_FILE="$BACKUP_FILE.tmp"

# Log a timestamped message
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

# Create backup directory if necessary
if ! mkdir -p "$BACKUP_DIR"; then
    echo "Unable to create backup directory"
    exit 1
fi

# Confirm source directory exists
if [ ! -d "$SOURCE_DIR" ]; then
    log_message "FAIL - Source directory does not exist: $SOURCE_DIR"
    exit 1
fi

# Create compressed backup
if tar -czf "$TEMP_FILE" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"; then

    # Rename temporary archive to final filename
    if mv "$TEMP_FILE" "$BACKUP_FILE"; then
        log_message "SUCCESS - Backup created: $BACKUP_FILE"
    else
        rm -f "$TEMP_FILE"
        log_message "FAIL - Could not move temporary backup into place"
        exit 1
    fi

else

    rm -f "$TEMP_FILE"
    log_message "FAIL - Backup creation failed"
    exit 1

fi

# Find backups beyond the newest seven
mapfile -t OLD_BACKUPS < <(
    find "$BACKUP_DIR" -maxdepth 1 -type f \
        -name 'project-data-*.tar.gz' \
        -printf '%f\n' |
    sort -r |
    tail -n +8
)

# Remove older backups
for backup in "${OLD_BACKUPS[@]}"; do

    if rm -- "$BACKUP_DIR/$backup"; then
        log_message "SUCCESS - Old backup removed: $backup"
    else
        log_message "FAIL - Could not remove old backup: $backup"
        exit 1
    fi

done

exit 0
