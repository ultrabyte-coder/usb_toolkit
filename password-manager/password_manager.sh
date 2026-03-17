#!/bin/bash

# 🔐 Secure Password Manager
# Зашифрованное хранение паролей с защитой от взлома

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PASSWORDS_FILE="$SCRIPT_DIR/passwords.enc"
ATTEMPTS_FILE="$SCRIPT_DIR/.attempts"
MAX_ATTEMPTS=3

# Цвета
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

# Проверка зависимостей
check_dependencies() {
    local missing=()
    command -v openssl >/dev/null || missing+=("openssl")
    
    if [ ${#missing[@]} -gt 0 ]; then
        echo -e "${RED}❌ ОТСУТСТВУЮТ ЗАВИСИМОСТИ: ${missing[*]}${NC}"
        echo -e "${YELLOW}УСТАНОВИТЕ: sudo dnf install openssl${NC}"
        exit 1
    fi
}

# Красивый заголовок
show_header() {
    clear
    echo -e "${PURPLE}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                                                              ║"
    echo "║                    🔐 PASSWORD MANAGER                       ║"
    echo "║                     Secure & Encrypted                       ║"
    echo "║                                                              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo
}

# Получить количество попыток
get_attempts() {
    if [ -f "$ATTEMPTS_FILE" ]; then
        cat "$ATTEMPTS_FILE" 2>/dev/null || echo "0"
    else
        echo "0"
    fi
}

# Увеличить счетчик попыток
increment_attempts() {
    local attempts=$(get_attempts)
    attempts=$((attempts + 1))
    echo "$attempts" > "$ATTEMPTS_FILE"
    echo "$attempts"
}

# Сбросить счетчик попыток
reset_attempts() {
    rm -f "$ATTEMPTS_FILE"
}

# Самоуничтожение при превышении попыток
self_destruct() {
    echo -e "${RED}💥 КРИТИЧЕСКАЯ ОШИБКА БЕЗОПАСНОСТИ!${NC}"
    echo -e "${RED}ПРЕВЫШЕНО МАКСИМАЛЬНОЕ КОЛИЧЕСТВО ПОПЫТОК ВХОДА!${NC}"
    echo
    echo -e "${YELLOW}ИНИЦИИРУЕТСЯ ПРОТОКОЛ САМОУНИЧТОЖЕНИЯ...${NC}"
    
    # Анимация самоуничтожения
    for i in {5..1}; do
        echo -ne "${RED}🔥 УНИЧТОЖЕНИЕ ЧЕРЕЗ $i СЕКУНД...${NC}\r"
        sleep 1
    done
    echo
    
    # Удаляем все файлы с паролями
    rm -f "$PASSWORDS_FILE" "$ATTEMPTS_FILE" 2>/dev/null
    
    echo -e "${RED}💀 ВСЕ ПАРОЛИ УНИЧТОЖЕНЫ НАВСЕГДА!${NC}"
    echo -e "${RED}БАЗА ДАННЫХ ПАРОЛЕЙ ПОЛНОСТЬЮ УДАЛЕНА.${NC}"
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ВЫХОДА...${NC}"
    read
    exit 1
}

# Проверка мастер-пароля
verify_master_password() {
    local attempts=$(get_attempts)
    local remaining=$((MAX_ATTEMPTS - attempts))
    
    if [ $attempts -ge $MAX_ATTEMPTS ]; then
        self_destruct
    fi
    
    echo -e "${YELLOW}🔒 ВВЕДИТЕ МАСТЕР-ПАРОЛЬ${NC}"
    if [ $attempts -gt 0 ]; then
        echo -e "${RED}⚠️  НЕВЕРНЫХ ПОПЫТОК: $attempts/$MAX_ATTEMPTS${NC}"
        echo -e "${RED}⚠️  ОСТАЛОСЬ ПОПЫТОК: $remaining${NC}"
    fi
    echo -ne "${CYAN}ПАРОЛЬ: ${NC}"
    read -s master_password
    echo
    
    # Проверяем пароль
    if [ -f "$PASSWORDS_FILE" ]; then
        openssl enc -aes-256-cbc -d -a -salt -in "$PASSWORDS_FILE" -pass pass:"$master_password" >/dev/null 2>&1
        if [ $? -ne 0 ]; then
            attempts=$(increment_attempts)
            remaining=$((MAX_ATTEMPTS - attempts))
            
            echo -e "${RED}❌ НЕВЕРНЫЙ МАСТЕР-ПАРОЛЬ!${NC}"
            
            if [ $attempts -ge $MAX_ATTEMPTS ]; then
                self_destruct
            else
                echo -e "${RED}⚠️  ПОПЫТКА $attempts/$MAX_ATTEMPTS${NC}"
                echo -e "${RED}⚠️  ОСТАЛОСЬ ПОПЫТОК: $remaining${NC}"
                echo
                echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПОВТОРА...${NC}"
                read
                verify_master_password
                return
            fi
        fi
    fi
    
    # Пароль верный
    reset_attempts
    echo -e "${GREEN}✅ ДОСТУП РАЗРЕШЕН!${NC}"
    sleep 1
}

# Создание нового мастер-пароля
create_master_password() {
    echo -e "${CYAN}🔐 СОЗДАНИЕ НОВОГО МАСТЕР-ПАРОЛЯ${NC}"
    echo -e "${YELLOW}⚠️ ЗАПОМНИТЕ ЕГО! ВОССТАНОВЛЕНИЕ НЕВОЗМОЖНО!${NC}"
    echo
    
    while true; do
        echo -ne "${CYAN}ВВЕДИТЕ МАСТЕР-ПАРОЛЬ: ${NC}"
        read -s password1
        echo
        
        if [ ${#password1} -lt 1 ]; then
            echo -e "${RED}❌ ПАРОЛЬ НЕ МОЖЕТ БЫТЬ ПУСТЫМ!${NC}"
            continue
        fi
        
        echo -ne "${CYAN}ПОВТОРИТЕ МАСТЕР-ПАРОЛЬ: ${NC}"
        read -s password2
        echo
        
        if [ "$password1" = "$password2" ]; then
            master_password="$password1"
            echo -e "${GREEN}✅ МАСТЕР-ПАРОЛЬ СОЗДАН!${NC}"
            
            # Создаем пустой зашифрованный файл
            echo "# Encrypted Password Database" | openssl enc -aes-256-cbc -a -salt -pass pass:"$master_password" > "$PASSWORDS_FILE"
            break
        else
            echo -e "${RED}❌ ПАРОЛИ НЕ СОВПАДАЮТ!${NC}"
        fi
    done
}

# Расшифровка базы данных
decrypt_database() {
    if [ ! -f "$PASSWORDS_FILE" ]; then
        echo "# Encrypted Password Database"
        return
    fi
    
    openssl enc -aes-256-cbc -d -a -salt -in "$PASSWORDS_FILE" -pass pass:"$master_password" 2>/dev/null
}

# Шифрование базы данных
encrypt_database() {
    local data="$1"
    echo "$data" | openssl enc -aes-256-cbc -a -salt -pass pass:"$master_password" > "$PASSWORDS_FILE"
}

# Добавить пароль
add_password() {
    echo -e "${GREEN}➕ ДОБАВЛЕНИЕ НОВОГО ПАРОЛЯ${NC}"
    echo
    
    echo -ne "${CYAN}НАЗВАНИЕ СЕРВИСА: ${NC}"
    read service
    echo -ne "${CYAN}ЛОГИН/EMAIL: ${NC}"
    read username
    echo -ne "${CYAN}ПАРОЛЬ: ${NC}"
    read -s password
    echo
    echo -ne "${CYAN}URL (опционально): ${NC}"
    read url
    echo -ne "${CYAN}ЗАМЕТКИ (опционально): ${NC}"
    read notes
    
    # Получаем текущую базу
    local database=$(decrypt_database)
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    # Добавляем новую запись
    local new_entry="
[ENTRY]
Service: $service
Username: $username
Password: $password
URL: $url
Notes: $notes
Created: $timestamp
---"
    
    # Сохраняем обновленную базу
    encrypt_database "$database$new_entry"
    
    echo -e "${GREEN}✅ ПАРОЛЬ ДОБАВЛЕН!${NC}"
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Просмотр паролей
view_passwords() {
    echo -e "${BLUE}👁️ ПРОСМОТР СОХРАНЕННЫХ ПАРОЛЕЙ${NC}"
    echo
    
    local database=$(decrypt_database)
    
    if [ -z "$database" ] || [ "$database" = "# Encrypted Password Database" ]; then
        echo -e "${YELLOW}📝 БАЗА ДАННЫХ ПУСТА${NC}"
        echo
        echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
        read
        return
    fi
    
    # Парсим и отображаем записи с номерами
    local entries=()
    local entry_num=1
    local current_entry=""
    local in_entry=false
    
    while IFS= read -r line; do
        if [[ "$line" == "[ENTRY]" ]]; then
            if [ "$in_entry" = true ] && [ -n "$current_entry" ]; then
                entries+=("$current_entry")
            fi
            current_entry="[ENTRY]"
            in_entry=true
            echo -e "${PURPLE}═══ ЗАПИСЬ #$entry_num ═══${NC}"
            entry_num=$((entry_num + 1))
        elif [ "$in_entry" = true ]; then
            current_entry+="\n$line"
            if [[ "$line" == "Service:"* ]]; then
                echo -e "${WHITE}🏢 СЕРВИС:${NC} ${line#Service: }"
            elif [[ "$line" == "Username:"* ]]; then
                echo -e "${WHITE}👤 ЛОГИН:${NC} ${line#Username: }"
            elif [[ "$line" == "Password:"* ]]; then
                echo -e "${WHITE}🔑 ПАРОЛЬ:${NC} ${line#Password: }"
            elif [[ "$line" == "URL:"* ]] && [ "${line#URL: }" != "" ]; then
                echo -e "${WHITE}🌐 URL:${NC} ${line#URL: }"
            elif [[ "$line" == "Notes:"* ]] && [ "${line#Notes: }" != "" ]; then
                echo -e "${WHITE}📝 ЗАМЕТКИ:${NC} ${line#Notes: }"
            elif [[ "$line" == "Created:"* ]]; then
                echo -e "${WHITE}📅 СОЗДАНО:${NC} ${line#Created: }"
            elif [[ "$line" == "---" ]]; then
                echo
                in_entry=false
            fi
        fi
    done <<< "$database"
    
    if [ "$in_entry" = true ] && [ -n "$current_entry" ]; then
        entries+=("$current_entry")
    fi
    
    echo
    echo -e "${WHITE}ДЕЙСТВИЯ:${NC}"
    echo -e "${GREEN}e)${NC} ✏️ РЕДАКТИРОВАТЬ ЗАПИСЬ"
    echo -e "${GREEN}d)${NC} 🗑️ УДАЛИТЬ ЗАПИСЬ"
    echo -e "${GREEN}0)${NC} ⬅️ НАЗАД"
    echo -ne "${YELLOW}ВАШ ВЫБОР: ${NC}"
    read choice
    
    case $choice in
        e|E) 
            local entry_count=$(echo "$database" | grep -c "\[ENTRY\]")
            edit_password_entry_new "$database" "$entry_count"
            ;;
        d|D) 
            local entry_count=$(echo "$database" | grep -c "\[ENTRY\]")
            delete_password_entry_new "$database" "$entry_count"
            ;;
        0) return ;;
        *) 
            echo -e "${RED}❌ НЕВЕРНЫЙ ВЫБОР!${NC}"
            sleep 1
            view_passwords
            ;;
    esac
}

# Поиск паролей
search_passwords() {
    echo -e "${CYAN}🔍 ПОИСК ПАРОЛЕЙ${NC}"
    echo
    echo -ne "${CYAN}ВВЕДИТЕ ПОИСКОВЫЙ ЗАПРОС: ${NC}"
    read query
    
    if [ -z "$query" ]; then
        echo -e "${RED}❌ ПУСТОЙ ЗАПРОС!${NC}"
        return
    fi
    
    local database=$(decrypt_database)
    
    echo
    echo -e "${YELLOW}РЕЗУЛЬТАТЫ ПОИСКА ДЛЯ: \"$query\"${NC}"
    echo
    
    # Поиск по базе данных
    echo "$database" | grep -i -A 10 -B 1 "$query" | while IFS= read -r line; do
        if [[ "$line" == "[ENTRY]" ]]; then
            echo -e "${PURPLE}═══ НАЙДЕННАЯ ЗАПИСЬ ═══${NC}"
        elif [[ "$line" == "Service:"* ]]; then
            echo -e "${WHITE}🏢 СЕРВИС:${NC} ${line#Service: }"
        elif [[ "$line" == "Username:"* ]]; then
            echo -e "${WHITE}👤 ЛОГИН:${NC} ${line#Username: }"
        elif [[ "$line" == "Password:"* ]]; then
            echo -e "${WHITE}🔑 ПАРОЛЬ:${NC} ${line#Password: }"
        elif [[ "$line" == "URL:"* ]] && [ "${line#URL: }" != "" ]; then
            echo -e "${WHITE}🌐 URL:${NC} ${line#URL: }"
        elif [[ "$line" == "---" ]]; then
            echo
        fi
    done
    
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Генератор паролей
generate_password() {
    echo -e "${CYAN}🎲 ГЕНЕРАТОР БЕЗОПАСНЫХ ПАРОЛЕЙ${NC}"
    echo
    
    echo -e "${YELLOW}КОЛИЧЕСТВО СИМВОЛОВ В ПАРОЛЕ (минимум 8, максимум 64):${NC}"
    echo -ne "${CYAN}ВВЕДИТЕ ЧИСЛО ОТ 8 ДО 64 (Enter = 16): ${NC}"
    read length
    
    # Проверка длины
    if [ -z "$length" ]; then
        length=16
        echo -e "${GREEN}✅ ИСПОЛЬЗУЕМ ДЛИНУ ПО УМОЛЧАНИЮ: 16 СИМВОЛОВ${NC}"
    elif ! [[ "$length" =~ ^[0-9]+$ ]]; then
        length=16
        echo -e "${RED}❌ ОШИБКА: НУЖНО ВВОДИТЬ ТОЛЬКО ЧИСЛА ОТ 8 ДО 64!${NC}"
        echo -e "${RED}ИСПОЛЬЗУЕМ 16 СИМВОЛОВ ПО УМОЛЧАНИЮ${NC}"
    elif [ "$length" -lt 8 ]; then
        length=16
        echo -e "${RED}❌ ОШИБКА: МИНИМАЛЬНАЯ ДЛИНА ПАРОЛЯ 8 СИМВОЛОВ!${NC}"
        echo -e "${RED}ИСПОЛЬЗУЕМ 16 СИМВОЛОВ ПО УМОЛЧАНИЮ${NC}"
    elif [ "$length" -gt 64 ]; then
        length=16
        echo -e "${RED}❌ ОШИБКА: МАКСИМАЛЬНАЯ ДЛИНА ПАРОЛЯ 64 СИМВОЛА!${NC}"
        echo -e "${RED}ИСПОЛЬЗУЕМ 16 СИМВОЛОВ ПО УМОЛЧАНИЮ${NC}"
    else
        echo -e "${GREEN}✅ БУДЕМ ГЕНЕРИРОВАТЬ ПАРОЛЬ ИЗ $length СИМВОЛОВ${NC}"
    fi
    
    echo
    echo -e "${WHITE}ВЫБЕРИТЕ СИМВОЛЫ ДЛЯ ГЕНЕРАЦИИ:${NC}"
    echo -e "${GREEN}1)${NC} ТОЛЬКО БУКВЫ И ЦИФРЫ (безопасно для любых сайтов)"
    echo -e "${GREEN}2)${NC} БУКВЫ, ЦИФРЫ И СИМВОЛЫ (максимальная безопасность)"
    echo -ne "${CYAN}ВАШ ВЫБОР (1-2): ${NC}"
    read choice
    
    local charset=""
    case $choice in
        1) charset="A-Za-z0-9" ;;
        2) charset="A-Za-z0-9!@#$%^&*()_+-=[]{}|;:,.<>?" ;;
        *) charset="A-Za-z0-9" ;;
    esac
    
    # Генерируем пароль
    local password=$(tr -dc "$charset" < /dev/urandom | head -c "$length")
    
    echo
    echo -e "${GREEN}🔑 СГЕНЕРИРОВАННЫЙ ПАРОЛЬ:${NC}"
    echo -e "${WHITE}$password${NC}"
    echo
    echo -e "${YELLOW}💡 СКОПИРУЙТЕ ПАРОЛЬ И СОХРАНИТЕ ЕГО В МЕНЕДЖЕРЕ${NC}"
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Экспорт базы данных
export_database() {
    echo -e "${CYAN}📤 ЭКСПОРТ БАЗЫ ДАННЫХ${NC}"
    echo
    
    local export_dir=""
    
    # Пробуем использовать zenity для выбора папки
    if command -v zenity >/dev/null 2>&1; then
        echo -e "${YELLOW}ОТКРЫВАЕМ ДИАЛОГ ВЫБОРА ПАПКИ...${NC}"
        export_dir=$(zenity --file-selection --directory --title="ВЫБЕРИТЕ ПАПКУ ДЛЯ СОХРАНЕНИЯ" 2>/dev/null)
    elif command -v kdialog >/dev/null 2>&1; then
        echo -e "${YELLOW}ОТКРЫВАЕМ ДИАЛОГ ВЫБОРА ПАПКИ...${NC}"
        export_dir=$(kdialog --getexistingdirectory ~ "ВЫБЕРИТЕ ПАПКУ ДЛЯ СОХРАНЕНИЯ" 2>/dev/null)
    fi
    
    # Если диалог не сработал или отменен
    if [ -z "$export_dir" ]; then
        export_dir="$HOME"
        echo -e "${YELLOW}ИСПОЛЬЗУЕМ ДОМАШНЮЮ ПАПКУ: $export_dir${NC}"
    else
        echo -e "${GREEN}ВЫБРАНА ПАПКА: $export_dir${NC}"
    fi
    
    local database=$(decrypt_database)
    local export_file="$export_dir/passwords_export_$(date +%Y%m%d_%H%M%S).txt"
    
    echo "$database" > "$export_file"
    
    echo -e "${GREEN}✅ БАЗА ДАННЫХ ЭКСПОРТИРОВАНА В:${NC}"
    echo -e "${WHITE}$export_file${NC}"
    echo
    echo -e "${RED}⚠️  ВНИМАНИЕ: ФАЙЛ НЕ ЗАШИФРОВАН!${NC}"
    echo -e "${RED}⚠️  УДАЛИТЕ ЕГО ПОСЛЕ ИСПОЛЬЗОВАНИЯ!${NC}"
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Импорт базы данных
import_database() {
    echo -e "${CYAN}📥 ИМПОРТ БАЗЫ ДАННЫХ${NC}"
    echo
    
    local import_file=""
    
    # Пробуем использовать zenity для выбора файла
    if command -v zenity >/dev/null 2>&1; then
        echo -e "${YELLOW}ОТКРЫВАЕМ ДИАЛОГ ВЫБОРА ФАЙЛА...${NC}"
        import_file=$(zenity --file-selection --title="ВЫБЕРИТЕ ФАЙЛ passwords_export_*.txt" --file-filter="Файлы экспорта | passwords_export_*.txt" --file-filter="Все файлы | *" 2>/dev/null)
    elif command -v kdialog >/dev/null 2>&1; then
        echo -e "${YELLOW}ОТКРЫВАЕМ ДИАЛОГ ВЫБОРА ФАЙЛА...${NC}"
        import_file=$(kdialog --getopenfilename ~ "passwords_export_*.txt|Файлы экспорта (passwords_export_*.txt)" 2>/dev/null)
    fi
    
    if [ -z "$import_file" ]; then
        echo -e "${YELLOW}ИМПОРТ ОТМЕНЕН${NC}"
        echo
        echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
        read
        return
    fi
    
    if [ ! -f "$import_file" ]; then
        echo -e "${RED}❌ ФАЙЛ НЕ НАЙДЕН: $import_file${NC}"
        echo
        echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
        read
        return
    fi
    
    echo -e "${GREEN}ВЫБРАН ФАЙЛ: $import_file${NC}"
    echo
    echo -e "${RED}⚠️  ВНИМАНИЕ: ТЕКУЩАЯ БАЗА БУДЕТ ПОЛНОСТЬЮ ЗАМЕНЕНА!${NC}"
    echo -ne "${RED}ПОДТВЕРДИТЕ ИМПОРТ (y/N): ${NC}"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        local imported_data=$(cat "$import_file")
        encrypt_database "$imported_data"
        echo -e "${GREEN}✅ БАЗА ДАННЫХ УСПЕШНО ИМПОРТИРОВАНА!${NC}"
    else
        echo -e "${YELLOW}ИМПОРТ ОТМЕНЕН${NC}"
    fi
    
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Редактирование записи
edit_password_entry_new() {
    local database="$1"
    local total_entries="$2"
    
    if [ "$total_entries" -eq 0 ]; then
        echo -e "${RED}❌ НЕТ ЗАПИСЕЙ ДЛЯ РЕДАКТИРОВАНИЯ!${NC}"
        return
    fi
    
    echo -e "${CYAN}✏️ РЕДАКТИРОВАНИЕ ЗАПИСИ${NC}"
    echo -ne "${CYAN}НОМЕР ЗАПИСИ ДЛЯ РЕДАКТИРОВАНИЯ (1-$total_entries): ${NC}"
    read entry_num
    
    if ! [[ "$entry_num" =~ ^[0-9]+$ ]] || [ "$entry_num" -lt 1 ] || [ "$entry_num" -gt "$total_entries" ]; then
        echo -e "${RED}❌ НЕВЕРНЫЙ НОМЕР ЗАПИСИ!${NC}"
        sleep 1
        return
    fi
    
    # Извлекаем данные напрямую из базы
    local current_entry=0
    local service="" username="" password="" url="" notes=""
    local in_target_entry=false
    
    while IFS= read -r line; do
        if [[ "$line" == "[ENTRY]" ]]; then
            current_entry=$((current_entry + 1))
            if [ $current_entry -eq $entry_num ]; then
                in_target_entry=true
            else
                in_target_entry=false
            fi
        elif [ "$in_target_entry" = true ]; then
            if [[ "$line" == "Service:"* ]]; then
                service="${line#Service: }"
            elif [[ "$line" == "Username:"* ]]; then
                username="${line#Username: }"
            elif [[ "$line" == "Password:"* ]]; then
                password="${line#Password: }"
            elif [[ "$line" == "URL:"* ]]; then
                url="${line#URL: }"
            elif [[ "$line" == "Notes:"* ]]; then
                notes="${line#Notes: }"
            elif [[ "$line" == "---" ]]; then
                break
            fi
        fi
    done <<< "$database"
    
    echo
    echo -e "${WHITE}ТЕКУЩИЕ ДАННЫЕ:${NC}"
    echo -e "${WHITE}СЕРВИС:${NC} $service"
    echo -e "${WHITE}ЛОГИН:${NC} $username"
    echo -e "${WHITE}ПАРОЛЬ:${NC} $password"
    echo -e "${WHITE}URL:${NC} $url"
    echo -e "${WHITE}ЗАМЕТКИ:${NC} $notes"
    echo
    
    echo -e "${YELLOW}ВВЕДИТЕ НОВЫЕ ДАННЫЕ (Enter = оставить без изменений):${NC}"
    
    echo -ne "${CYAN}НОВЫЙ СЕРВИС [$service]: ${NC}"
    read new_service
    [ "$new_service" = "" ] && new_service="$service"
    
    echo -ne "${CYAN}НОВЫЙ ЛОГИН [$username]: ${NC}"
    read new_username
    [ "$new_username" = "" ] && new_username="$username"
    
    echo -ne "${CYAN}НОВЫЙ ПАРОЛЬ [$password]: ${NC}"
    read -s new_password
    echo
    [ "$new_password" = "" ] && new_password="$password"
    
    echo -ne "${CYAN}НОВЫЙ URL [$url]: ${NC}"
    read new_url
    [ "$new_url" = "" ] && new_url="$url"
    
    echo -ne "${CYAN}НОВЫЕ ЗАМЕТКИ [$notes]: ${NC}"
    read new_notes
    [ "$new_notes" = "" ] && new_notes="$notes"
    
    # Удаляем старую запись и добавляем новую
    database=$(decrypt_database)
    local new_database=""
    local skip_entry=false
    local entry_count=0
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    while IFS= read -r line; do
        if [[ "$line" == "[ENTRY]" ]]; then
            entry_count=$((entry_count + 1))
            if [ $entry_count -eq $entry_num ]; then
                skip_entry=true
                # Добавляем обновленную запись
                new_database+="[ENTRY]\n"
                new_database+="Service: $new_service\n"
                new_database+="Username: $new_username\n"
                new_database+="Password: $new_password\n"
                new_database+="URL: $new_url\n"
                new_database+="Notes: $new_notes\n"
                new_database+="Created: $timestamp\n"
                new_database+="---\n"
            else
                skip_entry=false
                new_database+="$line\n"
            fi
        elif [[ "$line" == "---" ]]; then
            if [ "$skip_entry" = true ]; then
                skip_entry=false
            else
                new_database+="$line\n"
            fi
        elif [ "$skip_entry" = false ]; then
            new_database+="$line\n"
        fi
    done <<< "$database"
    
    encrypt_database "$(echo -e "$new_database")"
    
    echo -e "${GREEN}✅ ЗАПИСЬ ОБНОВЛЕНА!${NC}"
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Удаление записи
delete_password_entry_new() {
    local database="$1"
    local total_entries="$2"
    
    if [ "$total_entries" -eq 0 ]; then
        echo -e "${RED}❌ НЕТ ЗАПИСЕЙ ДЛЯ УДАЛЕНИЯ!${NC}"
        return
    fi
    
    echo -e "${RED}🗑️ УДАЛЕНИЕ ЗАПИСИ${NC}"
    echo -ne "${CYAN}НОМЕР ЗАПИСИ ДЛЯ УДАЛЕНИЯ (1-$total_entries): ${NC}"
    read entry_num
    
    if ! [[ "$entry_num" =~ ^[0-9]+$ ]] || [ "$entry_num" -lt 1 ] || [ "$entry_num" -gt "$total_entries" ]; then
        echo -e "${RED}❌ НЕВЕРНЫЙ НОМЕР ЗАПИСИ!${NC}"
        sleep 1
        return
    fi
    
    echo
    echo -e "${RED}⚠️  ВНИМАНИЕ: ВЫ СОБИРАЕТЕСЬ УДАЛИТЬ ЗАПИСЬ #$entry_num${NC}"
    echo
    echo -ne "${RED}ПОДТВЕРДИТЕ УДАЛЕНИЕ (y/N): ${NC}"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        local new_database=""
        local skip_entry=false
        local entry_count=0
        
        while IFS= read -r line; do
            if [[ "$line" == "[ENTRY]" ]]; then
                entry_count=$((entry_count + 1))
                if [ $entry_count -eq $entry_num ]; then
                    skip_entry=true
                else
                    skip_entry=false
                    new_database+="$line\n"
                fi
            elif [[ "$line" == "---" ]]; then
                if [ "$skip_entry" = true ]; then
                    skip_entry=false
                else
                    new_database+="$line\n"
                fi
            elif [ "$skip_entry" = false ]; then
                new_database+="$line\n"
            fi
        done <<< "$database"
        
        encrypt_database "$(echo -e "$new_database")"
        
        echo -e "${GREEN}✅ ЗАПИСЬ УДАЛЕНА!${NC}"
    else
        echo -e "${YELLOW}УДАЛЕНИЕ ОТМЕНЕНО${NC}"
    fi
    
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Удаление записи (старая версия)
delete_password_entry() {
    local entries=("$@")
    
    if [ ${#entries[@]} -eq 0 ]; then
        echo -e "${RED}❌ НЕТ ЗАПИСЕЙ ДЛЯ УДАЛЕНИЯ!${NC}"
        return
    fi
    
    echo -e "${RED}🗑️ УДАЛЕНИЕ ЗАПИСИ${NC}"
    echo -ne "${CYAN}НОМЕР ЗАПИСИ ДЛЯ УДАЛЕНИЯ (1-${#entries[@]}): ${NC}"
    read entry_num
    
    if ! [[ "$entry_num" =~ ^[0-9]+$ ]] || [ "$entry_num" -lt 1 ] || [ "$entry_num" -gt ${#entries[@]} ]; then
        echo -e "${RED}❌ НЕВЕРНЫЙ НОМЕР ЗАПИСИ!${NC}"
        sleep 1
        return
    fi
    
    local selected_entry="${entries[$((entry_num-1))]}"
    local service=$(echo -e "$selected_entry" | grep "^Service:" | cut -d' ' -f2-)
    
    echo
    echo -e "${RED}⚠️  ВНИМАНИЕ: ВЫ СОБИРАЕТЕСЬ УДАЛИТЬ ЗАПИСЬ:${NC}"
    echo -e "${WHITE}Сервис:${NC} $service"
    echo
    echo -ne "${RED}ПОДТВЕРДИТЕ УДАЛЕНИЕ (y/N): ${NC}"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        # Удаляем запись
        local database=$(decrypt_database)
        local new_database=""
        local skip_entry=false
        local entry_count=0
        
        while IFS= read -r line; do
            if [[ "$line" == "[ENTRY]" ]]; then
                entry_count=$((entry_count + 1))
                if [ $entry_count -eq $entry_num ]; then
                    skip_entry=true
                else
                    skip_entry=false
                    new_database+="$line\n"
                fi
            elif [ "$skip_entry" = false ]; then
                new_database+="$line\n"
            fi
        done <<< "$database"
        
        encrypt_database "$(echo -e "$new_database")"
        
        echo -e "${GREEN}✅ ЗАПИСЬ УДАЛЕНА!${NC}"
    else
        echo -e "${YELLOW}УДАЛЕНИЕ ОТМЕНЕНО${NC}"
    fi
    
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Смена мастер-пароля
change_master_password() {
    echo -e "${CYAN}🔐 СМЕНА МАСТЕР-ПАРОЛЯ${NC}"
    echo
    
    echo -ne "${CYAN}ВВЕДИТЕ ТЕКУЩИЙ МАСТЕР-ПАРОЛЬ: ${NC}"
    read -s current_password
    echo
    
    # Проверяем текущий пароль
    openssl enc -aes-256-cbc -d -a -salt -in "$PASSWORDS_FILE" -pass pass:"$current_password" >/dev/null 2>&1
    if [ $? -ne 0 ]; then
        echo -e "${RED}❌ НЕВЕРНЫЙ ТЕКУЩИЙ ПАРОЛЬ!${NC}"
        echo
        echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
        read
        return
    fi
    
    # Ввод нового пароля
    while true; do
        echo -ne "${CYAN}ВВЕДИТЕ НОВЫЙ МАСТЕР-ПАРОЛЬ: ${NC}"
        read -s new_password1
        echo
        
        if [ ${#new_password1} -lt 1 ]; then
            echo -e "${RED}❌ ПАРОЛЬ НЕ МОЖЕТ БЫТЬ ПУСТЫМ!${NC}"
            continue
        fi
        
        echo -ne "${CYAN}ПОВТОРИТЕ НОВЫЙ МАСТЕР-ПАРОЛЬ: ${NC}"
        read -s new_password2
        echo
        
        if [ "$new_password1" = "$new_password2" ]; then
            break
        else
            echo -e "${RED}❌ ПАРОЛИ НЕ СОВПАДАЮТ!${NC}"
        fi
    done
    
    # Перешифровываем базу с новым паролем
    local database_content=$(openssl enc -aes-256-cbc -d -a -salt -in "$PASSWORDS_FILE" -pass pass:"$current_password")
    echo "$database_content" | openssl enc -aes-256-cbc -a -salt -pass pass:"$new_password1" > "$PASSWORDS_FILE"
    
    # Обновляем глобальную переменную
    master_password="$new_password1"
    
    echo -e "${GREEN}✅ МАСТЕР-ПАРОЛЬ УСПЕШНО ИЗМЕНЕН!${NC}"
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Меню
show_menu() {
    echo -e "${WHITE}ВЫБЕРИТЕ ДЕЙСТВИЕ:${NC}"
    echo
    echo -e "${GREEN}1)${NC} ➕ ДОБАВИТЬ НОВЫЙ ПАРОЛЬ"
    echo -e "${GREEN}2)${NC} 👁️ ПРОСМОТРЕТЬ ВСЕ ПАРОЛИ"
    echo -e "${GREEN}3)${NC} 🔍 НАЙТИ ПАРОЛЬ"
    echo -e "${GREEN}4)${NC} 🎲 ГЕНЕРАТОР ПАРОЛЕЙ"
    echo -e "${GREEN}5)${NC} 📤 ЭКСПОРТ БАЗЫ ДАННЫХ"
    echo -e "${GREEN}6)${NC} 📥 ИМПОРТ БАЗЫ ДАННЫХ"
    echo -e "${GREEN}7)${NC} 📊 СТАТИСТИКА"
    echo -e "${GREEN}8)${NC} 🔐 СМЕНИТЬ МАСТЕР-ПАРОЛЬ"
    echo -e "${RED}0)${NC} ❌ ВЫХОД"
    echo
    echo -ne "${YELLOW}ВАШ ВЫБОР: ${NC}"
}

# Статистика
show_statistics() {
    echo -e "${BLUE}📊 СТАТИСТИКА БАЗЫ ДАННЫХ${NC}"
    echo
    
    local database=$(decrypt_database)
    local total_entries=$(echo "$database" | grep -c "\[ENTRY\]")
    local file_size="0"
    
    if [ -f "$PASSWORDS_FILE" ]; then
        file_size=$(du -h "$PASSWORDS_FILE" | cut -f1)
    fi
    
    echo -e "${WHITE}📝 ВСЕГО ПАРОЛЕЙ:${NC} $total_entries"
    echo -e "${WHITE}💾 РАЗМЕР ФАЙЛА:${NC} $file_size"
    echo -e "${WHITE}🔐 ШИФРОВАНИЕ:${NC} AES-256-CBC"
    echo -e "${WHITE}🛡️ ЗАЩИТА:${NC} АКТИВНА (${MAX_ATTEMPTS} ПОПЫТКИ)"
    echo
    echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Главный цикл
main() {
    check_dependencies
    
    # Проверяем существование базы данных
    if [ ! -f "$PASSWORDS_FILE" ]; then
        show_header
        echo -e "${YELLOW}🆕 ПЕРВЫЙ ЗАПУСК PASSWORD MANAGER${NC}"
        echo
        create_master_password
        echo
        echo -e "${YELLOW}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
        read
    fi
    
    # Проверяем мастер-пароль
    show_header
    verify_master_password
    
    # Главное меню
    while true; do
        show_header
        echo -e "${GREEN}✅ ДОБРО ПОЖАЛОВАТЬ В БЕЗОПАСНОЕ ХРАНИЛИЩЕ ПАРОЛЕЙ!${NC}"
        echo
        show_menu
        
        read -r choice
        
        case $choice in
            1) add_password ;;
            2) view_passwords ;;
            3) search_passwords ;;
            4) generate_password ;;
            5) export_database ;;
            6) import_database ;;
            7) show_statistics ;;
            8) change_master_password ;;
            0) 
                clear
                echo -e "${GREEN}🔒 ХРАНИЛИЩЕ ЗАБЛОКИРОВАНО. ДО СВИДАНИЯ!${NC}"
                exit 0
                ;;
            *)
                echo -e "${RED}❌ НЕВЕРНЫЙ ВЫБОР!${NC}"
                sleep 1
                ;;
        esac
    done
}

# Запуск
main