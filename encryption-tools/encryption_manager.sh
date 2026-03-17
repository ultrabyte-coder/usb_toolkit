#!/bin/bash

# 🔐 Encryption Tools v1.0
# Безопасное шифрование и защита данных

# Цвета для интерфейса
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

# Получаем путь к скрипту
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Функция очистки экрана с анимацией
clear_screen() {
    clear
    echo -e "${CYAN}🔐 ENCRYPTION TOOLS${NC}"
    echo -e "${WHITE}═══════════════════════════════════════${NC}"
    echo ""
}

# Графический файловый менеджер
file_manager() {
    local mode="$1"  # "file" или "folder"
    
    # Проверяем наличие zenity
    if ! command -v zenity >/dev/null 2>&1; then
        # Если zenity нет, пробуем kdialog
        if ! command -v kdialog >/dev/null 2>&1; then
            echo -e "${RED}❌ НЕ НАЙДЕН ГРАФИЧЕСКИЙ ДИАЛОГ!${NC}"
            echo -e "${YELLOW}Установите: sudo dnf install zenity${NC}"
            read -p "Введите путь вручную: " manual_path
            echo "$manual_path"
            return 0
        else
            # Используем kdialog
            if [[ "$mode" == "file" ]]; then
                kdialog --getopenfilename "$(pwd)" 2>/dev/null
            else
                kdialog --getexistingdirectory "$(pwd)" 2>/dev/null
            fi
        fi
    else
        # Используем zenity
        if [[ "$mode" == "file" ]]; then
            zenity --file-selection --title="Выберите файл" 2>/dev/null
        else
            zenity --file-selection --directory --title="Выберите папку" 2>/dev/null
        fi
    fi
}

# Генератор криптостойких паролей
generate_password() {
    local length=${1:-16}
    openssl rand -base64 $((length * 3 / 4)) | tr -d "=+/" | cut -c1-${length}
}

