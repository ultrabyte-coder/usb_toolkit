#!/bin/bash

# Красивый лаунчер для USB утилит
# Обходит ограничения FAT32 файловой системы

USB_DIR="$(realpath "$(dirname "$0")")"
TEMP_SCRIPT="/tmp/usb_launcher_$$"

# Цвета
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

# Копируем себя в /tmp и запускаем оттуда с правами
if [[ "$0" == *"/run/media/"* ]]; then
    cp "$0" "$TEMP_SCRIPT"
    chmod +x "$TEMP_SCRIPT"
    exec bash "$TEMP_SCRIPT" "$USB_DIR"
fi

USB_DIR="$1"

cleanup() {
    rm -f "$TEMP_SCRIPT" 2>/dev/null
}
trap cleanup EXIT

# Анимация загрузки
loading_animation() {
    local text="$1"
    local duration="$2"
    local chars="⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"
    local end_time=$((SECONDS + duration))
    
    while [ $SECONDS -lt $end_time ]; do
        for (( i=0; i<${#chars}; i++ )); do
            printf "\r${CYAN}${chars:$i:1} ${text}${NC}"
            sleep 0.1
        done
    done
    printf "\r${GREEN}✓ ${text}${NC}\n"
}

# Печать с эффектом печатной машинки
typewriter() {
    local text="$1"
    local delay="${2:-0.03}"
    for (( i=0; i<${#text}; i++ )); do
        printf "${text:$i:1}"
        sleep "$delay"
    done
    echo
}

# Красивый заголовок
show_header() {
    clear
    echo -e "${PURPLE}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                                                              ║"
    echo "║                    🚀 USB/TOOLKIT/LAUNCHER                   ║"
    echo "║                                                              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo
}

# Меню
show_menu() {
    echo -e "${WHITE}/КАТАЛОГ ПРИЛОЖЕНИЙ/:${NC}"
    echo
    echo -e "${PURPLE}░▒▓█▓▒░ ░▒▓█▓▒░ ░▒▓█▓▒░ ░▒▓█▓▒░${NC}"
    echo -e "${PURPLE}1)${NC} 🧹 </FEDORA CLEANUP TOOL/>"
    echo -e "${PURPLE}2)${NC} 🔒 </ZAPRET (требует sudo)/>"
    echo -e "${PURPLE}3)${NC} 📝 </TODO MANAGER ⚡ МЕНЕДЖЕР ЗАДАЧ/>"   
    echo -e "${YELLOW}4)${BLUE} 📋 </NOTES MANAGER ⚡ МЕНЕДЖЕР ЗАМЕТОК/>"
    echo -e "${YELLOW}5)${BLUE} 📊 </SYSTEM MONITOR ⚡ МОНИТОРИНГ СИСТЕМЫ/>"
    echo -e "${YELLOW}6)${BLUE} 🔄 </GIT MANAGER ⚡ УПРАВЛЕНИЕ GIT/>"
    echo -e "${BLUE}7)${YELLOW} 🔐 </PASSWORD MANAGER ⚡ МЕНЕДЖЕР ПАРОЛЕЙ/>"
    echo -e "${BLUE}8)${YELLOW} 🛠️  </BACKEND CONFIGURATOR ⚡ 109 КОМАНД ДЛЯ РАЗРАБОТКИ/>"
    echo -e "${BLUE}9)${YELLOW} 🔐 </ENCRYPTION TOOLS ⚡ ШИФРОВАНИЕ И ЗАЩИТА ДАННЫХ/>"
    echo -e "${GREEN}10)${PURPLE} 🕐 </DIGITAL CLOCK ⚡ ЦИФРОВЫЕ ЧАСЫ НА РАБОЧЕМ СТОЛЕ/>"
    echo -e "${GREEN}11)${PURPLE} 🌐 </INTERNET SPEED TEST ⚡ ИЗМЕРИТЕЛЬ СКОРОСТИ ИНТЕРНЕТА/>"
    echo -e "${RED}0)${RED} ❌ </EXIT/>"
    echo -e "${RED}░▒▓█▓▒░ ░▒▓█▓▒${NC}"
    echo
    echo -ne "${WHITE}/ВЫБОР ПУНКТА МЕНЮ/: ${NC}"
}



# Запуск Fedora Cleanup
run_cleanup() {
    clear
    show_header
    echo -e "${GREEN}🧹 ЗАПУСК FEDORA CLEANUP TOOL...${NC}"
    echo
    
    if [ -f "$USB_DIR/cleanup.py" ]; then
        loading_animation "ПОДГОТОВКА К ОЧИСТКЕ" 2
        echo -e "${YELLOW}ЗАПУСКАЕМ ОЧИСТКУ СИСТЕМЫ...${NC}"
        echo
        cd "$USB_DIR"
        python3 cleanup.py
        echo
        echo -e "${GREEN}✅ ОЧИСТКА ЗАВЕРШЕНА!${NC}"
    else
        echo -e "${RED}❌ ФАЙЛ cleanup.py НЕ НАЙДЕН!${NC}"
    fi
    
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Запуск Zapret
run_zapret() {
    clear
    show_header
    echo -e "${GREEN}🔒 ЗАПУСК ZAPRET...${NC}"
    echo
    
    if [ "$EUID" -ne 0 ]; then
        echo -e "${RED}❌ ТРЕБУЮТСЯ ПРАВА АДМИНИСТРАТОРА!${NC}"
        echo -e "${YELLOW}ПЕРЕЗАПУСКАЕМ С sudo...${NC}"
        echo
        sudo bash "$0" "$USB_DIR"
        return
    fi
    
    if [ -d "$USB_DIR/zapret-discord-youtube-linux" ]; then
        loading_animation "ПОДГОТОВКА ZAPRET" 3
        echo -e "${YELLOW}ЗАПУСКАЕМ ZAPRET...${NC}"
        echo
        
        # Копируем в /tmp и делаем исполняемым
        TEMP_ZAPRET="/tmp/zapret-$$"
        mkdir -p "$TEMP_ZAPRET"
        cp -r "$USB_DIR/zapret-discord-youtube-linux"/* "$TEMP_ZAPRET/"
        chmod +x "$TEMP_ZAPRET"/*.sh
        chmod +x "$TEMP_ZAPRET/nfqws" 2>/dev/null || true
        
        cd "$TEMP_ZAPRET"
        bash main_script.sh
        
        # Очистка
        rm -rf "$TEMP_ZAPRET"
        
        echo
        echo -e "${GREEN}✅ ZAPRET ЗАПУЩЕН!${NC}"
    else
        echo -e "${RED}❌ ПАПКА zapret-discord-youtube-linux НЕ НАЙДЕНА!${NC}"
    fi
    
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Запуск TODO Manager
run_todo_manager() {
    clear
    show_header
    echo -e "${GREEN}📝 ЗАПУСК TODO MANAGER...${NC}"
    echo
    
    if [ -f "$USB_DIR/todo-manager/todo.sh" ]; then
        loading_animation "ПОДГОТОВКА МЕНЕДЖЕРА ЗАДАЧ" 2
        echo -e "${YELLOW}ЗАПУСКАЕМ TODO MANAGER...${NC}"
        echo
        bash "$USB_DIR/todo-manager/todo.sh"
        echo
        echo -e "${GREEN}✅ TODO MANAGER ЗАВЕРШЕН!${NC}"
    else
        echo -e "${RED}❌ ФАЙЛ todo.sh НЕ НАЙДЕН!${NC}"
    fi
    
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Запуск Notes Manager
run_notes_manager() {
    clear
    show_header
    echo -e "${GREEN}📋 ЗАПУСК NOTES MANAGER...${NC}"
    echo
    
    if [ -f "$USB_DIR/notes-manager/notes_manager.sh" ]; then
        loading_animation "ПОДГОТОВКА МЕНЕДЖЕРА ЗАМЕТОК" 2
        echo -e "${YELLOW}ЗАПУСКАЕМ NOTES MANAGER...${NC}"
        echo
        bash "$USB_DIR/notes-manager/notes_manager.sh"
        echo
        echo -e "${GREEN}✅ NOTES MANAGER ЗАВЕРШЕН!${NC}"
    else
        echo -e "${RED}❌ ФАЙЛ notes_manager.sh НЕ НАЙДЕН!${NC}"
    fi
    
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Запуск System Monitor
run_system_monitor() {
    clear
    show_header
    echo -e "${GREEN}📊 ЗАПУСК SYSTEM MONITOR...${NC}"
    echo
    
    if [ -f "$USB_DIR/system-monitor/system_monitor.sh" ]; then
        loading_animation "ПОДГОТОВКА МОНИТОРА СИСТЕМЫ" 2
        bash "$USB_DIR/system-monitor/system_monitor.sh"
    else
        echo -e "${RED}❌ ФАЙЛ system_monitor.sh НЕ НАЙДЕН!${NC}"
        echo
        echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
        read
    fi
}



# Запуск Git Manager
run_git_manager() {
    clear
    show_header
    echo -e "${GREEN}🔄 ЗАПУСК GIT MANAGER...${NC}"
    echo
    
    if [ -f "$USB_DIR/git-manager/git_manager.sh" ]; then
        loading_animation "ПОДГОТОВКА GIT МЕНЕДЖЕРА" 2
        bash "$USB_DIR/git-manager/git_manager.sh"
    else
        echo -e "${RED}❌ ФАЙЛ git_manager.sh НЕ НАЙДЕН!${NC}"
        echo
        echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
        read
    fi
}

# Запуск Password Manager
run_password_manager() {
    clear
    show_header
    echo -e "${GREEN}🔐 ЗАПУСК PASSWORD MANAGER...${NC}"
    echo
    
    if [ -f "$USB_DIR/password-manager/password_manager.sh" ]; then
        loading_animation "ПОДГОТОВКА МЕНЕДЖЕРА ПАРОЛЕЙ" 2
        echo -e "${RED}⚠️  ВНИМАНИЕ: МАКСИМУМ 3 ПОПЫТКИ ВВОДА ПАРОЛЯ!${NC}"
        echo -e "${RED}⚠️  ПРИ ПРЕВЫШЕНИИ ВСЕ ПАРОЛИ БУДУТ УДАЛЕНЫ НАВСЕГДА!${NC}"
        echo
        bash "$USB_DIR/password-manager/password_manager.sh"
    else
        echo -e "${RED}❌ ФАЙЛ password_manager.sh НЕ НАЙДЕН!${NC}"
        echo
        echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
        read
    fi
}

# Запуск Backend Configurator
run_backend_configurator() {
    clear
    show_header
    echo -e "${GREEN}🛠️ ЗАПУСК BACKEND CONFIGURATOR...${NC}"
    echo
    
    if [ -f "$USB_DIR/backend-configurator/backend_config.sh" ]; then
        loading_animation "ПОДГОТОВКА 109 КОМАНД ДЛЯ РАЗРАБОТКИ" 2
        echo -e "${YELLOW}ЗАПУСКАЕМ BACKEND CONFIGURATOR...${NC}"
        echo
        bash "$USB_DIR/backend-configurator/backend_config.sh"
        echo
        echo -e "${GREEN}✅ BACKEND CONFIGURATOR ЗАВЕРШЕН!${NC}"
    else
        echo -e "${RED}❌ ФАЙЛ backend_config.sh НЕ НАЙДЕН!${NC}"
    fi
    
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Запуск Encryption Tools
run_encryption_tools() {
    clear
    show_header
    echo -e "${GREEN}🔐 ЗАПУСК ENCRYPTION TOOLS...${NC}"
    echo
    
    if [ -f "$USB_DIR/encryption-tools/start_encryption.sh" ]; then
        loading_animation "ПОДГОТОВКА ИНСТРУМЕНТОВ ШИФРОВАНИЯ" 2
        echo -e "${YELLOW}ЗАПУСКАЕМ ENCRYPTION TOOLS...${NC}"
        echo
        bash "$USB_DIR/encryption-tools/start_encryption.sh"
        echo
        echo -e "${GREEN}✅ ENCRYPTION TOOLS ЗАВЕРШЕН!${NC}"
    else
        echo -e "${RED}❌ ФАЙЛ start_encryption.sh НЕ НАЙДЕН!${NC}"
    fi
    
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}



# Запуск Digital Clock
run_digital_clock() {
    clear
    show_header
    echo -e "${GREEN}🕐 Запуск Digital Clock...${NC}"
    echo
    
    if [ -f "$USB_DIR/Digit_Clock/run_clock.sh" ]; then
        loading_animation "Подготовка цифровых часов" 2
        echo -e "${YELLOW}Запускаем цифровые часы...${NC}"
        echo
        bash "$USB_DIR/Digit_Clock/run_clock.sh"
        echo
        echo -e "${GREEN}✅ Часы завершены!${NC}"
    else
        echo -e "${RED}❌ Файл run_clock.sh не найден!${NC}"
    fi
    
    echo
    echo -e "${YELLOW}Нажмите Enter для продолжения...${NC}"
    read
}

# Запуск Internet Speed Test
run_speed_test() {
    clear
    show_header
    echo -e "${GREEN}🌐 Запуск Internet Speed Test...${NC}"
    echo
    
    if [ -f "$USB_DIR/qms_lib" ]; then
        loading_animation "Подготовка измерителя скорости" 2
        echo -e "${YELLOW}Копируем в /tmp для обхода ограничений FAT32...${NC}"
        cp "$USB_DIR/qms_lib" /tmp/qms_lib
        chmod +x /tmp/qms_lib
        echo
        echo -e "${CYAN}Доступные опции:${NC}"
        echo -e "${WHITE}1)${NC} Обычный тест"
        echo -e "${WHITE}2)${NC} Тест с одним сервером (-s)"
        echo -e "${WHITE}3)${NC} Показать список серверов (-L)"
        echo -e "${WHITE}4)${NC} Справка (-h)"
        echo
        echo -ne "${YELLOW}Выберите опцию (1-4): ${NC}"
        read speed_choice
        echo
        
        case $speed_choice in
            1) /tmp/qms_lib ;;
            2) /tmp/qms_lib -s ;;
            3) /tmp/qms_lib -L ;;
            4) /tmp/qms_lib -h ;;
            *) /tmp/qms_lib ;;
        esac
        
        echo
        echo -e "${GREEN}✅ Тест скорости завершен!${NC}"
        rm -f /tmp/qms_lib
    else
        echo -e "${RED}❌ Файл qms_lib не найден!${NC}"
    fi
    
    echo
    echo -e "${YELLOW}Нажмите Enter для продолжения...${NC}"
    read
}



# Главный цикл
main() {
    while true; do
        show_header
        typewriter "APPS /// USB Toolkit! ///" 0.05
        echo
        show_menu
        
        read -r choice
        
        case $choice in
            1) run_cleanup ;;
            2) run_zapret ;;
            3) run_todo_manager ;;
            4) run_notes_manager ;;
            5) run_system_monitor ;;

            6) run_git_manager ;;
            7) run_password_manager ;;
            8) run_backend_configurator ;;
            9) run_encryption_tools ;;

            10) run_digital_clock ;;
            11) run_speed_test ;;



            0) 
                clear
                echo -e "${GREEN}👋 До свидания!${NC}"
                exit 0
                ;;
            *)
                echo -e "${RED}❌ Неверный выбор! Попробуйте снова.${NC}"
                sleep 1
                ;;
        esac
    done
}

# Проверка зависимостей
check_dependencies() {
    local missing=()
    
    command -v python3 >/dev/null || missing+=("python3")
    
    if [ ${#missing[@]} -gt 0 ]; then
        echo -e "${RED}❌ Отсутствуют зависимости: ${missing[*]}${NC}"
        echo -e "${YELLOW}Установите их и попробуйте снова.${NC}"
        exit 1
    fi
}

# Запуск
check_dependencies
main