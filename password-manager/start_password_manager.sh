#!/bin/bash

# Быстрый запуск Password Manager

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Цвета
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}🔐 ЗАПУСК SECURE PASSWORD MANAGER...${NC}"
echo

# Запускаем менеджер паролей (FAT32 не поддерживает права выполнения)
bash "$SCRIPT_DIR/password_manager.sh"