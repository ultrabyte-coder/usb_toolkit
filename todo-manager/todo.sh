#!/bin/bash

# Красивый менеджер задач для терминала

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TODO_FILE="$SCRIPT_DIR/todo.txt"

# Цвета
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
GRAY='\033[0;37m'
NC='\033[0m'

# Создаем файл если не существует
[ ! -f "$TODO_FILE" ] && touch "$TODO_FILE"

# Анимация загрузки
loading_dots() {
    local text="$1"
    printf "${CYAN}%s" "$text"
    for i in {1..3}; do
        printf "."
        sleep 0.3
    done
    printf "${NC}\n"
}

# Красивый заголовок
show_header() {
    clear
    echo -e "${PURPLE}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                                                              ║"
    echo "║                      📝 TODO MANAGER                         ║"
    echo "║                                                              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    # Статистика
    local total=0
    local completed=0
    
    if [ -s "$TODO_FILE" ]; then
        total=$(wc -l < "$TODO_FILE" 2>/dev/null | tr -d '[:space:]')
        completed=$(grep -c "✓" "$TODO_FILE" 2>/dev/null)
    fi
    
    # Проверка на число
    [[ ! "$total" =~ ^[0-9]+$ ]] && total=0
    [[ ! "$completed" =~ ^[0-9]+$ ]] && completed=0
    
    local pending=$((total - completed))
    
    echo -e "${GRAY}📊 СТАТИСТИКА: ${GREEN}$completed ВЫПОЛНЕНО${NC} ${GRAY}|${NC} ${YELLOW}$pending В РАБОТЕ${NC} ${GRAY}|${NC} ${BLUE}$total ВСЕГО${NC}"
    echo
}

# Главное меню
show_menu() {
    echo -e "${WHITE}╭─ ВЫБЕРИТЕ ДЕЙСТВИЕ:${NC}"
    echo -e "${WHITE}│${NC}"
    echo -e "${WHITE}├─${NC} ${GREEN}1)${NC} ➕ ДОБАВИТЬ ЗАДАЧУ"
    echo -e "${WHITE}├─${NC} ${BLUE}2)${NC} 📋 ПОКАЗАТЬ ВСЕ ЗАДАЧИ"
    echo -e "${WHITE}├─${NC} ${GREEN}3)${NC} ✅ ОТМЕТИТЬ ВЫПОЛНЕННОЙ"
    echo -e "${WHITE}├─${NC} ${YELLOW}4)${NC} ✏️ РЕДАКТИРОВАТЬ ЗАДАЧУ"
    echo -e "${WHITE}├─${NC} ${RED}5)${NC} 🗑️ УДАЛИТЬ ЗАДАЧУ"
    echo -e "${WHITE}├─${NC} ${CYAN}6)${NC} 🔍 ПОИСК ЗАДАЧИ"
    echo -e "${WHITE}├─${NC} ${PURPLE}7)${NC} 📊 СТАТИСТИКА И АНАЛИТИКА"
    echo -e "${WHITE}├─${NC} ${YELLOW}8)${NC} 🧹 ОЧИСТИТЬ ВЫПОЛНЕННЫЕ"
    echo -e "${WHITE}├─${NC} ${BLUE}9)${NC} 💾 ЭКСПОРТ/ИМПОРТ"
    echo -e "${WHITE}├─${NC} ${RED}0)${NC} ❌ ВЫХОД"
    echo -e "${WHITE}│${NC}"
    echo -e "${WHITE}╰─${NC} ${YELLOW}ВАШ ВЫБОР:${NC} "
}