# Проверка силы пароля
check_password_strength() {
    local password="$1"
    local score=0
    local feedback=""
    
    # Длина
    if [[ ${#password} -ge 12 ]]; then
        ((score += 2))
    elif [[ ${#password} -ge 8 ]]; then
        ((score += 1))
    else
        feedback+="❌ Слишком короткий (минимум 8 символов)\n"
    fi
    
    # Заглавные буквы
    if [[ "$password" =~ [A-Z] ]]; then
        ((score += 1))
    else
        feedback+="❌ Нет заглавных букв\n"
    fi
    
    # Строчные буквы
    if [[ "$password" =~ [a-z] ]]; then
        ((score += 1))
    else
        feedback+="❌ Нет строчных букв\n"
    fi
    
    # Цифры
    if [[ "$password" =~ [0-9] ]]; then
        ((score += 1))
    else
        feedback+="❌ Нет цифр\n"
    fi
    
    # Спецсимволы
    if [[ "$password" =~ [^a-zA-Z0-9] ]]; then
        ((score += 1))
    else
        feedback+="❌ Нет специальных символов\n"
    fi
    
    echo -e "${WHITE}Анализ пароля:${NC}"
    if [[ $score -ge 5 ]]; then
        echo -e "${GREEN}🛡️ Очень сильный пароль (${score}/6)${NC}"
    elif [[ $score -ge 4 ]]; then
        echo -e "${YELLOW}🔒 Сильный пароль (${score}/6)${NC}"
    elif [[ $score -ge 3 ]]; then
        echo -e "${YELLOW}⚠️ Средний пароль (${score}/6)${NC}"
    else
        echo -e "${RED}❌ Слабый пароль (${score}/6)${NC}"
    fi
    
    if [[ -n "$feedback" ]]; then
        echo -e "${WHITE}Рекомендации:${NC}"
        echo -e "$feedback"
    fi
}

# Шифрование файла
encrypt_file() {
    clear_screen
    echo -e "${BLUE}🔒 ШИФРОВАНИЕ ФАЙЛА${NC}"
    echo ""
    
    echo -e "${WHITE}Нажмите Enter чтобы открыть файловый менеджер или 0 для отмены:${NC}"
    read -p "Ваш выбор: " user_choice
    
    if [[ "$user_choice" == "0" ]]; then
        echo -e "${YELLOW}❌ Операция отменена${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo -e "${CYAN}Открываем файловый менеджер...${NC}"
    local file_path=$(file_manager "file")
    if [[ -z "$file_path" ]]; then
        echo -e "${YELLOW}❌ Выбор отменен${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo -e "${GREEN}✅ Выбран файл: ${CYAN}$file_path${NC}"
    
    if [[ ! -f "$file_path" ]]; then
        echo -e "${RED}❌ Файл не найден!${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo ""
    echo -e "${WHITE}Выберите способ создания пароля:${NC}"
    echo "1. Ввести свой пароль"
    echo "2. Сгенерировать автоматически"
    echo -e "${RED}0. Отменить операцию${NC}"
    read -p "Выбор [1-2, 0-отмена]: " pass_choice
    
    local password=""
    case $pass_choice in
        1)
            echo ""
            echo -e "${YELLOW}🔑 Введите пароль:${NC}"
            echo -n "Пароль: "
            read -s password
            echo ""
            echo ""
            check_password_strength "$password"
            echo ""
            echo -e "${WHITE}Продолжить с этим паролем?${NC}"
            echo "1. Да, продолжить"
            echo -e "${RED}0. Отменить${NC}"
            read -p "Выбор [1-продолжить, 0-отмена]: " confirm
            if [[ "$confirm" != "1" ]]; then
                echo -e "${YELLOW}❌ Операция отменена${NC}"
                read -p "Нажмите Enter для продолжения..."
                return 1
            fi
            ;;
        2)
            password=$(generate_password 20)
            echo -e "${GREEN}🔑 Сгенерированный пароль: ${WHITE}$password${NC}"
            echo -e "${YELLOW}⚠️ ОБЯЗАТЕЛЬНО СОХРАНИТЕ ЭТОТ ПАРОЛЬ!${NC}"
            echo ""
            echo -e "${WHITE}Пароль сохранен?${NC}"
            echo "1. Да, продолжить"
            echo -e "${RED}0. Отменить${NC}"
            read -p "Выбор [1-продолжить, 0-отмена]: " confirm
            if [[ "$confirm" != "1" ]]; then
                echo -e "${YELLOW}❌ Операция отменена${NC}"
                read -p "Нажмите Enter для продолжения..."
                return 1
            fi
            ;;
        0)
            echo -e "${YELLOW}❌ Операция отменена${NC}"
            read -p "Нажмите Enter для продолжения..."
            return 1
            ;;
        *)
            echo -e "${RED}❌ Неверный выбор${NC}"
            read -p "Нажмите Enter для продолжения..."
            return 1
            ;;
    esac
    
    local output_file="${file_path}.enc"
    
    echo ""
    echo -e "${CYAN}🔄 Шифрование файла...${NC}"
    
    # Шифруем файл
    if openssl enc -aes-256-cbc -salt -in "$file_path" -out "$output_file" -k "$password" -pbkdf2 -iter 100000 2>/dev/null; then
        echo -e "${GREEN}✅ Файл успешно зашифрован!${NC}"
        echo -e "${WHITE}Зашифрованный файл: ${CYAN}$output_file${NC}"
        
        # Показываем информацию о файле
        local original_size=$(stat -f%z "$file_path" 2>/dev/null || stat -c%s "$file_path" 2>/dev/null)
        local encrypted_size=$(stat -f%z "$output_file" 2>/dev/null || stat -c%s "$output_file" 2>/dev/null)
        
        echo ""
        echo -e "${WHITE}📊 Информация:${NC}"
        echo -e "Исходный размер: $(numfmt --to=iec $original_size)"
        echo -e "Зашифрованный размер: $(numfmt --to=iec $encrypted_size)"
        echo -e "Алгоритм: AES-256-CBC с PBKDF2"
        
        echo ""
        echo -e "${WHITE}Удалить исходный файл?${NC}"
        echo "1. Да, удалить (безопасно)"
        echo "2. Нет, оставить"
        read -p "Выбор [1-удалить, 2-оставить]: " delete_choice
        if [[ "$delete_choice" == "1" ]]; then
            echo -e "${CYAN}Удаляем исходный файл...${NC}"
            
            # Пробуем разные методы удаления
            local deleted=false
            
            # Метод 1: shred (для ext4, NTFS)
            if command -v shred >/dev/null 2>&1; then
                if shred -vfz -n 3 "$file_path" 2>/dev/null; then
                    deleted=true
                    echo -e "${GREEN}✅ Файл безопасно перезаписан и удален${NC}"
                fi
            fi
            
            # Метод 2: Перезапись случайными данными
            if [[ "$deleted" == "false" ]]; then
                local file_size=$(stat -f%z "$file_path" 2>/dev/null || stat -c%s "$file_path" 2>/dev/null)
                if [[ $file_size -gt 0 ]]; then
                    # Перезаписываем файл нулями
                    dd if=/dev/zero of="$file_path" bs=1024 count=$((file_size/1024 + 1)) 2>/dev/null
                    # Потом случайными данными
                    dd if=/dev/urandom of="$file_path" bs=1024 count=$((file_size/1024 + 1)) 2>/dev/null
                    echo -e "${GREEN}✅ Файл перезаписан случайными данными${NC}"
                fi
            fi
            
            # Обычное удаление
            if rm -f "$file_path" 2>/dev/null; then
                echo -e "${GREEN}✅ Файл удален из файловой системы${NC}"
            else
                echo -e "${RED}❌ Ошибка удаления файла!${NC}"
            fi
            
            # Проверяем что файл действительно удален
            if [[ ! -f "$file_path" ]]; then
                echo -e "${GREEN}✓ Подтверждение: файл больше не существует${NC}"
            else
                echo -e "${RED}⚠️ ВНИМАНИЕ: Файл все еще существует!${NC}"
                echo -e "${YELLOW}Возможно, файловая система не поддерживает безопасное удаление${NC}"
            fi
        fi
    else
        echo -e "${RED}❌ Ошибка при шифровании файла!${NC}"
    fi
    
    # Очищаем пароль из памяти
    password=""
    
    echo ""
    read -p "Нажмите Enter для продолжения..."
}

# Расшифровка файла
decrypt_file() {
    clear_screen
    echo -e "${BLUE}🔓 РАСШИФРОВКА ФАЙЛА${NC}"
    echo ""
    
    echo -e "${WHITE}Нажмите Enter чтобы открыть файловый менеджер или 0 для отмены:${NC}"
    read -p "Ваш выбор: " user_choice
    
    if [[ "$user_choice" == "0" ]]; then
        echo -e "${YELLOW}❌ Операция отменена${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo -e "${CYAN}Открываем файловый менеджер для выбора .enc файла...${NC}"
    local file_path=$(file_manager "file")
    if [[ -z "$file_path" ]]; then
        echo -e "${YELLOW}❌ Выбор отменен${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo -e "${GREEN}✅ Выбран файл: ${CYAN}$file_path${NC}"
    
    if [[ ! -f "$file_path" ]]; then
        echo -e "${RED}❌ Файл не найден!${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    local output_file="${file_path%.enc}"
    if [[ "$output_file" == "$file_path" ]]; then
        output_file="${file_path}.decrypted"
    fi
    
    echo ""
    echo -e "${YELLOW}🔑 Введите пароль для расшифровки (или 0 для отмены):${NC}"
    echo -n "Пароль: "
    read -s password
    echo ""
    
    if [[ "$password" == "0" ]]; then
        echo -e "${YELLOW}❌ Операция отменена${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo ""
    echo -e "${CYAN}🔄 Расшифровка файла...${NC}"
    
    if openssl enc -aes-256-cbc -d -in "$file_path" -out "$output_file" -k "$password" -pbkdf2 -iter 100000 2>/dev/null; then
        echo -e "${GREEN}✅ Файл успешно расшифрован!${NC}"
        echo -e "${WHITE}Расшифрованный файл: ${CYAN}$output_file${NC}"
        
        local decrypted_size=$(stat -f%z "$output_file" 2>/dev/null || stat -c%s "$output_file" 2>/dev/null)
        echo -e "Размер: $(numfmt --to=iec $decrypted_size)"
    else
        echo -e "${RED}❌ Ошибка расшифровки! Проверьте пароль.${NC}"
        rm -f "$output_file" 2>/dev/null
    fi
    
    # Очищаем пароль из памяти
    password=""
    
    echo ""
    read -p "Нажмите Enter для продолжения..."
}

# Шифрование папки
encrypt_folder() {
    clear_screen
    echo -e "${BLUE}📂 ШИФРОВАНИЕ ПАПКИ${NC}"
    echo ""
    
    echo -e "${WHITE}Нажмите Enter чтобы открыть файловый менеджер или 0 для отмены:${NC}"
    read -p "Ваш выбор: " user_choice
    
    if [[ "$user_choice" == "0" ]]; then
        echo -e "${YELLOW}❌ Операция отменена${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo -e "${CYAN}Открываем файловый менеджер для выбора папки...${NC}"
    local folder_path=$(file_manager "folder")
    if [[ -z "$folder_path" ]]; then
        echo -e "${YELLOW}❌ Выбор отменен${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo -e "${GREEN}✅ Выбрана папка: ${CYAN}$folder_path${NC}"
    
    if [[ ! -d "$folder_path" ]]; then
        echo -e "${RED}❌ Папка не найдена!${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    local folder_name=$(basename "$folder_path")
    local output_file="${folder_path%/}.tar.gz.enc"
    
    echo ""
    echo -e "${WHITE}Выберите способ создания пароля:${NC}"
    echo "1. Ввести свой пароль"
    echo "2. Сгенерировать автоматически"
    echo -e "${RED}0. Отменить операцию${NC}"
    read -p "Выбор [1-2, 0-отмена]: " pass_choice
    
    local password=""
    case $pass_choice in
        1)
            echo ""
            echo -e "${YELLOW}🔑 Введите пароль:${NC}"
            echo -n "Пароль: "
            read -s password
            echo ""
            ;;
        2)
            password=$(generate_password 20)
            echo -e "${GREEN}🔑 Сгенерированный пароль: ${WHITE}$password${NC}"
            echo -e "${YELLOW}⚠️ ОБЯЗАТЕЛЬНО СОХРАНИТЕ ЭТОТ ПАРОЛЬ!${NC}"
            echo ""
            echo -e "${WHITE}Пароль сохранен?${NC}"
            echo "1. Да, продолжить"
            echo -e "${RED}0. Отменить${NC}"
            read -p "Выбор [1-продолжить, 0-отмена]: " confirm
            if [[ "$confirm" != "1" ]]; then
                echo -e "${YELLOW}❌ Операция отменена${NC}"
                read -p "Нажмите Enter для продолжения..."
                return 1
            fi
            ;;
        0)
            echo -e "${YELLOW}❌ Операция отменена${NC}"
            read -p "Нажмите Enter для продолжения..."
            return 1
            ;;
        *)
            echo -e "${RED}❌ Неверный выбор${NC}"
            read -p "Нажмите Enter для продолжения..."
            return 1
            ;;
    esac
    
    echo ""
    echo -e "${CYAN}🔄 Архивирование и шифрование папки...${NC}"
    
    # Создаем архив и сразу шифруем
    if tar -czf - -C "$(dirname "$folder_path")" "$folder_name" | openssl enc -aes-256-cbc -salt -out "$output_file" -k "$password" -pbkdf2 -iter 100000; then
        echo -e "${GREEN}✅ Папка успешно зашифрована!${NC}"
        echo -e "${WHITE}Зашифрованный архив: ${CYAN}$output_file${NC}"
        
        local encrypted_size=$(stat -f%z "$output_file" 2>/dev/null || stat -c%s "$output_file" 2>/dev/null)
        echo -e "Размер архива: $(numfmt --to=iec $encrypted_size)"
        
        echo ""
        echo -e "${WHITE}Удалить исходную папку?${NC}"
        echo "1. Да, удалить"
        echo "2. Нет, оставить"
        echo -e "${RED}0. Отменить${NC}"
        read -p "Выбор [1-удалить, 2-оставить, 0-отмена]: " delete_choice
        if [[ "$delete_choice" == "1" ]]; then
            rm -rf "$folder_path"
            echo -e "${GREEN}✅ Исходная папка удалена${NC}"
        fi
    else
        echo -e "${RED}❌ Ошибка при шифровании папки!${NC}"
    fi
    
    # Очищаем пароль из памяти
    password=""
    
    echo ""
    read -p "Нажмите Enter для продолжения..."
}

