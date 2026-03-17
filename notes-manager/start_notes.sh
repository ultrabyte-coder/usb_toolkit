#!/bin/bash

# Стартовый скрипт для менеджера заметок
# Обходит ограничения FAT32

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMP_SCRIPT="/tmp/notes_manager_$$"

# Если запускаем с FAT32, копируем в /tmp
if [[ "$0" == *"/run/media/"* ]]; then
    cp "$SCRIPT_DIR/notes_manager.sh" "$TEMP_SCRIPT"
    chmod +x "$TEMP_SCRIPT"
    exec bash "$TEMP_SCRIPT"
fi

# Очистка при выходе
cleanup() {
    rm -f "$TEMP_SCRIPT" 2>/dev/null
}
trap cleanup EXIT

# Запуск основного скрипта
bash "$SCRIPT_DIR/notes_manager.sh"