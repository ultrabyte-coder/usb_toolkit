#!/bin/bash

# Скрипт запуска цифровых часов для USB Toolkit Launcher

# Цвета для вывода
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

# Получаем директорию скрипта
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Функция для проверки зависимостей
check_dependencies() {
    echo -e "${CYAN}🔍 Проверка зависимостей...${NC}"
    
    # Проверяем Python3
    if ! command -v python3 &> /dev/null; then
        echo -e "${RED}❌ Python3 не найден!${NC}"
        echo -e "${YELLOW}Установите Python3 и попробуйте снова.${NC}"
        return 1
    fi
    
    # Проверяем tkinter
    if ! python3 -c "import tkinter" &> /dev/null; then
        echo -e "${YELLOW}⚠️ Библиотека tkinter не найдена. Устанавливаю...${NC}"
        
        # Определяем дистрибутив и устанавливаем tkinter
        if command -v dnf &> /dev/null; then
            sudo dnf install -y python3-tkinter
        elif command -v yum &> /dev/null; then
            sudo yum install -y tkinter
        elif command -v apt &> /dev/null; then
            sudo apt update && sudo apt install -y python3-tk
        elif command -v pacman &> /dev/null; then
            sudo pacman -S --noconfirm tk
        else
            echo -e "${RED}❌ Не удалось определить пакетный менеджер!${NC}"
            echo -e "${YELLOW}Установите python3-tkinter вручную.${NC}"
            return 1
        fi
        
        # Проверяем установку
        if ! python3 -c "import tkinter" &> /dev/null; then
            echo -e "${RED}❌ Не удалось установить tkinter!${NC}"
            return 1
        fi
    fi
    
    echo -e "${GREEN}✅ Все зависимости установлены${NC}"
    return 0
}

# Функция запуска часов
run_clock() {
    echo -e "${CYAN}🕐 Запуск цифровых часов...${NC}"
    echo -e "${YELLOW}Часы появятся в правом нижнем углу экрана${NC}"
    echo -e "${YELLOW}Для закрытия нажмите Ctrl+C${NC}"
    echo
    
    cd "$SCRIPT_DIR"
    python3 digit_clock.py 2>/dev/null
}

# Главная функция
main() {
    clear
    echo -e "${CYAN}╔══════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║           🕐 ЦИФРОВЫЕ ЧАСЫ                   ║${NC}"
    echo -e "${CYAN}║        Desktop Digital Clock                 ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════╝${NC}"
    echo
    
    # Проверяем зависимости
    if ! check_dependencies; then
        echo
        echo -e "${RED}Нажмите Enter для выхода...${NC}"
        read
        return 1
    fi
    
    echo
    echo -e "${GREEN}Готов к запуску!${NC}"
    echo -e "${YELLOW}Нажмите Enter для запуска часов или Ctrl+C для отмены...${NC}"
    read
    
    # Запускаем часы
    run_clock
}

# Обработка сигналов
trap 'echo -e "\n${GREEN}👋 Часы остановлены!${NC}"; exit 0' INT TERM

# Запуск
main