# Расшифровка папки
decrypt_folder() {
    clear_screen
    echo -e "${BLUE}📁 РАСШИФРОВКА ПАПКИ${NC}"
    echo ""
    
    echo -e "${WHITE}Нажмите Enter чтобы открыть файловый менеджер или 0 для отмены:${NC}"
    read -p "Ваш выбор: " user_choice
    
    if [[ "$user_choice" == "0" ]]; then
        echo -e "${YELLOW}❌ Операция отменена${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo -e "${CYAN}Открываем файловый менеджер для выбора .tar.gz.enc архива...${NC}"
    local file_path=$(file_manager "file")
    if [[ -z "$file_path" ]]; then
        echo -e "${YELLOW}❌ Выбор отменен${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo -e "${GREEN}✅ Выбран архив: ${CYAN}$file_path${NC}"
    
    if [[ ! -f "$file_path" ]]; then
        echo -e "${RED}❌ Файл не найден!${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo ""
    echo -e "${YELLOW}🔑 Введите пароль для расшифровки (или 0 для отмены):${NC}"
    echo -n "Пароль: "
    read -s password
    echo ""
    
    if [[ "$password" == "0" ]]; then
        echo -e "${YELLOW}❌ Операция отменена${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    local output_dir=$(dirname "$file_path")
    
    echo ""
    echo -e "${CYAN}🔄 Расшифровка и извлечение архива...${NC}"
    
    # Создаем временный файл для расшифрованного архива
    local temp_archive="/tmp/decrypted_archive_$$.tar.gz"
    
    # Сначала расшифровываем в временный файл
    if openssl enc -aes-256-cbc -d -in "$file_path" -out "$temp_archive" -k "$password" -pbkdf2 -iter 100000 2>/dev/null; then
        # Затем извлекаем архив
        if tar -xzf "$temp_archive" -C "$output_dir" 2>/dev/null; then
            echo -e "${GREEN}✅ Папка успешно расшифрована и извлечена!${NC}"
            echo -e "${WHITE}Извлечено в: ${CYAN}$output_dir${NC}"
            
            # Показываем что извлекли
            local extracted_items=$(tar -tzf "$temp_archive" 2>/dev/null | head -5)
            if [[ -n "$extracted_items" ]]; then
                echo -e "${WHITE}Извлеченные файлы/папки:${NC}"
                echo "$extracted_items" | while read item; do
                    echo -e "  📄 $item"
                done
            fi
        else
            echo -e "${RED}❌ Ошибка извлечения архива!${NC}"
        fi
        # Удаляем временный файл
        rm -f "$temp_archive"
    else
        echo -e "${RED}❌ Ошибка расшифровки! Проверьте пароль.${NC}"
        rm -f "$temp_archive"
    fi
    
    # Очищаем пароль из памяти
    password=""
    
    echo ""
    read -p "Нажмите Enter для продолжения..."
}

