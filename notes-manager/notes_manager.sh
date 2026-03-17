#!/bin/bash

# Интерактивный Менеджер Заметок для терминала Linux
# Версия: 1.0

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NOTES_DIR="$SCRIPT_DIR/notes"

# Создаем папку для заметок если её нет
mkdir -p "$NOTES_DIR"

# Функция отображения главного меню
show_menu() {
    clear
    echo "=================================="
    echo "       МЕНЕДЖЕР ЗАМЕТОК"
    echo "=================================="
    echo "1. СОЗДАТЬ НОВУЮ ЗАМЕТКУ"
    echo "2. ПРОСМОТРЕТЬ СПИСОК ЗАМЕТОК"
    echo "3. ПРОСМОТРЕТЬ СОДЕРЖИМОЕ ЗАМЕТКИ"
    echo "4. РЕДАКТИРОВАТЬ ЗАМЕТКУ"
    echo "5. УДАЛИТЬ ЗАМЕТКУ"
    echo "6. ПОИСК ЗАМЕТОК ПО КЛЮЧЕВОМУ СЛОВУ"
    echo "7. ВЫХОД"
    echo "=================================="
    echo -n "ВЫБЕРИТЕ ПУНКТ (1-7): "
}

# Функция создания новой заметки
create_note() {
    echo -n "ВВЕДИТЕ ЗАГОЛОВОК ЗАМЕТКИ: "
    read title
    if [[ -z "$title" ]]; then
        echo "ОШИБКА: ЗАГОЛОВОК НЕ МОЖЕТ БЫТЬ ПУСТЫМ!"
        read -p "НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ..."
        return
    fi
    
    # Создаем безопасное имя файла
    filename=$(echo "$title" | tr ' ' '_' | tr -cd '[:alnum:]_-' | cut -c1-50)
    timestamp=$(date '+%Y%m%d_%H%M%S')
    note_file="$NOTES_DIR/${timestamp}_${filename}.txt"
    
    echo "ВВЕДИТЕ ТЕКСТ ЗАМЕТКИ (для завершения введите пустую строку):"
    content=""
    while IFS= read -r line; do
        [[ -z "$line" ]] && break
        content+="$line"$'\n'
    done
    
    # Сохраняем заметку с метаданными
    {
        echo "ЗАГОЛОВОК: $title"
        echo "СОЗДАНО: $(date '+%Y-%m-%d %H:%M:%S')"
        echo "ИЗМЕНЕНО: $(date '+%Y-%m-%d %H:%M:%S')"
        echo "=================================="
        echo "$content"
    } > "$note_file"
    
    echo "ЗАМЕТКА '$title' УСПЕШНО СОЗДАНА!"
    read -p "НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ..."
}

