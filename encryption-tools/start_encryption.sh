#!/bin/bash

# 🔐 Быстрый запуск Encryption Tools
# Этот скрипт автоматически копирует файлы в /tmp если нужно

# Цвета
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

# Получаем путь к скрипту
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAIN_SCRIPT="$SCRIPT_DIR/encryption_manager.sh"

echo -e "${CYAN}🔐 Запуск Encryption Tools...${NC}"

# Проверяем, можно ли запустить напрямую
if [[ -x "$MAIN_SCRIPT" ]]; then
    # Запускаем напрямую
    exec "$MAIN_SCRIPT"
else
    # Копируем в /tmp и запускаем
    echo -e "${GREEN}📋 Копирование в /tmp для обхода ограничений FAT32...${NC}"
    
    TMP_DIR="/tmp/encryption-tools-$$"
    mkdir -p "$TMP_DIR"
    
    # Копируем все файлы
    cp -r "$SCRIPT_DIR"/* "$TMP_DIR/"
    chmod +x "$TMP_DIR/encryption_manager.sh"
    
    # Запускаем из /tmp
    cd "$TMP_DIR"
    exec "./encryption_manager.sh"
fi