# Безопасное удаление
secure_delete() {
    clear_screen
    echo -e "${RED}🗑️ БЕЗОПАСНОЕ УДАЛЕНИЕ${NC}"
    echo ""
    echo -e "${YELLOW}⚠️ ВНИМАНИЕ: Файлы будут удалены НАВСЕГДА!${NC}"
    echo ""
    
    echo -e "${WHITE}Нажмите Enter чтобы открыть файловый менеджер или 0 для отмены:${NC}"
    read -p "Ваш выбор: " user_choice
    
    if [[ "$user_choice" == "0" ]]; then
        echo -e "${YELLOW}❌ Операция отменена${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo -e "${CYAN}Открываем файловый менеджер для выбора файла/папки...${NC}"
    local target_path=$(file_manager "file")
    
    if [[ -z "$target_path" ]]; then
        echo -e "${YELLOW}❌ Выбор отменен${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo -e "${GREEN}✅ Выбран: ${CYAN}$target_path${NC}"
    
    if [[ ! -e "$target_path" ]]; then
        echo -e "${RED}❌ Файл/папка не найдена!${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo ""
    echo -e "${WHITE}Что будет удалено: ${CYAN}$target_path${NC}"
    
    if [[ -f "$target_path" ]]; then
        local size=$(stat -f%z "$target_path" 2>/dev/null || stat -c%s "$target_path" 2>/dev/null)
        echo -e "Размер файла: $(numfmt --to=iec $size)"
    elif [[ -d "$target_path" ]]; then
        local count=$(find "$target_path" -type f | wc -l)
        echo -e "Файлов в папке: $count"
    fi
    
    echo ""
    echo -e "${RED}⚠️ ЭТО ДЕЙСТВИЕ НЕЛЬЗЯ ОТМЕНИТЬ!${NC}"
    echo -e "${WHITE}Для подтверждения введите: DELETE${NC}"
    echo -e "${WHITE}Для отмены введите: 0${NC}"
    read -p "Ваш выбор: " confirmation
    
    if [[ "$confirmation" == "0" ]]; then
        echo -e "${YELLOW}❌ Операция отменена${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    if [[ "$confirmation" != "DELETE" ]]; then
        echo -e "${YELLOW}❌ Неверное подтверждение. Операция отменена${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 1
    fi
    
    echo ""
    echo -e "${CYAN}🔄 Безопасное удаление (3 прохода перезаписи)...${NC}"
    
    if [[ -f "$target_path" ]]; then
        local file_size=$(stat -f%z "$target_path" 2>/dev/null || stat -c%s "$target_path" 2>/dev/null)
        local deleted=false
        
        # Метод 1: shred
        if command -v shred >/dev/null 2>&1; then
            echo -e "${CYAN}Проход 1/3: Перезапись нулями...${NC}"
            if shred -vfz -n 3 "$target_path" 2>/dev/null; then
                deleted=true
            fi
        fi
        
        # Метод 2: Ручная перезапись
        if [[ "$deleted" == "false" && $file_size -gt 0 ]]; then
            echo -e "${CYAN}Проход 1/3: Перезапись нулями...${NC}"
            dd if=/dev/zero of="$target_path" bs=1024 count=$((file_size/1024 + 1)) 2>/dev/null
            
            echo -e "${CYAN}Проход 2/3: Перезапись единицами...${NC}"
            tr '\0' '\377' < /dev/zero | dd of="$target_path" bs=1024 count=$((file_size/1024 + 1)) 2>/dev/null
            
            echo -e "${CYAN}Проход 3/3: Перезапись случайными данными...${NC}"
            dd if=/dev/urandom of="$target_path" bs=1024 count=$((file_size/1024 + 1)) 2>/dev/null
        fi
        
        # Обычное удаление
        echo -e "${CYAN}Удаление из файловой системы...${NC}"
        rm -f "$target_path"
        
    elif [[ -d "$target_path" ]]; then
        echo -e "${CYAN}Обработка файлов в папке...${NC}"
        
        # Перезаписываем все файлы
        find "$target_path" -type f -exec sh -c '
            file="$1"
            size=$(stat -f%z "$file" 2>/dev/null || stat -c%s "$file" 2>/dev/null)
            if [[ $size -gt 0 ]]; then
                dd if=/dev/zero of="$file" bs=1024 count=$((size/1024 + 1)) 2>/dev/null
                dd if=/dev/urandom of="$file" bs=1024 count=$((size/1024 + 1)) 2>/dev/null
            fi
        ' _ {} \;
        
        echo -e "${CYAN}Удаление папки...${NC}"
        rm -rf "$target_path"
    fi
    
    # Проверяем результат
    if [[ ! -e "$target_path" ]]; then
        echo -e "${GREEN}✅ Безопасное удаление завершено!${NC}"
        echo -e "${GREEN}✓ Подтверждение: объект больше не существует${NC}"
    else
        echo -e "${RED}⚠️ Ошибка: Объект все еще существует!${NC}"
        echo -e "${YELLOW}Возможно, файловая система не поддерживает безопасное удаление${NC}"
    fi
    echo ""
    read -p "Нажмите Enter для продолжения..."
}