# Добавить задачу
add_task() {
    echo -e "${GREEN}➕ ДОБАВЛЕНИЕ НОВОЙ ЗАДАЧИ${NC}"
    echo -e "${GRAY}─────────────────────────────${NC}"
    echo -ne "${YELLOW}ВВЕДИТЕ ТЕКСТ ЗАДАЧИ: ${NC}"
    read -r task_text
    
    if [ -n "$task_text" ]; then
        local task_id=$(date +%s)
        echo "[ ] $task_text | ID:$task_id | $(date '+%Y-%m-%d %H:%M')" >> "$TODO_FILE"
        loading_dots "СОХРАНЯЕМ ЗАДАЧУ"
        echo -e "${GREEN}✅ ЗАДАЧА ДОБАВЛЕНА!${NC}"
    else
        echo -e "${RED}❌ ПУСТАЯ ЗАДАЧА НЕ ДОБАВЛЕНА${NC}"
    fi
    
    echo -e "${GRAY}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Показать все задачи
show_tasks() {
    echo -e "${BLUE}📋 СПИСОК ВСЕХ ЗАДАЧ${NC}"
    echo -e "${GRAY}─────────────────────${NC}"
    
    if [ ! -s "$TODO_FILE" ]; then
        echo -e "${YELLOW}📝 СПИСОК ЗАДАЧ ПУСТ${NC}"
        echo -e "${GRAY}ДОБАВЬТЕ ПЕРВУЮ ЗАДАЧУ ЧЕРЕЗ ПУНКТ 1${NC}"
    else
        local counter=1
        while IFS= read -r line; do
            if [[ $line == *"✓"* ]]; then
                echo -e "${GREEN}$counter) ✓${NC} ${GRAY}$(echo "$line" | sed 's/\[✓\]//' | cut -d'|' -f1)${NC}"
            else
                echo -e "${YELLOW}$counter) [ ]${NC} $(echo "$line" | sed 's/\[ \]//' | cut -d'|' -f1)"
            fi
            ((counter++))
        done < "$TODO_FILE"
    fi
    
    echo
    echo -e "${GRAY}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Отметить выполненной
mark_completed() {
    show_tasks
    if [ ! -s "$TODO_FILE" ]; then
        return
    fi
    
    echo -e "${GREEN}✅ ОТМЕТИТЬ ЗАДАЧУ ВЫПОЛНЕННОЙ${NC}"
    echo -ne "${YELLOW}ВВЕДИТЕ НОМЕР ЗАДАЧИ: ${NC}"
    read -r task_num
    
    if [[ "$task_num" =~ ^[0-9]+$ ]] && [ "$task_num" -gt 0 ]; then
        local line=$(sed -n "${task_num}p" "$TODO_FILE")
        if [ -n "$line" ]; then
            sed -i "${task_num}s/\[ \]/[✓]/" "$TODO_FILE"
            loading_dots "ОБНОВЛЯЕМ СТАТУС"
            echo -e "${GREEN}✅ ЗАДАЧА ОТМЕЧЕНА КАК ВЫПОЛНЕННАЯ!${NC}"
        else
            echo -e "${RED}❌ ЗАДАЧА С НОМЕРОМ $task_num НЕ НАЙДЕНА${NC}"
        fi
    else
        echo -e "${RED}❌ НЕВЕРНЫЙ НОМЕР ЗАДАЧИ${NC}"
    fi
    
    echo -e "${GRAY}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Редактировать задачу
edit_task() {
    show_tasks
    if [ ! -s "$TODO_FILE" ]; then
        return
    fi
    
    echo -e "${YELLOW}✏️ РЕДАКТИРОВАНИЕ ЗАДАЧИ${NC}"
    echo -ne "${YELLOW}ВВЕДИТЕ НОМЕР ЗАДАЧИ: ${NC}"
    read -r task_num
    
    if [[ "$task_num" =~ ^[0-9]+$ ]] && [ "$task_num" -gt 0 ]; then
        local line=$(sed -n "${task_num}p" "$TODO_FILE")
        if [ -n "$line" ]; then
            local current_text=$(echo "$line" | cut -d'|' -f1 | sed 's/\[.\]//' | xargs)
            echo -e "${GRAY}ТЕКУЩИЙ ТЕКСТ: $current_text${NC}"
            echo -ne "${YELLOW}НОВЫЙ ТЕКСТ: ${NC}"
            read -r new_text
            
            if [ -n "$new_text" ]; then
                local status=$(echo "$line" | grep -o '\[.\]')
                local metadata=$(echo "$line" | cut -d'|' -f2-)
                local escaped_text=$(printf '%s\n' "$new_text" | sed 's/[[\/.*^$()+?{|]/\\&/g')
                sed -i "${task_num}s/.*/$status $escaped_text | $metadata/" "$TODO_FILE"
                loading_dots "СОХРАНЯЕМ ИЗМЕНЕНИЯ"
                echo -e "${GREEN}✅ ЗАДАЧА ОБНОВЛЕНА!${NC}"
            fi
        else
            echo -e "${RED}❌ ЗАДАЧА НЕ НАЙДЕНА${NC}"
        fi
    else
        echo -e "${RED}❌ НЕВЕРНЫЙ НОМЕР${NC}"
    fi
    
    echo -e "${GRAY}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Удалить задачу
delete_task() {
    show_tasks
    if [ ! -s "$TODO_FILE" ]; then
        return
    fi
    
    echo -e "${RED}🗑️ УДАЛЕНИЕ ЗАДАЧИ${NC}"
    echo -ne "${YELLOW}ВВЕДИТЕ НОМЕР ЗАДАЧИ: ${NC}"
    read -r task_num
    
    if [[ "$task_num" =~ ^[0-9]+$ ]] && [ "$task_num" -gt 0 ]; then
        local line=$(sed -n "${task_num}p" "$TODO_FILE")
        if [ -n "$line" ]; then
            echo -e "${GRAY}УДАЛЯЕМ: $(echo "$line" | cut -d'|' -f1)${NC}"
            echo -ne "${RED}ПОДТВЕРДИТЕ УДАЛЕНИЕ (y/N): ${NC}"
            read -r confirm
            
            if [[ "$confirm" =~ ^[Yy]$ ]]; then
                sed -i "${task_num}d" "$TODO_FILE"
                loading_dots "УДАЛЯЕМ ЗАДАЧУ"
                echo -e "${GREEN}✅ ЗАДАЧА УДАЛЕНА!${NC}"
            else
                echo -e "${YELLOW}❌ УДАЛЕНИЕ ОТМЕНЕНО${NC}"
            fi
        else
            echo -e "${RED}❌ ЗАДАЧА НЕ НАЙДЕНА${NC}"
        fi
    else
        echo -e "${RED}❌ НЕВЕРНЫЙ НОМЕР${NC}"
    fi
    
    echo -e "${GRAY}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Поиск задач
search_tasks() {
    echo -e "${CYAN}🔍 ПОИСК ЗАДАЧ${NC}"
    echo -ne "${YELLOW}ВВЕДИТЕ ТЕКСТ ДЛЯ ПОИСКА: ${NC}"
    read -r search_text
    
    if [ -n "$search_text" ]; then
        loading_dots "ИЩЕМ ЗАДАЧИ"
        echo -e "${CYAN}РЕЗУЛЬТАТЫ ПОИСКА:${NC}"
        echo -e "${GRAY}─────────────────${NC}"
        
        local found=0
        local counter=1
        while IFS= read -r line; do
            if [[ $line == *"$search_text"* ]]; then
                if [[ $line == *"✓"* ]]; then
                    echo -e "${GREEN}$counter) ✓${NC} ${GRAY}$(echo "$line" | cut -d'|' -f1)${NC}"
                else
                    echo -e "${YELLOW}$counter) [ ]${NC} $(echo "$line" | cut -d'|' -f1)"
                fi
                found=1
            fi
            ((counter++))
        done < "$TODO_FILE"
        
        if [ $found -eq 0 ]; then
            echo -e "${YELLOW}🔍 НИЧЕГО НЕ НАЙДЕНО${NC}"
        fi
    fi
    
    echo -e "${GRAY}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Статистика
show_stats() {
    echo -e "${PURPLE}📊 ДЕТАЛЬНАЯ СТАТИСТИКА${NC}"
    echo -e "${GRAY}─────────────────────────${NC}"
    
    local total=0
    local completed=0
    
    if [ -s "$TODO_FILE" ]; then
        total=$(wc -l < "$TODO_FILE" 2>/dev/null | tr -d '[:space:]')
        completed=$(grep -c "✓" "$TODO_FILE" 2>/dev/null)
    fi
    
    # Проверка на число
    [[ ! "$total" =~ ^[0-9]+$ ]] && total=0
    [[ ! "$completed" =~ ^[0-9]+$ ]] && completed=0
    
    local pending=$((total - completed))
    
    echo -e "${BLUE}📝 ВСЕГО ЗАДАЧ: $total${NC}"
    echo -e "${GREEN}✅ ВЫПОЛНЕНО: $completed${NC}"
    echo -e "${YELLOW}⏳ В РАБОТЕ: $pending${NC}"
    
    if [ $total -gt 0 ]; then
        local percent=$((completed * 100 / total))
        echo -e "${PURPLE}📈 ПРОГРЕСС: $percent%${NC}"
        
        # Прогресс-бар
        local filled=$((percent / 10))
        local empty=$((10 - filled))
        printf "${CYAN}["
        for ((i=1; i<=filled; i++)); do printf "█"; done
        for ((i=1; i<=empty; i++)); do printf "░"; done
        printf "] %d%%${NC}\n" "$percent"
    fi
    
    echo
    echo -e "${GRAY}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Очистить выполненные
clear_completed() {
    local completed=$(grep -c "✓" "$TODO_FILE" 2>/dev/null || echo 0)
    
    if [ $completed -eq 0 ]; then
        echo -e "${YELLOW}🧹 НЕТ ВЫПОЛНЕННЫХ ЗАДАЧ ДЛЯ УДАЛЕНИЯ${NC}"
    else
        echo -e "${YELLOW}🧹 НАЙДЕНО $completed ВЫПОЛНЕННЫХ ЗАДАЧ${NC}"
        echo -ne "${RED}УДАЛИТЬ ВСЕ ВЫПОЛНЕННЫЕ? (y/N): ${NC}"
        read -r confirm
        
        if [[ "$confirm" =~ ^[Yy]$ ]]; then
            grep -v "✓" "$TODO_FILE" > "$TODO_FILE.tmp" && mv "$TODO_FILE.tmp" "$TODO_FILE"
            loading_dots "ОЧИЩАЕМ ВЫПОЛНЕННЫЕ ЗАДАЧИ"
            echo -e "${GREEN}✅ ВЫПОЛНЕННЫЕ ЗАДАЧИ УДАЛЕНЫ!${NC}"
        fi
    fi
    
    echo -e "${GRAY}НАЖМИТЕ ENTER ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Экспорт/Импорт
export_import() {
    echo -e "${BLUE}💾 ЭКСПОРТ/ИМПОРТ ДАННЫХ${NC}"
    echo -e "${WHITE}1)${NC} ЭКСПОРТ В backup.txt"
    echo -e "${WHITE}2)${NC} ИМПОРТ ИЗ ФАЙЛА"
    echo -ne "${YELLOW}ВЫБЕРИТЕ ДЕЙСТВИЕ: ${NC}"
    read -r choice
    
    case $choice in
        1)
            cp "$TODO_FILE" "$SCRIPT_DIR/backup_$(date +%Y%m%d_%H%M%S).txt"
            echo -e "${GREEN}✅ ЭКСПОРТ ЗАВЕРШЕН!${NC}"
            ;;
        2)
            echo -ne "${YELLOW}ПУТЬ К ФАЙЛУ: ${NC}"
            read -r import_file
            if [ -f "$import_file" ]; then
                cat "$import_file" >> "$TODO_FILE"
                echo -e "${GREEN}✅ ИМПОРТ ЗАВЕРШЕН!${NC}"
            else
                echo -e "${RED}❌ ФАЙЛ НЕ НАЙДЕН${NC}"
            fi
            ;;
    esac
    
    echo -e "${GRAY}НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
    read
}

# Главный цикл
main() {
    while true; do
        show_header
        show_menu
        read -r choice
        
        case $choice in
            1) add_task ;;
            2) show_tasks ;;
            3) mark_completed ;;
            4) edit_task ;;
            5) delete_task ;;
            6) search_tasks ;;
            7) show_stats ;;
            8) clear_completed ;;
            9) export_import ;;
            0) 
                clear
                echo -e "${GREEN}👋 СПАСИБО ЗА ИСПОЛЬЗОВАНИЕ TODO MANAGER!${NC}"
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