# Функция просмотра списка заметок
list_notes() {
    echo "=================================="
    echo "        СПИСОК ЗАМЕТОК"
    echo "=================================="
    
    if [[ ! -d "$NOTES_DIR" ]] || [[ -z "$(ls -A "$NOTES_DIR" 2>/dev/null)" ]]; then
        echo "ЗАМЕТКИ НЕ НАЙДЕНЫ."
        read -p "НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ..."
        return
    fi
    
    local count=1
    for file in "$NOTES_DIR"/*.txt; do
        [[ -f "$file" ]] || continue
        title=$(grep "^ЗАГОЛОВОК:" "$file" | cut -d' ' -f2-)
        created=$(grep "^СОЗДАНО:" "$file" | cut -d' ' -f2-)
        echo "$count. $title ($created)"
        ((count++))
    done
    
    read -p "НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ..."
}

# Функция выбора заметки по номеру
select_note() {
    local files=("$NOTES_DIR"/*.txt)
    [[ -f "${files[0]}" ]] || return 1
    
    echo -n "ВВЕДИТЕ НОМЕР ЗАМЕТКИ: "
    read num
    
    if [[ ! "$num" =~ ^[0-9]+$ ]] || [[ "$num" -lt 1 ]] || [[ "$num" -gt "${#files[@]}" ]]; then
        echo "ОШИБКА: НЕВЕРНЫЙ НОМЕР ЗАМЕТКИ!"
        read -p "НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ..."
        return 1
    fi
    
    selected_file="${files[$((num-1))]}"
    return 0
}

# Функция просмотра содержимого заметки
view_note() {
    list_notes
    echo "=================================="
    
    if ! select_note; then
        return
    fi
    
    echo "=================================="
    echo "      СОДЕРЖИМОЕ ЗАМЕТКИ"
    echo "=================================="
    cat "$selected_file"
    echo "=================================="
    read -p "НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ..."
}

# Функция редактирования заметки
edit_note() {
    list_notes
    echo "=================================="
    
    if ! select_note; then
        return
    fi
    
    title=$(grep "^ЗАГОЛОВОК:" "$selected_file" | cut -d' ' -f2-)
    echo "РЕДАКТИРОВАНИЕ ЗАМЕТКИ: $title"
    
    # Создаем временный файл с содержимым без метаданных
    temp_file=$(mktemp)
    sed -n '/^==================================/,$p' "$selected_file" | tail -n +2 > "$temp_file"
    
    # Открываем в nano для редактирования
    nano "$temp_file"
    
    # Обновляем заметку
    {
        echo "ЗАГОЛОВОК: $title"
        grep "^СОЗДАНО:" "$selected_file"
        echo "ИЗМЕНЕНО: $(date '+%Y-%m-%d %H:%M:%S')"
        echo "=================================="
        cat "$temp_file"
    } > "$selected_file"
    
    rm "$temp_file"
    echo "ЗАМЕТКА УСПЕШНО ОТРЕДАКТИРОВАНА!"
    read -p "НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ..."
}

# Функция удаления заметки
delete_note() {
    list_notes
    echo "=================================="
    
    if ! select_note; then
        return
    fi
    
    title=$(grep "^ЗАГОЛОВОК:" "$selected_file" | cut -d' ' -f2-)
    echo "ВЫ ДЕЙСТВИТЕЛЬНО ХОТИТЕ УДАЛИТЬ ЗАМЕТКУ '$title'? (y/N)"
    read -n 1 confirm
    echo
    
    if [[ "$confirm" == "y" ]] || [[ "$confirm" == "Y" ]]; then
        rm "$selected_file"
        echo "ЗАМЕТКА '$title' УСПЕШНО УДАЛЕНА!"
    else
        echo "УДАЛЕНИЕ ОТМЕНЕНО."
    fi
    
    read -p "НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ..."
}

# Функция поиска заметок
search_notes() {
    echo -n "ВВЕДИТЕ КЛЮЧЕВОЕ СЛОВО ДЛЯ ПОИСКА: "
    read keyword
    
    if [[ -z "$keyword" ]]; then
        echo "ОШИБКА: КЛЮЧЕВОЕ СЛОВО НЕ МОЖЕТ БЫТЬ ПУСТЫМ!"
        read -p "НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ..."
        return
    fi
    
    echo "=================================="
    echo "    РЕЗУЛЬТАТЫ ПОИСКА: $keyword"
    echo "=================================="
    
    local found=0
    local count=1
    
    for file in "$NOTES_DIR"/*.txt; do
        [[ -f "$file" ]] || continue
        
        if grep -qi "$keyword" "$file"; then
            title=$(grep "^ЗАГОЛОВОК:" "$file" | cut -d' ' -f2-)
            created=$(grep "^СОЗДАНО:" "$file" | cut -d' ' -f2-)
            echo "$count. $title ($created)"
            ((count++))
            ((found++))
        fi
    done
    
    if [[ "$found" -eq 0 ]]; then
        echo "ЗАМЕТКИ С КЛЮЧЕВЫМ СЛОВОМ '$keyword' НЕ НАЙДЕНЫ."
    fi
    
    read -p "НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ..."
}

# Основной цикл программы
main() {
    while true; do
        show_menu
        read choice
        
        case $choice in
            1) create_note ;;
            2) list_notes ;;
            3) view_note ;;
            4) edit_note ;;
            5) delete_note ;;
            6) search_notes ;;
            7) echo "ДО СВИДАНИЯ!"; exit 0 ;;
            *) echo "ОШИБКА: ВЫБЕРИТЕ ПУНКТ ОТ 1 ДО 7!"; 
               read -p "НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ..." ;;
        esac
    done
}

# Запуск программы
main