# Генератор паролей
password_generator() {
    clear_screen
    echo -e "${GREEN}🔑 ГЕНЕРАТОР ПАРОЛЕЙ${NC}"
    echo ""
    
    echo "Выберите длину пароля:"
    echo "1. 8 символов (минимум)"
    echo "2. 12 символов (рекомендуется)"
    echo "3. 16 символов (высокая безопасность)"
    echo "4. 20 символов (максимальная безопасность)"
    echo "5. Своя длина"
    echo -e "${RED}0. Выход${NC}"
    
    read -p "Выбор [1-5, 0-выход]: " length_choice
    
    if [[ "$length_choice" == "0" ]]; then
        return 0
    fi
    
    local length=12
    case $length_choice in
        1) length=8 ;;
        2) length=12 ;;
        3) length=16 ;;
        4) length=20 ;;
        5) 
            read -p "Введите длину (4-128, 0-отмена): " custom_length
            if [[ "$custom_length" == "0" ]]; then
                return 0
            fi
            if [[ "$custom_length" =~ ^[0-9]+$ ]] && [[ $custom_length -ge 4 ]] && [[ $custom_length -le 128 ]]; then
                length=$custom_length
            else
                echo -e "${RED}❌ Неверная длина${NC}"
                read -p "Нажмите Enter для продолжения..."
                return 1
            fi
            ;;
        *)
            echo -e "${RED}❌ Неверный выбор${NC}"
            read -p "Нажмите Enter для продолжения..."
            return 1
            ;;
    esac
    
    echo ""
    echo -e "${WHITE}Генерирую пароли длиной $length символов:${NC}"
    echo ""
    
    for i in {1..5}; do
        local password=$(generate_password $length)
        echo -e "${CYAN}$i. ${WHITE}$password${NC}"
    done
    
    echo ""
    echo -e "${YELLOW}💡 Совет: Используйте менеджер паролей для хранения${NC}"
    echo ""
    read -p "Нажмите Enter для продолжения..."
}

