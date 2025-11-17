#!/bin/bash

LOG_DIR="/var/log"
BACKUP_DIR="/backup/logs"
ACTION_LOG="/backup/logs/cleanup_log_actions.txt"

DATE=$(date +"%Y-%m-%d_%H-%M-%S")

echo "===== Limpieza iniciada: $DATE =====" >> "$ACTION_LOG"

FILES=$(find "$LOG_DIR" -type f -mtime +7)

if [ -z "$FILES" ]; then
    echo "No se encontraron logs antiguos." >> "$ACTION_LOG"
    exit 0
fi

for FILE in $FILES; do
    BASENAME=$(basename "$FILE")
    ARCHIVE="${BACKUP_DIR}/${BASENAME}_${DATE}.tar.gz"

    # Comprimir archivo
    tar -czf "$ARCHIVE" "$FILE"

    if [ $? -eq 0 ]; then
        echo "Comprimido: $FILE -> $ARCHIVE" >> "$ACTION_LOG"
        rm "$FILE"
        echo "Eliminado: $FILE" >> "$ACTION_LOG"
    else
        echo "ERROR: No se pudo comprimir $FILE" >> "$ACTION_LOG"
    fi
done

echo "===== Limpieza finalizada: $DATE =====" >> "$ACTION_LOG"
echo "" >> "$ACTION_LOG"
