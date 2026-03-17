#!/bin/bash

# Git Manager - Управление Git репозиториями
# Быстрые коммиты, синхронизация, бэкапы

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

USB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$USB_DIR/git-backups"

# Проверка Git репозитория
check_git_repo() {
    if ! git rev-parse --git-dir >/dev/null 2>&1; then
        echo -e "${RED}❌ НЕ ЯВЛЯЕТСЯ git РЕПОЗИТОРИЕМ${NC}"
        return 1
    fi
    return 0
}

# Получение статуса репозитория
get_repo_status() {
    local status_output=$(git status --porcelain 2>/dev/null)
    local branch=$(git branch --show-current 2>/dev/null)
    local remote=$(git remote get-url origin 2>/dev/null || echo "НЕТ УДАЛЁННОГО РЕПОЗИТОРИЯ")
    
    echo -e "${CYAN}📁 РЕПОЗИТОРИЙ: ${WHITE}$(basename "$(pwd)")${NC}"
    echo -e "${CYAN}🌿 ВЕТКА: ${WHITE}$branch${NC}"
    echo -e "${CYAN}🔗 УДАЛЁННЫЙ: ${WHITE}$remote${NC}"
    
    # Показываем все ветки
    local all_branches=$(git --no-pager branch 2>/dev/null | sed 's/^[* ] *//' | tr '\n' ' ')
    if [[ -n "$all_branches" ]]; then
        echo -e "${CYAN}🌿 ВСЕ ВЕТКИ: ${WHITE}$all_branches${NC}"
    fi
    
    if [[ -z "$status_output" ]]; then
        echo -e "${GREEN}✅ РАБОЧАЯ ДИРЕКТОРИЯ ЧИСТАЯ${NC}"
    else
        echo -e "${YELLOW}📝 ОБНАРУЖЕНЫ ИЗМЕНЕНИЯ:${NC}"
        git status --short | while read line; do
            echo -e "  ${GRAY}$line${NC}"
        done
    fi
}

# Быстрый коммит
quick_commit() {
    if ! check_git_repo; then return; fi
    
    echo -e "${CYAN}⚡ БЫСТРЫЙ КОММИТ${NC}"
    echo
    
    get_repo_status
    echo
    
    # Показать изменения
    local status_output=$(git status --porcelain)
    if [[ -z "$status_output" ]]; then
        echo -e "${GREEN}✅ НЕТ ИЗМЕНЕНИЙ ДЛЯ КОММИТА${NC}"
        return
    fi
    
    echo -e "${WHITE}ИЗМЕНЁННЫЕ ФАЙЛЫ:${NC}"
    git status --short
    echo
    
    # Выбор способа добавления файлов
    echo -e "${WHITE}КАК ДОБАВИТЬ ФАЙЛЫ В КОММИТ?${NC}"
    echo -e "${GREEN}1)${NC} ДОБАВИТЬ ВСЕ ФАЙЛЫ"
    echo -e "${GREEN}2)${NC} ВЫБРАТЬ ФАЙЛЫ ПО НОМЕРАМ"
    echo -e "${GREEN}3)${NC} ВВЕСТИ ИМЕНА ФАЙЛОВ ВРУЧНУЮ"
    echo -e "${RED}0)${NC} ПРОПУСТИТЬ ДОБАВЛЕНИЕ"
    echo
    echo -ne "${YELLOW}ВАШ ВЫБОР: ${NC}"
    read add_choice
    
    case $add_choice in
        1)
            git add .
            echo -e "${GREEN}✅ ВСЕ ФАЙЛЫ ДОБАВЛЕНЫ${NC}"
            ;;
        2)
            # Показываем файлы с номерами
            echo -e "${WHITE}ВЫБЕРИТЕ ФАЙЛЫ ДЛЯ ДОБАВЛЕНИЯ:${NC}"
            local files=()
            local count=1
            while IFS= read -r line; do
                local file=$(echo "$line" | awk '{print $2}')
                if [[ -n "$file" ]]; then
                    files+=("$file")
                    echo -e "${GREEN}$count)${NC} $line"
                    ((count++))
                fi
            done < <(git status --short)
            
            echo
            echo -ne "${YELLOW}ВВЕДИТЕ НОМЕРА ФАЙЛОВ ЧЕРЕЗ ПРОБЕЛ (например: 1 3 5): ${NC}"
            read file_numbers
            
            for num in $file_numbers; do
                if [[ "$num" -ge 1 && "$num" -le "${#files[@]}" ]]; then
                    local selected_file="${files[$((num-1))]}"
                    git add "$selected_file"
                    echo -e "${GREEN}✅ ДОБАВЛЕН ФАЙЛ: $selected_file${NC}"
                fi
            done
            ;;
        3)
            echo -ne "${YELLOW}ВВЕДИТЕ ИМЕНА ФАЙЛОВ ЧЕРЕЗ ПРОБЕЛ: ${NC}"
            read manual_files
            for file in $manual_files; do
                if git add "$file" 2>/dev/null; then
                    echo -e "${GREEN}✅ ДОБАВЛЕН ФАЙЛ: $file${NC}"
                else
                    echo -e "${RED}❌ НЕ УДАЛОСЬ ДОБАВИТЬ: $file${NC}"
                fi
            done
            ;;
        0)
            echo -e "${YELLOW}⚠️ ФАЙЛЫ НЕ ДОБАВЛЕНЫ${NC}"
            ;;
        *)
            echo -e "${RED}❌ НЕВЕРНЫЙ ВЫБОР, ПРОПУСКАЕМ ДОБАВЛЕНИЕ${NC}"
            ;;
    esac
    
    # Проверяем есть ли что коммитить
    if git diff --cached --quiet; then
        echo -e "${YELLOW}⚠️ НЕТ ФАЙЛОВ В ИНДЕКСЕ ДЛЯ КОММИТА${NC}"
        return
    fi
    
    echo
    # Сообщение коммита
    echo -ne "${YELLOW}СООБЩЕНИЕ КОММИТА: ${NC}"
    read commit_msg
    
    if [[ -z "$commit_msg" ]]; then
        commit_msg="БЫСТРЫЙ КОММИТ $(date '+%Y-%m-%d %H:%M')"
    fi
    
    if git commit -m "$commit_msg"; then
        echo -e "${GREEN}✅ КОММИТ УСПЕШЕН${NC}"
        echo -e "${CYAN}💡 ИСПОЛЬЗУЙТЕ ПУНКТ 2 ДЛЯ ОТПРАВКИ В remote РЕПОЗИТОРИЙ${NC}"
    else
        echo -e "${RED}❌ КОММИТ НЕ УДАЛСЯ${NC}"
    fi
}