# Проверка пароля
password_checker() {
    clear_screen
    echo -e "${BLUE}🛡️ ПРОВЕРКА СИЛЫ ПАРОЛЯ${NC}"
    echo ""
    
    echo -e "${WHITE}Введите пароль для проверки (или 0 для отмены):${NC}"
    echo -n "Пароль: "
    read -s password
    echo ""
    
    if [[ "$password" == "0" ]]; then
        echo -e "${YELLOW}❌ Операция отменена${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 0
    fi
    
    echo ""
    check_password_strength "$password"
    
    # Очищаем пароль из памяти
    password=""
    
    echo ""
    read -p "Нажмите Enter для продолжения..."
}

# Информация о зашифрованных файлах
encrypted_files_info() {
    clear_screen
    echo -e "${PURPLE}📊 ИНФОРМАЦИЯ О ЗАШИФРОВАННЫХ ФАЙЛАХ${NC}"
    echo ""
    
    echo -e "${WHITE}Введите путь для поиска (Enter для текущей папки, 0 для отмены):${NC}"
    read -p "Путь: " search_path
    
    if [[ "$search_path" == "0" ]]; then
        echo -e "${YELLOW}❌ Операция отменена${NC}"
        read -p "Нажмите Enter для продолжения..."
        return 0
    fi
    
    if [[ -z "$search_path" ]]; then
        search_path="."
    fi
    
    echo ""
    echo -e "${CYAN}🔍 Поиск зашифрованных файлов...${NC}"
    echo ""
    
    local count=0
    local total_size=0
    
    while IFS= read -r -d '' file; do
        if [[ -f "$file" ]]; then
            local size=$(stat -f%z "$file" 2>/dev/null || stat -c%s "$file" 2>/dev/null)
            local human_size=$(numfmt --to=iec $size)
            local mod_time=$(stat -f%Sm -t "%Y-%m-%d %H:%M" "$file" 2>/dev/null || stat -c%y "$file" 2>/dev/null | cut -d' ' -f1,2 | cut -d'.' -f1)
            
            echo -e "${WHITE}📄 $(basename "$file")${NC}"
            echo -e "   Путь: ${CYAN}$file${NC}"
            echo -e "   Размер: $human_size"
            echo -e "   Изменен: $mod_time"
            echo ""
            
            ((count++))
            ((total_size += size))
        fi
    done < <(find "$search_path" -name "*.enc" -print0 2>/dev/null)
    
    echo -e "${WHITE}📈 СТАТИСТИКА:${NC}"
    echo -e "Найдено файлов: ${GREEN}$count${NC}"
    echo -e "Общий размер: ${GREEN}$(numfmt --to=iec $total_size)${NC}"
    
    if [[ $count -eq 0 ]]; then
        echo -e "${YELLOW}ℹ️ Зашифрованные файлы не найдены${NC}"
    fi
    
    echo ""
    read -p "Нажмите Enter для продолжения..."
}

