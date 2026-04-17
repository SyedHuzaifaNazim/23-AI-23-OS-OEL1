#!/bin/bash

# Configuration
SOURCE_DIR="./project"
BACKUP_ROOT="./backup"
DATE_STAMP=$(date +%Y-%m-%d)
BACKUP_DIR="$BACKUP_ROOT/backup_$DATE_STAMP"
REPORT_FILE="report.txt"
LOG_FILE="cleanup.log"

# Initialization
mkdir -p "$BACKUP_DIR"
echo "--- Cleanup Started: $(date) ---" >> "$LOG_FILE"
echo "Cleanup Report - $DATE_STAMP" > "$REPORT_FILE"

# 1. Handle .tmp files (Delete files > 7 days)
echo "Deleting old .tmp files..."
find "$SOURCE_DIR" -type f -name "*.tmp" -mtime +7 -print >> "$REPORT_FILE" 2>> "$LOG_FILE" \
     -exec rm -f {} \;

# 2. Check for Space in Backup Destination
# Prevents script failure if the backup disk is full (threshold 90%)
STORAGE_USAGE=$(df "$BACKUP_ROOT" | awk 'NR==2 {print $5}' | sed 's/%//')
if [ "$STORAGE_USAGE" -gt 90 ]; then
    echo "ERROR: Backup destination is over 90% full. Aborting move." | tee -a "$LOG_FILE"
    exit 1
fi

# 3. Move old files (> 30 days) preserving structure
# We use rsync --remove-source-files to handle moves while recreating subdirs
echo "Moving files older than 30 days..."
find "$SOURCE_DIR" -type f -mtime +30 ! -name "*.tmp" > temp_move_list.txt

while IFS= read -r file; do
    # Handle permissions: attempt to take ownership or skip if fails
    if [ ! -w "$file" ]; then
        echo "PERMISSION ERROR: Cannot move $file" >> "$LOG_FILE"
        continue
    fi

    # Handle name conflicts: if file exists in backup, append timestamp
    DEST_PATH="$BACKUP_DIR/${file#$SOURCE_DIR/}"
    if [ -f "$DEST_PATH" ]; then
        DEST_PATH="${DEST_PATH}_$(date +%H%M%S)"
    fi

    mkdir -p "$(dirname "$DEST_PATH")"
    mv "$file" "$DEST_PATH" && echo "Moved: $file -> $DEST_PATH" >> "$REPORT_FILE"
done < temp_move_list.txt

# 4. Summary Statistics
TOTAL_CLEARED=$(du -sh "$BACKUP_DIR" | cut -f1)
echo "------------------------------" >> "$REPORT_FILE"
echo "Total Space Moved to Backup: $TOTAL_CLEARED" >> "$REPORT_FILE"
rm temp_move_list.txt

echo "Process Complete. Check $REPORT_FILE for details."SOURCE='/project'
BACKUP='/backup'
DATE=$(date +%Y -%m -%d)
BACKUP_DIR="$(BACKUP)/backup_$DATE"
REPORTFILE='report.txt'
LOG_FILE="cleanup.log"

mkdir -p "$BACKUP_DIR"
echo "cleanup started : $(date)" >> "$(LOGFILE)"
echo "Cleanup report $DATE" > "$REPORTFILE"

echo "deleting old .tmp files.."
find "$SOURCE" -type f -name "*.tmp" -mtime +7 -print >> "$REPORTFILE" 2 >> "$LOGFILE"  / -exec rm -f {} \;
STORAGE=$