# Синхронизация с remote
sync_repo() {
    if ! check_git_repo; then return; fi
    
    echo -e "${CYAN}🔄 СИНХРОНИЗАЦИЯ РЕПОЗИТОРИЯ${NC}"
    echo
    
    get_repo_status
    echo
    
    # Получить изменения
    echo -e "${WHITE}ПОЛУЧЕНИЕ ИЗМЕНЕНИЙ...${NC}"
    if git fetch; then
        echo -e "${GREEN}✅ ПОЛУЧЕНИЕ УСПЕШНО${NC}"
    else
        echo -e "${RED}❌ ПОЛУЧЕНИЕ НЕ УДАЛОСЬ${NC}"
        return
    fi
    
    # Проверить различия
    local behind=$(git rev-list --count HEAD..@{u} 2>/dev/null || echo "0")
    local ahead=$(git rev-list --count @{u}..HEAD 2>/dev/null || echo "0")
    
    if [[ "$behind" -gt 0 ]]; then
        echo -e "${YELLOW}⬇️  $behind КОММИТОВ ПОЗАДИ УДАЛЁННОГО${NC}"
        echo -ne "${YELLOW}ПОЛУЧИТЬ ИЗМЕНЕНИЯ? (Д/н): ${NC}"
        read pull_choice
        if [[ "$pull_choice" != "н" && "$pull_choice" != "Н" ]]; then
            if git pull; then
                echo -e "${GREEN}✅ ПОЛУЧЕНИЕ УСПЕШНО${NC}"
            else
                echo -e "${RED}❌ ПОЛУЧЕНИЕ НЕ УДАЛОСЬ - МОЖЕТ ПОТРЕБОВАТЬСЯ РУЧНОЕ СЛИЯНИЕ${NC}"
            fi
        fi
    fi
    
    if [[ "$ahead" -gt 0 ]]; then
        echo -e "${YELLOW}⬆️  $ahead КОММИТОВ ВПЕРЕДИ УДАЛЁННОГО${NC}"
        echo -ne "${YELLOW}ОТПРАВИТЬ ИЗМЕНЕНИЯ? (Д/н): ${NC}"
        read push_choice
        if [[ "$push_choice" != "н" && "$push_choice" != "Н" ]]; then
            if git push; then
                echo -e "${GREEN}✅ ОТПРАВКА УСПЕШНА${NC}"
            else
                echo -e "${RED}❌ ОТПРАВКА НЕ УДАЛАСЬ${NC}"
            fi
        fi
    fi
    
    if [[ "$behind" -eq 0 && "$ahead" -eq 0 ]]; then
        echo -e "${GREEN}✅ РЕПОЗИТОРИЙ АКТУАЛЕН${NC}"
    fi
}

# Создание бэкапа
create_backup() {
    if ! check_git_repo; then return; fi
    
    echo -e "${CYAN}💾 СОЗДАНИЕ РЕЗЕРВНОЙ КОПИИ РЕПОЗИТОРИЯ${NC}"
    echo
    
    local repo_name=$(basename "$(pwd)")
    local timestamp=$(date '+%Y%m%d_%H%M%S')
    local backup_name="${repo_name}_${timestamp}"
    
    mkdir -p "$BACKUP_DIR"
    
    echo -e "${WHITE}СОЗДАНИЕ РЕЗЕРВНОЙ КОПИИ: $backup_name${NC}"
    
    # Создать архив
    if tar -czf "$BACKUP_DIR/${backup_name}.tar.gz" --exclude='.git/objects/pack/*.pack' . 2>/dev/null; then
        local size=$(du -h "$BACKUP_DIR/${backup_name}.tar.gz" | cut -f1)
        echo -e "${GREEN}✅ РЕЗЕРВНАЯ КОПИЯ СОЗДАНА: ${backup_name}.tar.gz ($size)${NC}"
        
        # Показать список бэкапов
        echo -e "${WHITE}ДОСТУПНЫЕ РЕЗЕРВНЫЕ КОПИИ:${NC}"
        ls -lh "$BACKUP_DIR"/*.tar.gz 2>/dev/null | awk '{print "  " $9 " (" $5 ")"}'
    else
        echo -e "${RED}❌ СОЗДАНИЕ РЕЗЕРВНОЙ КОПИИ НЕ УДАЛОСЬ${NC}"
    fi
}

# Восстановление из бэкапа
restore_backup() {
    echo -e "${CYAN}📥 ВОССТАНОВЛЕНИЕ ИЗ РЕЗЕРВНОЙ КОПИИ${NC}"
    echo
    
    if [[ ! -d "$BACKUP_DIR" ]] || [[ -z "$(ls -A "$BACKUP_DIR"/*.tar.gz 2>/dev/null)" ]]; then
        echo -e "${RED}❌ РЕЗЕРВНЫЕ КОПИИ НЕ НАЙДЕНЫ${NC}"
        return
    fi
    
    echo -e "${WHITE}ДОСТУПНЫЕ РЕЗЕРВНЫЕ КОПИИ:${NC}"
    local backups=($(ls "$BACKUP_DIR"/*.tar.gz 2>/dev/null))
    local count=1
    
    for backup in "${backups[@]}"; do
        local name=$(basename "$backup")
        local size=$(du -h "$backup" | cut -f1)
        echo -e "${GREEN}$count)${NC} $name ($size)"
        ((count++))
    done
    
    echo
    echo -ne "${YELLOW}ВЫБЕРИТЕ РЕЗЕРВНУЮ КОПИЮ (номер): ${NC}"
    read backup_num
    
    if [[ "$backup_num" -ge 1 && "$backup_num" -le "${#backups[@]}" ]]; then
        local selected_backup="${backups[$((backup_num-1))]}"
        
        echo -ne "${YELLOW}ВОССТАНОВИТЬ В ДИРЕКТОРИЮ: ${NC}"
        read restore_dir
        
        if [[ -z "$restore_dir" ]]; then
            restore_dir="./восстановлено_$(date +%Y%m%d_%H%M%S)"
        fi
        
        mkdir -p "$restore_dir"
        
        if tar -xzf "$selected_backup" -C "$restore_dir"; then
            echo -e "${GREEN}✅ РЕЗЕРВНАЯ КОПИЯ ВОССТАНОВЛЕНА В: $restore_dir${NC}"
        else
            echo -e "${RED}❌ ВОССТАНОВЛЕНИЕ НЕ УДАЛОСЬ${NC}"
        fi
    else
        echo -e "${RED}❌ НЕВЕРНЫЙ ВЫБОР${NC}"
    fi
}

# Удаление резервных копий
delete_backup() {
    echo -e "${CYAN}🗑️ УДАЛЕНИЕ РЕЗЕРВНЫХ КОПИЙ${NC}"
    echo
    
    if [[ ! -d "$BACKUP_DIR" ]] || [[ -z "$(ls -A "$BACKUP_DIR"/*.tar.gz 2>/dev/null)" ]]; then
        echo -e "${RED}❌ РЕЗЕРВНЫЕ КОПИИ НЕ НАЙДЕНЫ${NC}"
        return
    fi
    
    echo -e "${WHITE}ДОСТУПНЫЕ РЕЗЕРВНЫЕ КОПИИ:${NC}"
    local backups=($(ls "$BACKUP_DIR"/*.tar.gz 2>/dev/null))
    local count=1
    
    for backup in "${backups[@]}"; do
        local name=$(basename "$backup")
        local size=$(du -h "$backup" | cut -f1)
        echo -e "${GREEN}$count)${NC} $name ($size)"
        ((count++))
    done
    
    echo
    echo -e "${WHITE}ВАРИАНТЫ УДАЛЕНИЯ:${NC}"
    echo -e "${GREEN}a)${NC} УДАЛИТЬ ВСЕ РЕЗЕРВНЫЕ КОПИИ"
    echo -e "${GREEN}1-${#backups[@]})${NC} УДАЛИТЬ КОНКРЕТНУЮ КОПИЮ"
    echo -e "${RED}0)${NC} ОТМЕНА"
    echo
    echo -ne "${YELLOW}ВАШ ВЫБОР: ${NC}"
    read delete_choice
    
    case $delete_choice in
        a|A)
            echo -ne "${RED}⚠️ УДАЛИТЬ ВСЕ РЕЗЕРВНЫЕ КОПИИ? (да/нет): ${NC}"
            read confirm
            if [[ "$confirm" == "да" || "$confirm" == "yes" || "$confirm" == "y" ]]; then
                rm -f "$BACKUP_DIR"/*.tar.gz
                echo -e "${GREEN}✅ ВСЕ РЕЗЕРВНЫЕ КОПИИ УДАЛЕНЫ${NC}"
            else
                echo -e "${YELLOW}⚠️ УДАЛЕНИЕ ОТМЕНЕНО${NC}"
            fi
            ;;
        0)
            echo -e "${YELLOW}⚠️ УДАЛЕНИЕ ОТМЕНЕНО${NC}"
            ;;
        *)
            if [[ "$delete_choice" -ge 1 && "$delete_choice" -le "${#backups[@]}" ]]; then
                local selected_backup="${backups[$((delete_choice-1))]}"
                local backup_name=$(basename "$selected_backup")
                
                echo -ne "${RED}⚠️ УДАЛИТЬ РЕЗЕРВНУЮ КОПИЮ '$backup_name'? (да/нет): ${NC}"
                read confirm
                if [[ "$confirm" == "да" || "$confirm" == "yes" || "$confirm" == "y" ]]; then
                    rm -f "$selected_backup"
                    echo -e "${GREEN}✅ РЕЗЕРВНАЯ КОПИЯ '$backup_name' УДАЛЕНА${NC}"
                else
                    echo -e "${YELLOW}⚠️ УДАЛЕНИЕ ОТМЕНЕНО${NC}"
                fi
            else
                echo -e "${RED}❌ НЕВЕРНЫЙ ВЫБОР${NC}"
            fi
            ;;
    esac
}

# Управление ветками
manage_branches() {
    if ! check_git_repo; then return; fi
    
    echo -e "${CYAN}🌿 УПРАВЛЕНИЕ ВЕТКАМИ${NC}"
    echo
    
    local current_branch=$(git branch --show-current)
    echo -e "${WHITE}ТЕКУЩАЯ ВЕТКА: ${GREEN}$current_branch${NC}"
    echo
    
    echo -e "${WHITE}ДОСТУПНЫЕ ВЕТКИ:${NC}"
    

    
    # Получаем список всех веток
    local branch_output=$(git --no-pager branch 2>/dev/null)
    
    # Если git branch не работает (нет коммитов), создаем список с текущей веткой
    if [[ -z "$branch_output" ]] && [[ -n "$current_branch" ]]; then
        branch_output="* $current_branch"
    fi
    
    # Получаем список веток и сохраняем в массив
    local branches=()
    while IFS= read -r line; do
        local clean_branch=$(echo "$line" | sed 's/^[* ] *//')
        if [[ -n "$clean_branch" ]]; then
            branches+=("$clean_branch")
        fi
    done <<< "$branch_output"
    
    # Показываем ветки с номерами
    if [[ ${#branches[@]} -eq 0 ]]; then
        echo -e "${GRAY}НЕТ ВЕТОК${NC}"
    else
        for i in "${!branches[@]}"; do
            local branch="${branches[$i]}"
            local num=$((i + 1))
            if [[ "$branch" == "$current_branch" ]]; then
                echo -e "${GREEN}$num) → $branch (текущая)${NC}"
            else
                echo -e "${GRAY}$num) $branch${NC}"
            fi
        done
    fi
    
    echo
    echo -e "${WHITE}ОПЕРАЦИИ С ВЕТКАМИ:${NC}"
    echo -e "${GREEN}1)${NC} СОЗДАТЬ НОВУЮ ВЕТКУ"
    echo -e "${GREEN}2)${NC} ПЕРЕКЛЮЧИТЬСЯ НА ВЕТКУ (по номеру)"
    echo -e "${GREEN}3)${NC} УДАЛИТЬ ВЕТКУ (по номеру)"
    echo -e "${GREEN}4)${NC} СЛИТЬ ВЕТКУ (по номеру)"
    echo -e "${RED}0)${NC} НАЗАД"
    
    echo -ne "${YELLOW}ВАШ ВЫБОР: ${NC}"
    read branch_choice
    
    case $branch_choice in
        1)
            echo -ne "${YELLOW}ИМЯ НОВОЙ ВЕТКИ: ${NC}"
            read new_branch
            if [[ -n "$new_branch" ]] && git checkout -b "$new_branch"; then
                echo -e "${GREEN}✅ ВЕТКА '$new_branch' СОЗДАНА И АКТИВНА${NC}"
            fi
            ;;
        2)
            if [[ ${#branches[@]} -eq 0 ]]; then
                echo -e "${RED}❌ НЕТ ВЕТОК ДЛЯ ПЕРЕКЛЮЧЕНИЯ${NC}"
            else
                echo -ne "${YELLOW}НОМЕР ВЕТКИ ДЛЯ ПЕРЕКЛЮЧЕНИЯ: ${NC}"
                read branch_num
                if [[ "$branch_num" -ge 1 && "$branch_num" -le "${#branches[@]}" ]]; then
                    local selected_branch="${branches[$((branch_num-1))]}"
                    if git checkout "$selected_branch"; then
                        echo -e "${GREEN}✅ ПЕРЕКЛЮЧЕНО НА '$selected_branch'${NC}"
                    fi
                else
                    echo -e "${RED}❌ НЕВЕРНЫЙ НОМЕР ВЕТКИ${NC}"
                fi
            fi
            ;;
        3)
            if [[ ${#branches[@]} -eq 0 ]]; then
                echo -e "${RED}❌ НЕТ ВЕТОК ДЛЯ УДАЛЕНИЯ${NC}"
            else
                echo -ne "${YELLOW}НОМЕР ВЕТКИ ДЛЯ УДАЛЕНИЯ: ${NC}"
                read branch_num
                if [[ "$branch_num" -ge 1 && "$branch_num" -le "${#branches[@]}" ]]; then
                    local delete_branch="${branches[$((branch_num-1))]}"
                    if [[ "$delete_branch" != "$current_branch" ]]; then
                        if git branch -d "$delete_branch"; then
                            echo -e "${GREEN}✅ ВЕТКА '$delete_branch' УДАЛЕНА${NC}"
                        fi
                    else
                        echo -e "${RED}❌ НЕЛЬЗЯ УДАЛИТЬ ТЕКУЩУЮ ВЕТКУ${NC}"
                    fi
                else
                    echo -e "${RED}❌ НЕВЕРНЫЙ НОМЕР ВЕТКИ${NC}"
                fi
            fi
            ;;
        4)
            if [[ ${#branches[@]} -eq 0 ]]; then
                echo -e "${RED}❌ НЕТ ВЕТОК ДЛЯ СЛИЯНИЯ${NC}"
            else
                echo -ne "${YELLOW}НОМЕР ВЕТКИ ДЛЯ СЛИЯНИЯ С ТЕКУЩЕЙ: ${NC}"
                read branch_num
                if [[ "$branch_num" -ge 1 && "$branch_num" -le "${#branches[@]}" ]]; then
                    local merge_branch="${branches[$((branch_num-1))]}"
                    if git merge "$merge_branch"; then
                        echo -e "${GREEN}✅ ВЕТКА '$merge_branch' СЛИТА${NC}"
                    fi
                else
                    echo -e "${RED}❌ НЕВЕРНЫЙ НОМЕР ВЕТКИ${NC}"
                fi
            fi
            ;;
    esac
}

# Настройка GitHub аутентификации
setup_github_auth() {
    echo -e "${CYAN}🔑 НАСТРОЙКА GitHub АУТЕНТИФИКАЦИИ${NC}"
    echo
    echo -e "${WHITE}GitHub БОЛЬШЕ НЕ ПОДДЕРЖИВАЕТ ПАРОЛИ ДЛЯ Git ОПЕРАЦИЙ.${NC}"
    echo -e "${WHITE}НУЖНО ИСПОЛЬЗОВАТЬ Personal Access Token (PAT).${NC}"
    echo
    echo -e "${YELLOW}КАК ПОЛУЧИТЬ ТОКЕН:${NC}"
    echo -e "${WHITE}1. GitHub.com → Settings → Developer settings${NC}"
    echo -e "${WHITE}2. Personal access tokens → Tokens (classic)${NC}"
    echo -e "${WHITE}3. Нажмите 'Generate new token (classic)'${NC}"
    echo -e "${WHITE}4. Выберите срок действия${NC}"
    echo -e "${WHITE}5. Отметьте ВСЕ галочки (особенно 'repo', 'workflow', 'write:packages')${NC}"
    echo -e "${WHITE}6. Скопируйте созданный токен${NC}"
    echo
    echo -e "${RED}ОШИБКА 403 - ПРОВЕРЬТЕ:${NC}"
    echo -e "${WHITE}1. Токен создан как 'Generate new token (classic)'${NC}"
    echo -e "${WHITE}2. Отмечены ВСЕ галочки при создании токена${NC}"
    echo -e "${WHITE}3. Токен не истёк${NC}"
    echo -e "${WHITE}4. Вы владелец репозитория${NC}"
    echo -e "${YELLOW}5. ПОПРОБУЙТЕ: создать НОВЫЙ Classic token${NC}"
    echo
    echo -e "${YELLOW}ВАЖНО: ИСПОЛЬЗУЙТЕ GitHub username, НЕ email!${NC}"
    echo
    
    echo -ne "${YELLOW}ВАШ GitHub username (НЕ email): ${NC}"
    read github_user
    
    echo -ne "${YELLOW}ВАШ Personal Access Token: ${NC}"
    read -s github_token
    echo
    
    if [[ -n "$github_user" ]] && [[ -n "$github_token" ]]; then
        # Проверяем что это не email
        if [[ "$github_user" == *"@"* ]]; then
            echo -e "${RED}❌ ОШИБКА: ВВЕДИТЕ GitHub username, А НЕ email!${NC}"
            echo -e "${YELLOW}Пример: если ваш профиль https://github.com/johndoe, то username = johndoe${NC}"
            return
        fi
        
        # Создаем URL с токеном для текущего репозитория
        if check_git_repo 2>/dev/null; then
            local remote_url=$(git remote get-url origin 2>/dev/null)
            if [[ "$remote_url" =~ github\.com ]]; then
                local repo_path=$(echo "$remote_url" | sed 's|.*github.com[:/]||' | sed 's|\.git$||')
                local new_url="https://${github_user}:${github_token}@github.com/${repo_path}.git"
                
                git remote set-url origin "$new_url"
                echo -e "${GREEN}✅ GitHub АУТЕНТИФИКАЦИЯ НАСТРОЕНА ДЛЯ ТЕКУЩЕГО РЕПОЗИТОРИЯ${NC}"
                echo -e "${WHITE}Новый URL: https://${github_user}:***@github.com/${repo_path}.git${NC}"
                echo
                echo -e "${YELLOW}Если получите ошибку 403, создайте новый токен с правами 'repo'${NC}"
            else
                echo -e "${YELLOW}⚠️ Текущий репозиторий не на GitHub${NC}"
            fi
        else
            echo -e "${GREEN}✅ Токен сохранен. Используйте при клонировании GitHub репозиториев${NC}"
        fi
    else
        echo -e "${RED}❌ Username и токен не могут быть пустыми${NC}"
    fi
}

# Push в remote репозиторий
push_to_remote() {
    if ! check_git_repo; then return; fi
    
    echo -e "${CYAN}⬆️ ОТПРАВКА В remote РЕПОЗИТОРИЙ${NC}"
    echo
    
    get_repo_status
    echo
    
    # Проверяем есть ли что отправлять
    local current_branch=$(git branch --show-current)
    local ahead=$(git rev-list --count @{u}..HEAD 2>/dev/null || echo "")
    
    # Если нет upstream, проверяем есть ли коммиты в ветке
    if [[ -z "$ahead" ]]; then
        local commits=$(git rev-list --count HEAD 2>/dev/null || echo "0")
        if [[ "$commits" -gt 0 ]]; then
            echo -e "${YELLOW}⬆️ НОВАЯ ВЕТКА '$current_branch' с $commits КОММИТАМИ${NC}"
            echo -ne "${YELLOW}ОТПРАВИТЬ ВЕТКУ НА GitHub? (Д/н): ${NC}"
            read push_choice
            
            if [[ "$push_choice" != "н" && "$push_choice" != "Н" ]]; then
                if git push -u origin "$current_branch"; then
                    echo -e "${GREEN}✅ ВЕТКА '$current_branch' ОТПРАВЛЕНА НА GitHub${NC}"
                else
                    echo -e "${RED}❌ ОТПРАВКА НЕ УДАЛАСЬ${NC}"
                fi
            else
                echo -e "${YELLOW}⚠️ ОТПРАВКА ОТМЕНЕНА${NC}"
            fi
        else
            echo -e "${GREEN}✅ НЕТ КОММИТОВ ДЛЯ ОТПРАВКИ${NC}"
        fi
        return
    fi
    
    if [[ "$ahead" -eq 0 ]]; then
        echo -e "${GREEN}✅ НЕТ КОММИТОВ ДЛЯ ОТПРАВКИ${NC}"
        return
    fi
    
    echo -e "${YELLOW}⬆️ $ahead КОММИТОВ ГОТОВЫ К ОТПРАВКЕ${NC}"
    echo -ne "${YELLOW}ОТПРАВИТЬ В remote РЕПОЗИТОРИЙ? (Д/н): ${NC}"
    read push_choice
    
    if [[ "$push_choice" != "н" && "$push_choice" != "Н" ]]; then
        if git push; then
            echo -e "${GREEN}✅ ОТПРАВКА УСПЕШНА${NC}"
        else
            echo -e "${RED}❌ ОТПРАВКА НЕ УДАЛАСЬ${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️ ОТПРАВКА ОТМЕНЕНА${NC}"
    fi
}

# Инициализация Git репозитория
init_git_repo() {
    echo -e "${CYAN}🆕 ИНИЦИАЛИЗАЦИЯ Git РЕПОЗИТОРИЯ${NC}"
    echo
    echo -e "${WHITE}ТЕКУЩАЯ ДИРЕКТОРИЯ: ${CYAN}$(pwd)${NC}"
    echo
    
    # Проверяем есть ли .git папка в текущей директории
    if [[ -d ".git" ]]; then
        echo -e "${YELLOW}⚠️ Git РЕПОЗИТОРИЙ УЖЕ СУЩЕСТВУЕТ В ЭТОЙ ПАПКЕ!${NC}"
        return
    fi
    
    # Проверяем, находимся ли мы в подпапке другого git репозитория
    local git_root=$(git rev-parse --show-toplevel 2>/dev/null)
    if [[ -n "$git_root" && "$git_root" != "$(pwd)" ]]; then
        echo -e "${YELLOW}⚠️ ВЫ НАХОДИТЕСЬ В ПОДПАПКЕ Git РЕПОЗИТОРИЯ${NC}"
        echo -e "${WHITE}КОРНЕВАЯ ПАПКА: ${CYAN}$git_root${NC}"
        echo -e "${YELLOW}СОЗДАНИЕ НОВОГО РЕПОЗИТОРИЯ ЗДЕСЬ ПЕРЕПИШЕТ СУЩЕСТВУЮЩИЙ!${NC}"
        echo
    fi
    
    echo -ne "${YELLOW}ИНИЦИАЛИЗИРОВАТЬ НОВЫЙ Git репозиторий? (да/нет): ${NC}"
    read init_choice
    
    if [[ "$init_choice" == "да" || "$init_choice" == "yes" || "$init_choice" == "y" ]]; then
        if git init; then
            echo -e "${GREEN}✅ НОВЫЙ Git РЕПОЗИТОРИЙ СОЗДАН!${NC}"
            echo -e "${CYAN}ТЕПЕРЬ ЭТА ПАПКА - ОТДЕЛЬНЫЙ Git РЕПОЗИТОРИЙ${NC}"
        else
            echo -e "${RED}❌ ОШИБКА ИНИЦИАЛИЗАЦИИ${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️ ИНИЦИАЛИЗАЦИЯ ОТМЕНЕНА${NC}"
    fi
}

# Клонирование репозитория
clone_repo() {
    echo -e "${CYAN}📥 КЛОНИРОВАНИЕ РЕПОЗИТОРИЯ${NC}"
    echo
    
    echo -e "${WHITE}Для публичных репозиториев: просто вводите обычный URL${NC}"
    echo -e "${WHITE}Для приватных: создайте Personal Access Token в GitHub Settings${NC}"
    echo -e "${WHITE}и используйте формат https://username:token@github.com/user/repo.git${NC}"
    echo -e "${YELLOW}ВАЖНО: username - это GitHub username, НЕ email!${NC}"
    echo
    
    echo -ne "${YELLOW}URL РЕПОЗИТОРИЯ: ${NC}"
    read repo_url
    
    if [[ -z "$repo_url" ]]; then
        echo -e "${RED}❌ URL НЕ МОЖЕТ БЫТЬ ПУСТЫМ${NC}"
        return
    fi
    
    echo -ne "${YELLOW}ИМЯ ДИРЕКТОРИИ (необязательно): ${NC}"
    read dir_name
    
    echo -e "${WHITE}КЛОНИРОВАНИЕ РЕПОЗИТОРИЯ...${NC}"
    
    if [[ -n "$dir_name" ]]; then
        git clone "$repo_url" "$dir_name"
    else
        git clone "$repo_url"
    fi
    
    if [[ $? -eq 0 ]]; then
        echo -e "${GREEN}✅ РЕПОЗИТОРИЙ УСПЕШНО КЛОНИРОВАН${NC}"
    else
        echo -e "${RED}❌ КЛОНИРОВАНИЕ НЕ УДАЛОСЬ${NC}"
    fi
}

# Главное меню
show_menu() {
    clear
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║${NC}                    ${WHITE}🔄 GIT МЕНЕДЖЕР${NC}                           ${PURPLE}║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
    

    echo -e "${WHITE}ТЕКУЩАЯ ДИРЕКТОРИЯ: ${CYAN}$(pwd)${NC}"
    echo
    
    if check_git_repo 2>/dev/null; then
        # Проверяем, находимся ли мы в подпапке git репозитория
        local git_root=$(git rev-parse --show-toplevel 2>/dev/null)
        if [[ -n "$git_root" && "$git_root" != "$(pwd)" ]]; then
            echo -e "${YELLOW}⚠️  ВЫ НАХОДИТЕСЬ В ПОДПАПКЕ Git репозитория${NC}"
            echo -e "${WHITE}КОРНЕВАЯ ПАПКА: ${CYAN}$git_root${NC}"
            echo -e "${GREEN}→ Нажмите 'r' чтобы перейти в корневую папку${NC}"
            echo -e "${GREEN}→ Или пункт 12 для нового репозитория${NC}"
            echo
        fi
        
        get_repo_status
        echo
        
        # Проверяем есть ли GitHub в remote URL
        local remote_url=$(git remote get-url origin 2>/dev/null)
        if [[ "$remote_url" =~ github\.com ]]; then
            echo -e "${YELLOW}⚠️  ВАЖНО: ПЕРЕД РАБОТОЙ С GitHub РЕПОЗИТОРИЕМ ПОСЕТИТЕ ПУНКТ 11 ДЛЯ НАСТРОЙКИ ТОКЕНА!${NC}"
            echo
        fi
    else
        # Проверяем, находимся ли мы в подпапке git репозитория
        local git_root=$(git rev-parse --show-toplevel 2>/dev/null)
        if [[ -n "$git_root" && "$git_root" != "$(pwd)" ]]; then
            echo -e "${YELLOW}⚠️  ВЫ НАХОДИТЕСЬ В ПОДПАПКЕ Git репозитория${NC}"
            echo -e "${WHITE}КОРНЕВАЯ ПАПКА: ${CYAN}$git_root${NC}"
            echo -e "${GREEN}→ Нажмите 'r' чтобы перейти в корневую папку${NC}"
            echo -e "${GREEN}→ Или пункт 12 для нового репозитория${NC}"
        else
            echo -e "${GRAY}ТЕКУЩАЯ ДИРЕКТОРИЯ НЕ ЯВЛЯЕТСЯ git РЕПОЗИТОРИЕМ${NC}"
        fi
        echo -e "${CYAN}📁 СОДЕРЖИМОЕ:${NC}"
        ls -la | head -5
        echo
    fi
    
    echo -e "${WHITE}Git ОПЕРАЦИИ:${NC}"
    echo
    echo -e "${GREEN}1)${NC} ⚡ БЫСТРЫЙ КОММИТ"
    echo -e "${GREEN}2)${NC} ⬆️ Push в remote РЕПОЗИТОРИЙ"
    echo -e "${GREEN}3)${NC} 🔄 СИНХРОНИЗАЦИЯ РЕПОЗИТОРИЯ"
    echo -e "${GREEN}4)${NC} 🌿 УПРАВЛЕНИЕ ВЕТКАМИ"
    echo -e "${GREEN}5)${NC} 💾 СОЗДАТЬ РЕЗЕРВНУЮ КОПИЮ"
    echo -e "${GREEN}6)${NC} 📥 ВОССТАНОВИТЬ РЕЗЕРВНУЮ КОПИЮ"
    echo -e "${GREEN}7)${NC} 🗑️ УДАЛИТЬ РЕЗЕРВНЫЕ КОПИИ"
    echo -e "${GREEN}8)${NC} 📥 КЛОНИРОВАТЬ РЕПОЗИТОРИЙ"
    echo -e "${GREEN}9)${NC} 📊 СТАТУС РЕПОЗИТОРИЯ"
    echo -e "${GREEN}10)${NC} 📁 СМЕНИТЬ ДИРЕКТОРИЮ"
    echo -e "${GREEN}11)${NC} 🔑 НАСТРОИТЬ GitHub АУТЕНТИФИКАЦИЮ"
    echo -e "${GREEN}12)${NC} 🆕 ИНИЦИАЛИЗИРОВАТЬ Git РЕПОЗИТОРИЙ"
    echo -e "${RED}0)${NC} ❌ ВЫХОД"
    echo
    echo -ne "${YELLOW}ВАШ ВЫБОР: ${NC}"
}

# Смена директории
change_directory() {
    echo -e "${CYAN}📁 СМЕНА ДИРЕКТОРИИ${NC}"
    echo
    echo -e "${WHITE}ТЕКУЩАЯ ДИРЕКТОРИЯ: ${CYAN}$(pwd)${NC}"
    echo
    echo -ne "${YELLOW}ПУТЬ К НОВОЙ ДИРЕКТОРИИ: ${NC}"
    read new_dir
    
    if [[ -n "$new_dir" ]] && [[ -d "$new_dir" ]]; then
        cd "$new_dir"
        echo -e "${GREEN}✅ ПЕРЕШЛИ В: $(pwd)${NC}"
    elif [[ -n "$new_dir" ]]; then
        echo -e "${RED}❌ ДИРЕКТОРИЯ НЕ НАЙДЕНА${NC}"
    else
        echo -e "${YELLOW}⚠️ СМЕНА ДИРЕКТОРИИ ОТМЕНЕНА${NC}"
    fi
}

# Главная функция
main() {
    # Проверка Git
    if ! command -v git >/dev/null; then
        echo -e "${RED}❌ Git НЕ УСТАНОВЛЕН${NC}"
        echo -e "${YELLOW}УСТАНОВИТЕ КОМАНДОЙ: sudo dnf install git${NC}"
        exit 1
    fi
    
    while true; do
        show_menu
        read choice
        
        case $choice in
            1)
                clear
                quick_commit
                echo
                echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
                read -n 1
                ;;
            2)
                clear
                push_to_remote
                echo
                echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
                read -n 1
                ;;
            3)
                clear
                sync_repo
                echo
                echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
                read -n 1
                ;;
            4)
                clear
                manage_branches
                echo
                echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
                read -n 1
                ;;
            5)
                clear
                create_backup
                echo
                echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
                read -n 1
                ;;
            6)
                clear
                restore_backup
                echo
                echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
                read -n 1
                ;;
            7)
                clear
                delete_backup
                echo
                echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
                read -n 1
                ;;
            8)
                clear
                clone_repo
                echo
                echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
                read -n 1
                ;;
            9)
                clear
                if check_git_repo; then
                    get_repo_status
                    echo
                    echo -e "${WHITE}ИСТОРИЯ КОММИТОВ (все ветки):${NC}"
                    git --no-pager log --oneline --all --graph -10
                fi
                echo
                echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ВОЗВРАТА В МЕНЮ...${NC}"
                read -n 1
                ;;
            10)
                clear
                change_directory
                echo
                echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
                read -n 1
                ;;
            11)
                clear
                setup_github_auth
                echo
                echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
                read -n 1
                ;;
            12)
                clear
                init_git_repo
                echo
                echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ПРОДОЛЖЕНИЯ...${NC}"
                read -n 1
                ;;
            r|R)
                local git_root=$(git rev-parse --show-toplevel 2>/dev/null)
                if [[ -n "$git_root" ]]; then
                    cd "$git_root"
                    echo -e "${GREEN}✅ Перешли в корневую папку: $(pwd)${NC}"
                    sleep 1
                fi
                ;;
            0)
                echo -e "${GREEN}👋 ДО СВИДАНИЯ!${NC}"
                exit 0
                ;;
            *)
                echo -e "${RED}❌ НЕВЕРНЫЙ ВЫБОР!${NC}"
                sleep 1
                ;;
        esac
    done
}

main