# Главное меню
main_menu() {
    while true; do
        clear_screen
        
        echo -e "${WHITE}1.${NC} 🔒 Зашифровать файл"
        echo -e "${WHITE}2.${NC} 🔓 Расшифровать файл"
        echo -e "${WHITE}3.${NC} 📂 Зашифровать папку"
        echo -e "${WHITE}4.${NC} 📁 Расшифровать папку"
        echo -e "${WHITE}5.${NC} 🗑️ Безопасно удалить файл/папку"
        echo -e "${WHITE}6.${NC} 🔑 Генератор паролей"
        echo -e "${WHITE}7.${NC} 🛡️ Проверить силу пароля"
        echo -e "${WHITE}8.${NC} 📊 Информация о зашифрованных файлах"
        echo -e "${RED}0.${NC} ❌ Выход"
        echo ""
        
        read -p "Выберите действие [1-8, 0-выход]: " choice
        
        case $choice in
            1) encrypt_file ;;
            2) decrypt_file ;;
            3) encrypt_folder ;;
            4) decrypt_folder ;;
            5) secure_delete ;;
            6) password_generator ;;
            7) password_checker ;;
            8) encrypted_files_info ;;
            0) 
                clear_screen
                echo -e "${GREEN}👋 До свидания!${NC}"
                echo ""
                exit 0
                ;;
            *)
                echo -e "${RED}❌ Неверный выбор. Попробуйте снова.${NC}"
                sleep 1
                ;;
        esac
    done
}

# Проверка зависимостей
check_dependencies() {
    local missing_deps=()
    
    if ! command -v openssl >/dev/null 2>&1; then
        missing_deps+=("openssl")
    fi
    
    if ! command -v tar >/dev/null 2>&1; then
        missing_deps+=("tar")
    fi
    
    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        echo -e "${RED}❌ Отсутствуют зависимости: ${missing_deps[*]}${NC}"
        echo -e "${YELLOW}Установите их командой:${NC}"
        echo -e "${WHITE}sudo dnf install ${missing_deps[*]}${NC}"
        echo ""
        read -p "Нажмите Enter для выхода..."
        exit 1
    fi
}

# Запуск программы
main() {
    check_dependencies
    main_menu
}

# Запускаем если скрипт вызван напрямую
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi