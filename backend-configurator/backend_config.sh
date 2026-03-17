#!/bin/bash

# Backend Project Configurator
# Интерактивный набор команд для бэкенд разработки

SCRIPT_DIR="$(realpath "$(dirname "$0")")"
TEMP_SCRIPT="/tmp/backend_config_$$"
PROJECT_PATH=""
PROJECT_TYPE=""

# Цвета
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

# Копируем в /tmp если запускаем с USB
if [[ "$0" == *"/run/media/"* ]]; then
    cp "$0" "$TEMP_SCRIPT"
    chmod +x "$TEMP_SCRIPT"
    exec bash "$TEMP_SCRIPT" "$SCRIPT_DIR"
fi

SCRIPT_DIR="$1"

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

# Заголовок
show_header() {
    clear
    echo -e "${PURPLE}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                                                              ║"
    echo "║            🛠️  BACKEND DEVELOPER COMMANDS  🛠️                  ║"
    echo "║                                                              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo
}

# Запрос пути к проекту
get_project_path() {
    show_header
    echo -e "${CYAN}📁 Укажите путь к вашему проекту:${NC}"
    echo
    echo -e "${YELLOW}Примеры:${NC}"
    echo -e "  • ${BLUE}/home/user/my-django-app${NC}"
    echo -e "  • ${BLUE}/home/user/projects/fastapi-service${NC}"
    echo -e "  • ${BLUE}./my-project${NC} (относительный путь)"
    echo
    echo -ne "${WHITE}Путь к проекту: ${NC}"
    read -r input_path
    
    if [ -z "$input_path" ]; then
        echo -e "${RED}❌ Путь не может быть пустым!${NC}"
        sleep 2
        get_project_path
        return
    fi
    
    # Преобразуем в абсолютный путь
    PROJECT_PATH=$(realpath "$input_path" 2>/dev/null)
    
    if [ ! -d "$PROJECT_PATH" ]; then
        echo -e "${RED}❌ Папка не найдена: $input_path${NC}"
        sleep 2
        get_project_path
        return
    fi
    
    echo -e "${GREEN}✓ Проект найден: $PROJECT_PATH${NC}"
    sleep 1
}

# Анализ проекта
analyze_project() {
    show_header
    echo -e "${CYAN}🔍 Анализирую проект...${NC}"
    loading_animation "Сканирование файлов" 2
    echo
    
    cd "$PROJECT_PATH" || exit 1
    
    # Определяем тип проекта
    detect_project_type
    
    echo -e "${WHITE}📊 Результаты анализа:${NC}"
    echo -e "${BLUE}📁 Путь:${NC} $PROJECT_PATH"
    echo -e "${BLUE}🏷️  Тип:${NC} $PROJECT_TYPE"
    echo
    
    # Проверяем что есть и чего нет
    check_project_status
    
    echo
    echo -e "${YELLOW}Нажмите Enter для продолжения...${NC}"
    read
}

# Определение типа проекта
detect_project_type() {
    if [ -f "manage.py" ] && [ -f "requirements.txt" ]; then
        PROJECT_TYPE="Django"
    elif [ -f "main.py" ] && grep -q "fastapi\|FastAPI" requirements.txt 2>/dev/null; then
        PROJECT_TYPE="FastAPI"
    elif [ -f "app.py" ] && grep -q "flask\|Flask" requirements.txt 2>/dev/null; then
        PROJECT_TYPE="Flask"
    elif [ -f "requirements.txt" ] || [ -f "pyproject.toml" ]; then
        PROJECT_TYPE="Python"
    elif [ -f "package.json" ]; then
        PROJECT_TYPE="Node.js"
    elif [ -f "go.mod" ]; then
        PROJECT_TYPE="Go"
    elif [ -f "Cargo.toml" ]; then
        PROJECT_TYPE="Rust"
    else
        PROJECT_TYPE="Unknown"
    fi
}

# Проверка статуса проекта
check_project_status() {
    echo -e "${WHITE}Что уже есть:${NC}"
    
    # Python окружение
    if [ -d "venv" ] || [ -d ".venv" ] || [ -d "env" ]; then
        echo -e "${GREEN}✓${NC} Виртуальное окружение найдено"
    else
        echo -e "${RED}✗${NC} Виртуальное окружение отсутствует"
    fi
    
    # Docker
    if [ -f "Dockerfile" ]; then
        echo -e "${GREEN}✓${NC} Dockerfile найден"
    else
        echo -e "${RED}✗${NC} Dockerfile отсутствует"
    fi
    
    if [ -f "docker-compose.yml" ] || [ -f "docker-compose.yaml" ]; then
        echo -e "${GREEN}✓${NC} docker-compose найден"
    else
        echo -e "${RED}✗${NC} docker-compose отсутствует"
    fi
    
    # Git
    if [ -f ".gitignore" ]; then
        echo -e "${GREEN}✓${NC} .gitignore найден"
    else
        echo -e "${RED}✗${NC} .gitignore отсутствует"
    fi
    
    # README
    if [ -f "README.md" ] || [ -f "README.rst" ]; then
        echo -e "${GREEN}✓${NC} README найден"
    else
        echo -e "${RED}✗${NC} README отсутствует"
    fi
}

# Меню команд
show_config_menu() {
    show_header
    echo -e "${CYAN}🛠️  Backend Developer Commands${NC}"
    echo -e "${BLUE}Проект: $(basename "$PROJECT_PATH") ($PROJECT_TYPE)${NC}"
    echo
    
    echo -e "${WHITE}═══ 🐍 PYTHON ОКРУЖЕНИЕ ═══${NC}"
    echo -e "${GREEN}1)${NC} Создать виртуальное окружение"
    echo -e "${GREEN}2)${NC} Активировать окружение"
    echo -e "${GREEN}3)${NC} Деактивировать окружение"
    echo -e "${GREEN}4)${NC} Заморозить зависимости"
    echo -e "${GREEN}5)${NC} Установить из requirements.txt"
    echo -e "${GREEN}6)${NC} Установить пакет"
    echo -e "${GREEN}7)${NC} Удалить пакет"
    echo -e "${GREEN}8)${NC} Список пакетов"
    echo -e "${GREEN}9)${NC} Обновить pip"
    
    echo
    echo -e "${WHITE}═══ 🎯 DJANGO КОМАНДЫ ═══${NC}"
    echo -e "${GREEN}10)${NC} Установить Django"
    echo -e "${GREEN}11)${NC} Создать Django проект"
    echo -e "${GREEN}12)${NC} Создать Django приложение"
    echo -e "${GREEN}13)${NC} Сделать миграции"
    echo -e "${GREEN}14)${NC} Применить миграции"
    echo -e "${GREEN}15)${NC} Показать миграции"
    echo -e "${GREEN}16)${NC} Создать суперпользователя"
    echo -e "${GREEN}17)${NC} Django shell"
    echo -e "${GREEN}18)${NC} Запустить сервер разработки"
    echo -e "${GREEN}19)${NC} Собрать статику"
    echo -e "${GREEN}20)${NC} Проверить проект"
    echo -e "${GREEN}21)${NC} Очистить БД (flush)"
    echo -e "${GREEN}22)${NC} Экспорт данных"
    echo -e "${GREEN}23)${NC} Импорт данных"
    
    echo
    echo -e "${WHITE}═══ 🐳 DOCKER КОМАНДЫ ═══${NC}"
    echo -e "${GREEN}24)${NC} Собрать Docker образ"
    echo -e "${GREEN}25)${NC} Запустить контейнер"
    echo -e "${GREEN}26)${NC} Запустить docker-compose"
    echo -e "${GREEN}27)${NC} Остановить контейнеры"
    echo -e "${GREEN}28)${NC} Посмотреть логи"
    echo -e "${GREEN}29)${NC} Остановить контейнер"
    echo -e "${GREEN}30)${NC} Зайти в контейнер"
    
    echo
    echo -e "${WHITE}═══ 🗄️ БАЗА ДАННЫХ ═══${NC}"
    echo -e "${GREEN}31)${NC} Подключиться к PostgreSQL"
    echo -e "${GREEN}32)${NC} Создать дамп PostgreSQL"
    echo -e "${GREEN}33)${NC} Восстановить PostgreSQL"
    echo -e "${GREEN}34)${NC} Подключиться к MySQL"
    echo -e "${GREEN}35)${NC} Создать дамп MySQL"
    echo -e "${GREEN}36)${NC} Восстановить MySQL"
    echo -e "${GREEN}37)${NC} Django DB shell"
    
    echo
    echo -e "${WHITE}═══ 🧪 ТЕСТИРОВАНИЕ ═══${NC}"
    echo -e "${GREEN}38)${NC} Запустить тесты (Django)"
    echo -e "${GREEN}39)${NC} Запустить pytest"
    echo -e "${GREEN}40)${NC} Pytest с покрытием"
    echo -e "${GREEN}41)${NC} Линтер (flake8)"
    echo -e "${GREEN}42)${NC} Проверка типов (mypy)"
    echo -e "${GREEN}43)${NC} Форматирование (black)"
    echo -e "${GREEN}44)${NC} Сортировка импортов (isort)"
    
    echo
    echo -e "${WHITE}═══ 📦 GIT КОМАНДЫ ═══${NC}"
    echo -e "${GREEN}45)${NC} Git статус"
    echo -e "${GREEN}46)${NC} Добавить все файлы"
    echo -e "${GREEN}47)${NC} Коммит с сообщением"
    echo -e "${GREEN}48)${NC} Пуш в репозиторий"
    echo -e "${GREEN}49)${NC} Пулл изменений"
    echo -e "${GREEN}50)${NC} Создать новую ветку"
    echo -e "${GREEN}51)${NC} Переключить ветку"
    echo -e "${GREEN}52)${NC} Слить ветку"
    echo -e "${GREEN}53)${NC} История коммитов"
    echo -e "${GREEN}54)${NC} Показать изменения"
    
    echo
    echo -e "${WHITE}═══ 🔧 СИСТЕМНЫЙ МОНИТОРИНГ ═══${NC}"
    echo -e "${GREEN}55)${NC} Мониторинг процессов (htop/ps)"
    echo -e "${GREEN}56)${NC} Использование диска (df -h)"
    echo -e "${GREEN}57)${NC} Использование памяти (free -h)"
    echo -e "${GREEN}58)${NC} Сетевые подключения (netstat)"
    echo -e "${GREEN}59)${NC} Системные логи (journalctl)"
    echo -e "${GREEN}60)${NC} Проверка портов (lsof)"
    echo -e "${GREEN}61)${NC} Убить процесс по порту"
    echo -e "${GREEN}62)${NC} Очистка системного кэша"
    
    echo -e "${WHITE}═══ 🌐 NGINX И ВЕБ-СЕРВЕР ═══${NC}"
    echo -e "${GREEN}63)${NC} Проверить конфигурацию Nginx"
    echo -e "${GREEN}64)${NC} Перезагрузить Nginx"
    echo -e "${GREEN}65)${NC} Статус Nginx"
    echo -e "${GREEN}66)${NC} Тест SSL сертификата"
    echo -e "${GREEN}67)${NC} Проверка доступности сайта"
    echo -e "${GREEN}68)${NC} Анализ логов Nginx"
    
    echo -e "${WHITE}═══ 🔐 БЕЗОПАСНОСТЬ И SSL ═══${NC}"
    echo -e "${GREEN}69)${NC} Генерация SSH ключей"
    echo -e "${GREEN}70)${NC} Проверка SSL сертификата"
    echo -e "${GREEN}71)${NC} Сканирование портов (nmap)"
    echo -e "${GREEN}72)${NC} Проверка уязвимостей (safety)"
    echo -e "${GREEN}73)${NC} Аудит зависимостей"
    
    echo -e "${WHITE}═══ 📊 ПРОИЗВОДИТЕЛЬНОСТЬ ═══${NC}"
    echo -e "${GREEN}74)${NC} Профилирование Python кода"
    echo -e "${GREEN}75)${NC} Анализ медленных запросов БД"
    echo -e "${GREEN}76)${NC} Мониторинг CPU/RAM реального времени"
    echo -e "${GREEN}77)${NC} Бенчмарк API (ab/wrk)"
    echo -e "${GREEN}78)${NC} Анализ размера пакетов"
    
    echo -e "${WHITE}═══ 🗄️ РАСШИРЕННЫЕ БД ═══${NC}"
    echo -e "${GREEN}79)${NC} Подключение к Redis"
    echo -e "${GREEN}80)${NC} Мониторинг Redis"
    echo -e "${GREEN}81)${NC} Очистка Redis кэша"
    echo -e "${GREEN}82)${NC} MongoDB подключение"
    echo -e "${GREEN}83)${NC} Elasticsearch запросы"
    echo -e "${GREEN}84)${NC} Индексы БД (анализ)"
    
    echo -e "${WHITE}═══ 🚀 CI/CD И ДЕПЛОЙ ═══${NC}"
    echo -e "${GREEN}85)${NC} GitHub Actions workflow"
    echo -e "${GREEN}86)${NC} Деплой на сервер (rsync)"
    echo -e "${GREEN}87)${NC} Создать systemd сервис"
    echo -e "${GREEN}88)${NC} PM2 управление процессами"
    echo -e "${GREEN}89)${NC} Kubernetes манифесты"
    
    echo -e "${WHITE}═══ 📦 СОВРЕМЕННЫЕ МЕНЕДЖЕРЫ ═══${NC}"
    echo -e "${GREEN}90)${NC} Poetry управление"
    echo -e "${GREEN}91)${NC} Pipenv команды"
    echo -e "${GREEN}92)${NC} npm/yarn для фронтенда"
    echo -e "${GREEN}93)${NC} Проверка устаревших пакетов"
    
    echo -e "${WHITE}═══ 🔄 ОЧЕРЕДИ И КЭШИРОВАНИЕ ═══${NC}"
    echo -e "${GREEN}94)${NC} RabbitMQ управление"
    echo -e "${GREEN}95)${NC} Memcached операции"
    echo -e "${GREEN}96)${NC} Мониторинг очередей"
    echo -e "${GREEN}97)${NC} Очистка всех кэшей"
    
    echo -e "${WHITE}═══ 📝 ЛОГИРОВАНИЕ И ОТЛАДКА ═══${NC}"
    echo -e "${GREEN}98)${NC} Настройка логирования"
    echo -e "${GREEN}99)${NC} Дебаггер (pdb/ipdb)"
    echo -e "${GREEN}100)${NC} Профилирование памяти"
    
    echo -e "${WHITE}═══ 🌍 API И МИКРОСЕРВИСЫ ═══${NC}"
    echo -e "${GREEN}101)${NC} OpenAPI/Swagger генерация"
    echo -e "${GREEN}102)${NC} GraphQL запросы"
    echo -e "${GREEN}103)${NC} API документация"
    
    echo -e "${WHITE}═══ 🔧 ДОПОЛНИТЕЛЬНО ═══${NC}"
    echo -e "${GREEN}104)${NC} Celery worker"
    echo -e "${GREEN}105)${NC} Celery beat"
    echo -e "${GREEN}106)${NC} Gunicorn сервер"
    echo -e "${GREEN}107)${NC} Тест API (curl)"
    echo -e "${GREEN}108)${NC} Поиск файлов"
    echo -e "${GREEN}109)${NC} Поиск в файлах (grep)"
    
    echo
    echo -e "${BLUE}h)${NC} 📖 Справка по командам"
    echo -e "${RED}0)${NC} ❌ Выход"
    echo
    echo -ne "${WHITE}Выберите команду (или h для справки): ${NC}"
}

# Обработка выбора команды
process_selection() {
    local choice="$1"
    
    cd "$PROJECT_PATH" || return
    
    case "$choice" in
        # Python окружение
        1) cmd_create_venv ;;
        2) cmd_activate_venv ;;
        3) cmd_deactivate_venv ;;
        4) cmd_freeze_requirements ;;
        5) cmd_install_requirements ;;
        6) cmd_install_package ;;
        7) cmd_uninstall_package ;;
        8) cmd_list_packages ;;
        9) cmd_upgrade_pip ;;
        
        # Django команды
        10) cmd_install_django ;;
        11) cmd_django_startproject ;;
        12) cmd_django_startapp ;;
        13) cmd_django_makemigrations ;;
        14) cmd_django_migrate ;;
        15) cmd_django_showmigrations ;;
        16) cmd_django_createsuperuser ;;
        17) cmd_django_shell ;;
        18) cmd_django_runserver ;;
        19) cmd_django_collectstatic ;;
        20) cmd_django_check ;;
        21) cmd_django_flush ;;
        22) cmd_django_dumpdata ;;
        23) cmd_django_loaddata ;;
        
        # Docker команды
        24) cmd_docker_build ;;
        25) cmd_docker_run ;;
        26) cmd_docker_compose_up ;;
        27) cmd_docker_compose_down ;;
        28) cmd_docker_logs ;;
        29) cmd_docker_stop ;;
        30) cmd_docker_exec ;;
        
        # База данных
        31) cmd_psql_connect ;;
        32) cmd_pg_dump ;;
        33) cmd_pg_restore ;;
        34) cmd_mysql_connect ;;
        35) cmd_mysql_dump ;;
        36) cmd_mysql_restore ;;
        37) cmd_django_dbshell ;;
        
        # Тестирование
        38) cmd_django_test ;;
        39) cmd_pytest ;;
        40) cmd_pytest_coverage ;;
        41) cmd_flake8 ;;
        42) cmd_mypy ;;
        43) cmd_black ;;
        44) cmd_isort ;;
        
        # Git команды
        45) cmd_git_status ;;
        46) cmd_git_add_all ;;
        47) cmd_git_commit ;;
        48) cmd_git_push ;;
        49) cmd_git_pull ;;
        50) cmd_git_branch ;;
        51) cmd_git_checkout ;;
        52) cmd_git_merge ;;
        53) cmd_git_log ;;
        54) cmd_git_diff ;;
        
        # Системный мониторинг
        55) cmd_system_processes ;;
        56) cmd_disk_usage ;;
        57) cmd_memory_usage ;;
        58) cmd_network_connections ;;
        59) cmd_system_logs ;;
        60) cmd_check_ports ;;
        61) cmd_kill_process_by_port ;;
        62) cmd_clear_system_cache ;;
        
        # Nginx и веб-сервер
        63) cmd_nginx_test_config ;;
        64) cmd_nginx_reload ;;
        65) cmd_nginx_status ;;
        66) cmd_ssl_test ;;
        67) cmd_website_check ;;
        68) cmd_nginx_logs_analysis ;;
        
        # Безопасность и SSL
        69) cmd_generate_ssh_keys ;;
        70) cmd_check_ssl_cert ;;
        71) cmd_port_scan ;;
        72) cmd_security_check ;;
        73) cmd_audit_dependencies ;;
        
        # Производительность
        74) cmd_python_profiling ;;
        75) cmd_db_slow_queries ;;
        76) cmd_realtime_monitoring ;;
        77) cmd_api_benchmark ;;
        78) cmd_package_size_analysis ;;
        
        # Расширенные БД
        79) cmd_redis_connect ;;
        80) cmd_redis_monitor ;;
        81) cmd_redis_clear ;;
        82) cmd_mongodb_connect ;;
        83) cmd_elasticsearch_query ;;
        84) cmd_db_indexes ;;
        
        # CI/CD и деплой
        85) cmd_github_actions ;;
        86) cmd_deploy_server ;;
        87) cmd_systemd_service ;;
        88) cmd_pm2_manage ;;
        89) cmd_kubernetes_manifests ;;
        
        # Современные менеджеры
        90) cmd_poetry_manage ;;
        91) cmd_pipenv_commands ;;
        92) cmd_npm_yarn ;;
        93) cmd_check_outdated ;;
        
        # Очереди и кэширование
        94) cmd_rabbitmq_manage ;;
        95) cmd_memcached_ops ;;
        96) cmd_monitor_queues ;;
        97) cmd_clear_all_caches ;;
        
        # Логирование и отладка
        98) cmd_setup_logging ;;
        99) cmd_python_debugger ;;
        100) cmd_memory_profiling ;;
        
        # API и микросервисы
        101) cmd_openapi_swagger ;;
        102) cmd_graphql_query ;;
        103) cmd_api_documentation ;;
        
        # Дополнительно
        104) cmd_celery_worker ;;
        105) cmd_celery_beat ;;
        106) cmd_gunicorn ;;
        107) cmd_curl_test ;;
        108) cmd_find_files ;;
        109) cmd_grep_search ;;
        
        h|H) show_help ;;
        
        *) echo -e "${RED}❌ Неизвестная команда: $choice${NC}" ;;
    esac
    
    echo
    echo -e "${YELLOW}Нажмите Enter для продолжения...${NC}"
    read
}

# ═══ PYTHON КОМАНДЫ ═══

# Создать виртуальное окружение
cmd_create_venv() {
    echo -e "${CYAN}🐍 Создаю виртуальное окружение...${NC}"
    if [ -d "venv" ]; then
        echo -e "${YELLOW}⚠️  venv уже существует${NC}"
        return
    fi
    python3 -m venv venv
    echo -e "${GREEN}✓ Команда: python3 -m venv venv${NC}"
}

# Активировать окружение
cmd_activate_venv() {
    echo -e "${CYAN}🐍 Активация виртуального окружения...${NC}"
    if [ ! -d "venv" ]; then
        echo -e "${RED}❌ venv не найден${NC}"
        return
    fi
    echo -e "${GREEN}Выполните: source venv/bin/activate${NC}"
    echo -e "${BLUE}Или скопируйте команду: ${WHITE}source $(pwd)/venv/bin/activate${NC}"
}

# Заморозить зависимости
cmd_freeze_requirements() {
    echo -e "${CYAN}📦 Замораживаю зависимости...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
        pip freeze > requirements.txt
        echo -e "${GREEN}✓ Команда: pip freeze > requirements.txt${NC}"
        echo -e "${BLUE}Создан файл requirements.txt${NC}"
    else
        echo -e "${RED}❌ Активируйте venv сначала${NC}"
    fi
}

# Установить зависимости
cmd_install_requirements() {
    echo -e "${CYAN}📦 Устанавливаю зависимости...${NC}"
    if [ ! -f "requirements.txt" ]; then
        echo -e "${RED}❌ requirements.txt не найден${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
        pip install -r requirements.txt
        echo -e "${GREEN}✓ Команда: pip install -r requirements.txt${NC}"
    else
        echo -e "${RED}❌ Создайте venv сначала${NC}"
    fi
}

# Обновить pip
cmd_upgrade_pip() {
    echo -e "${CYAN}🔄 Обновляю pip...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
        pip install --upgrade pip
        echo -e "${GREEN}✓ Команда: pip install --upgrade pip${NC}"
    else
        pip3 install --upgrade pip
        echo -e "${GREEN}✓ Команда: pip3 install --upgrade pip${NC}"
    fi
}

# Деактивировать окружение
cmd_deactivate_venv() {
    echo -e "${CYAN}🐍 Деактивация виртуального окружения...${NC}"
    echo -e "${GREEN}Выполните: deactivate${NC}"
    echo -e "${BLUE}Команда работает только в активированном окружении${NC}"
}

# Установить пакет
cmd_install_package() {
    echo -e "${CYAN}📦 Установка пакета...${NC}"
    echo -ne "${WHITE}Название пакета: ${NC}"
    read package_name
    if [ -z "$package_name" ]; then
        echo -e "${RED}❌ Название не может быть пустым${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
        pip install "$package_name"
        echo -e "${GREEN}✓ Команда: pip install $package_name${NC}"
    else
        pip3 install --user "$package_name"
        echo -e "${GREEN}✓ Команда: pip3 install --user $package_name${NC}"
    fi
}

# Удалить пакет
cmd_uninstall_package() {
    echo -e "${CYAN}🗑️ Удаление пакета...${NC}"
    echo -ne "${WHITE}Название пакета: ${NC}"
    read package_name
    if [ -z "$package_name" ]; then
        echo -e "${RED}❌ Название не может быть пустым${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
        pip uninstall "$package_name" -y
        echo -e "${GREEN}✓ Команда: pip uninstall $package_name -y${NC}"
    else
        pip3 uninstall "$package_name" -y
        echo -e "${GREEN}✓ Команда: pip3 uninstall $package_name -y${NC}"
    fi
}

# Список пакетов
cmd_list_packages() {
    echo -e "${CYAN}📋 Список установленных пакетов...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
        pip list
        echo -e "${GREEN}✓ Команда: pip list${NC}"
    else
        pip3 list
        echo -e "${GREEN}✓ Команда: pip3 list${NC}"
    fi
}

# ═══ DJANGO КОМАНДЫ ═══

# Установить Django
cmd_install_django() {
    echo -e "${CYAN}🎯 Устанавливаю Django...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
        pip install django
        echo -e "${GREEN}✓ Команда: pip install django${NC}"
    else
        echo -e "${RED}❌ Сначала создайте и активируйте venv${NC}"
    fi
}

# Создать Django проект
cmd_django_startproject() {
    echo -e "${CYAN}🎯 Создаю Django проект...${NC}"
    echo -ne "${WHITE}Название проекта: ${NC}"
    read project_name
    if [ -z "$project_name" ]; then
        echo -e "${RED}❌ Название не может быть пустым${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
        if ! command -v django-admin >/dev/null; then
            echo -e "${YELLOW}Устанавливаю Django...${NC}"
            pip install django
        fi
        django-admin startproject "$project_name" .
        echo -e "${GREEN}✓ Команда: django-admin startproject $project_name .${NC}"
    else
        echo -e "${RED}❌ Сначала создайте и активируйте venv${NC}"
    fi
}

# Создать Django приложение
cmd_django_startapp() {
    echo -e "${CYAN}📱 Создаю Django приложение...${NC}"
    if [ ! -f "manage.py" ]; then
        echo -e "${RED}❌ manage.py не найден. Сначала создайте Django проект${NC}"
        return
    fi
    echo -ne "${WHITE}Название приложения: ${NC}"
    read app_name
    if [ -z "$app_name" ]; then
        echo -e "${RED}❌ Название не может быть пустым${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    python manage.py startapp "$app_name"
    echo -e "${GREEN}✓ Команда: python manage.py startapp $app_name${NC}"
}

# Сделать миграции
cmd_django_makemigrations() {
    echo -e "${CYAN}📝 Создаю миграции...${NC}"
    if [ ! -f "manage.py" ]; then
        echo -e "${RED}❌ manage.py не найден${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    python manage.py makemigrations
    echo -e "${GREEN}✓ Команда: python manage.py makemigrations${NC}"
}

# Применить миграции
cmd_django_migrate() {
    echo -e "${CYAN}🗄️ Применяю миграции...${NC}"
    if [ ! -f "manage.py" ]; then
        echo -e "${RED}❌ manage.py не найден${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    python manage.py migrate
    echo -e "${GREEN}✓ Команда: python manage.py migrate${NC}"
}

# Создать суперпользователя
cmd_django_createsuperuser() {
    echo -e "${CYAN}👤 Создаю суперпользователя...${NC}"
    if [ ! -f "manage.py" ]; then
        echo -e "${RED}❌ manage.py не найден${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    python manage.py createsuperuser
    echo -e "${GREEN}✓ Команда: python manage.py createsuperuser${NC}"
}

# Запустить сервер
cmd_django_runserver() {
    echo -e "${CYAN}🚀 Запускаю сервер разработки...${NC}"
    if [ ! -f "manage.py" ]; then
        echo -e "${RED}❌ manage.py не найден${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    echo -e "${GREEN}Команда: python manage.py runserver${NC}"
    echo -e "${BLUE}Сервер будет доступен на: http://127.0.0.1:8000${NC}"
    python manage.py runserver
}

# Собрать статику
cmd_django_collectstatic() {
    echo -e "${CYAN}📦 Собираю статические файлы...${NC}"
    if [ ! -f "manage.py" ]; then
        echo -e "${RED}❌ manage.py не найден${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    python manage.py collectstatic --noinput
    echo -e "${GREEN}✓ Команда: python manage.py collectstatic --noinput${NC}"
}

# Показать миграции
cmd_django_showmigrations() {
    echo -e "${CYAN}📋 Показываю миграции...${NC}"
    if [ ! -f "manage.py" ]; then
        echo -e "${RED}❌ manage.py не найден${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    python manage.py showmigrations
    echo -e "${GREEN}✓ Команда: python manage.py showmigrations${NC}"
}

# Django shell
cmd_django_shell() {
    echo -e "${CYAN}🐊 Запускаю Django shell...${NC}"
    if [ ! -f "manage.py" ]; then
        echo -e "${RED}❌ manage.py не найден${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    python manage.py shell
    echo -e "${GREEN}✓ Команда: python manage.py shell${NC}"
}

# Проверить проект
cmd_django_check() {
    echo -e "${CYAN}🔍 Проверяю проект на ошибки...${NC}"
    if [ ! -f "manage.py" ]; then
        echo -e "${RED}❌ manage.py не найден${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    python manage.py check
    echo -e "${GREEN}✓ Команда: python manage.py check${NC}"
}

# Очистить БД
cmd_django_flush() {
    echo -e "${CYAN}🗑️ Очистка базы данных...${NC}"
    echo -e "${RED}⚠️  ВНИМАНИЕ: Все данные будут удалены!${NC}"
    echo -ne "${YELLOW}Продолжить? (y/N): ${NC}"
    read confirm
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        if [ ! -f "manage.py" ]; then
            echo -e "${RED}❌ manage.py не найден${NC}"
            return
        fi
        if [ -d "venv" ]; then
            source venv/bin/activate
        fi
        python manage.py flush --noinput
        echo -e "${GREEN}✓ Команда: python manage.py flush --noinput${NC}"
    fi
}

# Экспорт данных
cmd_django_dumpdata() {
    echo -e "${CYAN}📤 Экспорт данных...${NC}"
    if [ ! -f "manage.py" ]; then
        echo -e "${RED}❌ manage.py не найден${NC}"
        return
    fi
    local dump_file="data_$(date +%Y%m%d_%H%M%S).json"
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    python manage.py dumpdata > "$dump_file"
    echo -e "${GREEN}✓ Данные экспортированы в: $dump_file${NC}"
    echo -e "${BLUE}Команда: python manage.py dumpdata > $dump_file${NC}"
}

# Импорт данных
cmd_django_loaddata() {
    echo -e "${CYAN}📥 Импорт данных...${NC}"
    echo -ne "${WHITE}Путь к файлу данных: ${NC}"
    read data_file
    if [ ! -f "$data_file" ]; then
        echo -e "${RED}❌ Файл не найден: $data_file${NC}"
        return
    fi
    if [ ! -f "manage.py" ]; then
        echo -e "${RED}❌ manage.py не найден${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    python manage.py loaddata "$data_file"
    echo -e "${GREEN}✓ Команда: python manage.py loaddata $data_file${NC}"
}

# ═══ DOCKER КОМАНДЫ ═══

# Собрать Docker образ
cmd_docker_build() {
    echo -e "${CYAN}🐳 Собираю Docker образ...${NC}"
    if [ ! -f "Dockerfile" ]; then
        echo -e "${RED}❌ Dockerfile не найден${NC}"
        return
    fi
    local image_name=$(basename "$PROJECT_PATH")
    docker build -t "$image_name" .
    echo -e "${GREEN}✓ Команда: docker build -t $image_name .${NC}"
}

# Запустить docker-compose
cmd_docker_compose_up() {
    echo -e "${CYAN}🐳 Запускаю docker-compose...${NC}"
    if [ ! -f "docker-compose.yml" ]; then
        echo -e "${RED}❌ docker-compose.yml не найден${NC}"
        return
    fi
    docker-compose up -d
    echo -e "${GREEN}✓ Команда: docker-compose up -d${NC}"
    echo -e "${BLUE}Контейнеры запущены в фоне${NC}"
}

# Остановить контейнеры
cmd_docker_compose_down() {
    echo -e "${CYAN}🐳 Останавливаю контейнеры...${NC}"
    docker-compose down
    echo -e "${GREEN}✓ Команда: docker-compose down${NC}"
}

# Посмотреть логи
cmd_docker_logs() {
    echo -e "${CYAN}📋 Показываю логи контейнеров...${NC}"
    docker-compose logs -f
    echo -e "${GREEN}✓ Команда: docker-compose logs -f${NC}"
}

# Зайти в контейнер
cmd_docker_exec() {
    echo -e "${CYAN}🐳 Подключение к контейнеру...${NC}"
    echo -ne "${WHITE}Название сервиса (web/db/redis): ${NC}"
    read service_name
    if [ -z "$service_name" ]; then
        service_name="web"
    fi
    docker-compose exec "$service_name" bash
    echo -e "${GREEN}✓ Команда: docker-compose exec $service_name bash${NC}"
}

# ═══ БАЗА ДАННЫХ ═══

# Подключиться к PostgreSQL
cmd_psql_connect() {
    echo -e "${CYAN}🗄️ Подключение к PostgreSQL...${NC}"
    echo -e "${BLUE}Через Docker:${NC}"
    echo -e "${WHITE}docker-compose exec db psql -U postgres -d myproject${NC}"
    echo -e "${BLUE}Локально:${NC}"
    echo -e "${WHITE}psql -h localhost -U postgres -d myproject${NC}"
    
    echo -ne "${YELLOW}Подключиться через Docker? (y/n): ${NC}"
    read use_docker
    if [[ "$use_docker" =~ ^[Yy]$ ]]; then
        docker-compose exec db psql -U postgres -d myproject
    fi
}

# Создать дамп БД
cmd_db_dump() {
    echo -e "${CYAN}💾 Создаю дамп базы данных...${NC}"
    local dump_file="db_dump_$(date +%Y%m%d_%H%M%S).sql"
    docker-compose exec db pg_dump -U postgres myproject > "$dump_file"
    echo -e "${GREEN}✓ Дамп создан: $dump_file${NC}"
    echo -e "${BLUE}Команда: docker-compose exec db pg_dump -U postgres myproject > $dump_file${NC}"
}

# Восстановить из дампа
cmd_db_restore() {
    echo -e "${CYAN}🔄 Восстановление из дампа...${NC}"
    echo -ne "${WHITE}Путь к файлу дампа: ${NC}"
    read dump_file
    if [ ! -f "$dump_file" ]; then
        echo -e "${RED}❌ Файл не найден: $dump_file${NC}"
        return
    fi
    docker-compose exec -T db psql -U postgres -d myproject < "$dump_file"
    echo -e "${GREEN}✓ База данных восстановлена${NC}"
}

# Очистить БД
cmd_db_reset() {
    echo -e "${CYAN}🗑️ Очистка базы данных...${NC}"
    echo -e "${RED}⚠️  ВНИМАНИЕ: Все данные будут удалены!${NC}"
    echo -ne "${YELLOW}Продолжить? (y/N): ${NC}"
    read confirm
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        docker-compose exec db psql -U postgres -c "DROP DATABASE IF EXISTS myproject;"
        docker-compose exec db psql -U postgres -c "CREATE DATABASE myproject;"
        echo -e "${GREEN}✓ База данных очищена${NC}"
    fi
}

# ═══ ТЕСТИРОВАНИЕ ═══

# Запустить тесты
cmd_run_tests() {
    echo -e "${CYAN}🧪 Запускаю тесты...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    
    if [ -f "manage.py" ]; then
        python manage.py test
        echo -e "${GREEN}✓ Команда: python manage.py test${NC}"
    elif command -v pytest >/dev/null; then
        pytest
        echo -e "${GREEN}✓ Команда: pytest${NC}"
    else
        echo -e "${RED}❌ Тестовый фреймворк не найден${NC}"
    fi
}

# Тесты с покрытием
cmd_test_coverage() {
    echo -e "${CYAN}📊 Тесты с покрытием кода...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    
    if command -v coverage >/dev/null; then
        coverage run --source='.' manage.py test
        coverage report
        coverage html
        echo -e "${GREEN}✓ Отчет создан в htmlcov/index.html${NC}"
    else
        echo -e "${YELLOW}Устанавливаю coverage...${NC}"
        pip install coverage
        coverage run --source='.' manage.py test
        coverage report
    fi
}

# Линтер
cmd_flake8() {
    echo -e "${CYAN}🔍 Проверка кода (flake8)...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    
    if command -v flake8 >/dev/null; then
        flake8 .
        echo -e "${GREEN}✓ Команда: flake8 .${NC}"
    else
        echo -e "${YELLOW}Устанавливаю flake8...${NC}"
        pip install flake8
        flake8 .
    fi
}

# Форматирование
cmd_black() {
    echo -e "${CYAN}✨ Форматирование кода (black)...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    
    if command -v black >/dev/null; then
        black .
        echo -e "${GREEN}✓ Команда: black .${NC}"
    else
        echo -e "${YELLOW}Устанавливаю black...${NC}"
        pip install black
        black .
    fi
}

# ═══ GIT КОМАНДЫ ═══

# Git статус
cmd_git_status() {
    echo -e "${CYAN}📋 Git статус...${NC}"
    git status
    echo -e "${GREEN}✓ Команда: git status${NC}"
}

# Добавить все файлы
cmd_git_add_all() {
    echo -e "${CYAN}📦 Добавляю все файлы...${NC}"
    git add .
    echo -e "${GREEN}✓ Команда: git add .${NC}"
    git status
}

# Коммит
cmd_git_commit() {
    echo -e "${CYAN}💾 Создаю коммит...${NC}"
    echo -ne "${WHITE}Сообщение коммита: ${NC}"
    read commit_msg
    if [ -z "$commit_msg" ]; then
        echo -e "${RED}❌ Сообщение не может быть пустым${NC}"
        return
    fi
    git commit -m "$commit_msg"
    echo -e "${GREEN}✓ Команда: git commit -m \"$commit_msg\"${NC}"
}

# Пуш
cmd_git_push() {
    echo -e "${CYAN}🚀 Отправляю в репозиторий...${NC}"
    git push
    echo -e "${GREEN}✓ Команда: git push${NC}"
}

# Создать ветку
cmd_git_branch() {
    echo -e "${CYAN}🌿 Создаю новую ветку...${NC}"
    echo -ne "${WHITE}Название ветки: ${NC}"
    read branch_name
    if [ -z "$branch_name" ]; then
        echo -e "${RED}❌ Название не может быть пустым${NC}"
        return
    fi
    git checkout -b "$branch_name"
    echo -e "${GREEN}✓ Команда: git checkout -b $branch_name${NC}"
}

# Git pull
cmd_git_pull() {
    echo -e "${CYAN}⬇️ Получаю изменения...${NC}"
    git pull
    echo -e "${GREEN}✓ Команда: git pull${NC}"
}

# Git checkout
cmd_git_checkout() {
    echo -e "${CYAN}🔄 Переключение ветки...${NC}"
    echo -ne "${WHITE}Название ветки: ${NC}"
    read branch_name
    if [ -z "$branch_name" ]; then
        echo -e "${RED}❌ Название не может быть пустым${NC}"
        return
    fi
    git checkout "$branch_name"
    echo -e "${GREEN}✓ Команда: git checkout $branch_name${NC}"
}

# Git merge
cmd_git_merge() {
    echo -e "${CYAN}🔀 Слияние ветки...${NC}"
    echo -ne "${WHITE}Название ветки для слияния: ${NC}"
    read branch_name
    if [ -z "$branch_name" ]; then
        echo -e "${RED}❌ Название не может быть пустым${NC}"
        return
    fi
    git merge "$branch_name"
    echo -e "${GREEN}✓ Команда: git merge $branch_name${NC}"
}

# Git log
cmd_git_log() {
    echo -e "${CYAN}📜 История коммитов...${NC}"
    git log --oneline -10
    echo -e "${GREEN}✓ Команда: git log --oneline -10${NC}"
}

# Git diff
cmd_git_diff() {
    echo -e "${CYAN}📊 Показываю изменения...${NC}"
    git diff
    echo -e "${GREEN}✓ Команда: git diff${NC}"
}

# Справка по командам
show_help() {
    clear
    echo -e "${PURPLE}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                                                              ║"
    echo "║            📖 СПРАВКА ПО КОМАНДАМ BACKEND CONFIG             ║"
    echo "║                                                              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo
    
    echo -e "${WHITE}═══ 🐍 PYTHON ОКРУЖЕНИЕ (команды 1-9) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Управление виртуальными окружениями и зависимостями"
    echo -e "${CYAN}Когда:${NC} Создание проекта, установка пакетов, изоляция зависимостей"
    echo -e "${GREEN}Примеры:${NC} Создать venv → Активировать → Установить пакеты → Заморозить"
    echo
    
    echo -e "${WHITE}═══ 🎯 DJANGO КОМАНДЫ (команды 10-23) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Полный цикл разработки Django приложений"
    echo -e "${CYAN}Когда:${NC} Создание проекта, миграции, тестирование, деплой"
    echo -e "${GREEN}Примеры:${NC} Новый проект → Миграции → Суперпользователь → Запуск сервера"
    echo
    
    echo -e "${WHITE}═══ 🐳 DOCKER КОМАНДЫ (команды 24-30) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Контейнеризация приложений, одинаковое окружение везде"
    echo -e "${CYAN}Когда:${NC} Деплой, изоляция сервисов, работа с микросервисами"
    echo -e "${GREEN}Примеры:${NC} Собрать образ → Запустить compose → Посмотреть логи"
    echo
    
    echo -e "${WHITE}═══ 🗄️ БАЗА ДАННЫХ (команды 31-37) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Управление базами данных, бэкапы, восстановление"
    echo -e "${CYAN}Когда:${NC} Настройка БД, миграция данных, резервное копирование"
    echo -e "${GREEN}Примеры:${NC} Подключение → Создание дампа → Восстановление"
    echo
    
    echo -e "${WHITE}═══ 🧪 ТЕСТИРОВАНИЕ (команды 38-44) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Обеспечение качества кода, автоматические проверки"
    echo -e "${CYAN}Когда:${NC} Разработка, CI/CD, перед релизом"
    echo -e "${GREEN}Примеры:${NC} Запуск тестов → Покрытие → Линтеры → Форматирование"
    echo
    
    echo -e "${WHITE}═══ 📦 GIT КОМАНДЫ (команды 45-54) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Контроль версий, совместная разработка"
    echo -e "${CYAN}Когда:${NC} Ежедневная работа, ветвление, слияние кода"
    echo -e "${GREEN}Примеры:${NC} Статус → Добавить → Коммит → Пуш → Создать ветку"
    echo
    
    echo -e "${WHITE}═══ 🔧 СИСТЕМНЫЙ МОНИТОРИНГ (команды 55-62) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Контроль ресурсов сервера, диагностика проблем"
    echo -e "${CYAN}Когда:${NC} Медленная работа, высокая нагрузка, поиск узких мест"
    echo -e "${GREEN}Примеры:${NC} htop → Диск → Память → Сеть → Логи → Порты"
    echo
    
    echo -e "${WHITE}═══ 🌐 NGINX И ВЕБ-СЕРВЕР (команды 63-68) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Настройка продакшена, веб-сервер для пользователей"
    echo -e "${CYAN}Когда:${NC} Деплой на сервер, настройка SSL, проблемы доступности"
    echo -e "${GREEN}Примеры:${NC} Проверка конфига → Перезагрузка → SSL тест → Анализ логов"
    echo
    
    echo -e "${WHITE}═══ 🔐 БЕЗОПАСНОСТЬ И SSL (команды 69-73) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Защита от взлома, безопасное подключение"
    echo -e "${CYAN}Когда:${NC} Перед деплоем, регулярные проверки, настройка сервера"
    echo -e "${GREEN}Примеры:${NC} SSH ключи → Сканирование → Проверка уязвимостей"
    echo
    
    echo -e "${WHITE}═══ 📊 ПРОИЗВОДИТЕЛЬНОСТЬ (команды 74-78) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Оптимизация скорости, поиск медленных участков"
    echo -e "${CYAN}Когда:${NC} Медленная работа, перед релизом, планирование нагрузки"
    echo -e "${GREEN}Примеры:${NC} Профилирование → Медленные запросы → Бенчмарки"
    echo
    
    echo -e "${WHITE}═══ 🗄️ РАСШИРЕННЫЕ БД (команды 79-84) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Современные БД, кэширование, поиск, аналитика"
    echo -e "${CYAN}Когда:${NC} Ускорение приложения, большие данные, поиск по тексту"
    echo -e "${GREEN}Примеры:${NC} Redis кэш → MongoDB → Elasticsearch → Индексы"
    echo
    
    echo -e "${WHITE}═══ 🚀 CI/CD И ДЕПЛОЙ (команды 85-89) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Автоматизация деплоя, непрерывная интеграция"
    echo -e "${CYAN}Когда:${NC} Настройка автодеплоя, создание пайплайнов"
    echo -e "${GREEN}Примеры:${NC} GitHub Actions → Деплой → systemd → Kubernetes"
    echo
    
    echo -e "${WHITE}═══ 📦 СОВРЕМЕННЫЕ МЕНЕДЖЕРЫ (команды 90-93) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Лучшее управление зависимостями, современные практики"
    echo -e "${CYAN}Когда:${NC} Новые проекты, работа с фронтендом, контроль версий"
    echo -e "${GREEN}Примеры:${NC} Poetry → Pipenv → npm/yarn → Обновление пакетов"
    echo
    
    echo -e "${WHITE}═══ 🔄 ОЧЕРЕДИ И КЭШИРОВАНИЕ (команды 94-97) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Асинхронные задачи, ускорение приложения"
    echo -e "${CYAN}Когда:${NC} Фоновые задачи, высокая нагрузка, микросервисы"
    echo -e "${GREEN}Примеры:${NC} RabbitMQ → Memcached → Мониторинг очередей"
    echo
    
    echo -e "${WHITE}═══ 📝 ЛОГИРОВАНИЕ И ОТЛАДКА (команды 98-100) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Поиск багов, мониторинг ошибок, диагностика"
    echo -e "${CYAN}Когда:${NC} Отладка, настройка продакшена, анализ утечек памяти"
    echo -e "${GREEN}Примеры:${NC} Настройка логов → Дебаггер → Профилирование памяти"
    echo
    
    echo -e "${WHITE}═══ 🌍 API И МИКРОСЕРВИСЫ (команды 101-103) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Документирование API, тестирование, интеграция"
    echo -e "${CYAN}Когда:${NC} Создание API, документация для команды, микросервисы"
    echo -e "${GREEN}Примеры:${NC} Swagger → GraphQL → API документация"
    echo
    
    echo -e "${WHITE}═══ 🔧 ДОПОЛНИТЕЛЬНЫЕ КОМАНДЫ (команды 104-109) ═══${NC}"
    echo -e "${CYAN}Зачем:${NC} Базовые инструменты для ежедневной работы"
    echo -e "${CYAN}Когда:${NC} Фоновые задачи, тестирование API, поиск в коде"
    echo -e "${GREEN}Примеры:${NC} Celery → Gunicorn → curl тесты → Поиск файлов"
    echo
    
    echo -e "${YELLOW}💡 СОВЕТ: Начните с команд 1-60 для базовых задач${NC}"
    echo -e "${YELLOW}💡 СОВЕТ: Используйте команды 55+ для продвинутых возможностей${NC}"
    echo
    echo -e "${YELLOW}Нажмите Enter для возврата в меню...${NC}"
    read
}

# Загружаем расширенные команды
if [ -f "$SCRIPT_DIR/extended_commands.sh" ]; then
    source "$SCRIPT_DIR/extended_commands.sh"
fi
if [ -f "$SCRIPT_DIR/extended_commands_part2.sh" ]; then
    source "$SCRIPT_DIR/extended_commands_part2.sh"
fi
if [ -f "$SCRIPT_DIR/extended_commands_part3.sh" ]; then
    source "$SCRIPT_DIR/extended_commands_part3.sh"
fi

# Главный цикл
main() {
    while true; do
        get_project_path
        analyze_project
        
        while true; do
            show_config_menu
            read -r choice
            
            case "$choice" in
                0)
                    clear
                    echo -e "${GREEN}👋 До свидания!${NC}"
                    exit 0
                    ;;
                "")
                    echo -e "${RED}❌ Выберите команду!${NC}"
                    sleep 2
                    ;;
                *)
                    process_selection "$choice"
                    ;;
            esac
        done
    done
}

# Дополнительные команды для полноты

# Django DB shell
cmd_django_dbshell() {
    echo -e "${CYAN}🗄️ Django DB shell...${NC}"
    if [ ! -f "manage.py" ]; then
        echo -e "${RED}❌ manage.py не найден${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    python manage.py dbshell
    echo -e "${GREEN}✓ Команда: python manage.py dbshell${NC}"
}

# Django тесты
cmd_django_test() {
    echo -e "${CYAN}🧪 Запускаю Django тесты...${NC}"
    if [ ! -f "manage.py" ]; then
        echo -e "${RED}❌ manage.py не найден${NC}"
        return
    fi
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    python manage.py test
    echo -e "${GREEN}✓ Команда: python manage.py test${NC}"
}

# Pytest
cmd_pytest() {
    echo -e "${CYAN}🧪 Запускаю pytest...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    if ! command -v pytest >/dev/null; then
        echo -e "${YELLOW}Устанавливаю pytest...${NC}"
        pip install pytest
    fi
    pytest
    echo -e "${GREEN}✓ Команда: pytest${NC}"
}

# Pytest с покрытием
cmd_pytest_coverage() {
    echo -e "${CYAN}📊 Pytest с покрытием...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    if ! command -v pytest >/dev/null; then
        echo -e "${YELLOW}Устанавливаю pytest и coverage...${NC}"
        pip install pytest pytest-cov
    fi
    pytest --cov=.
    echo -e "${GREEN}✓ Команда: pytest --cov=.${NC}"
}

# MyPy
cmd_mypy() {
    echo -e "${CYAN}🔍 Проверка типов (mypy)...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    if ! command -v mypy >/dev/null; then
        echo -e "${YELLOW}Устанавливаю mypy...${NC}"
        pip install mypy
    fi
    mypy .
    echo -e "${GREEN}✓ Команда: mypy .${NC}"
}

# Isort
cmd_isort() {
    echo -e "${CYAN}📋 Сортировка импортов (isort)...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    if ! command -v isort >/dev/null; then
        echo -e "${YELLOW}Устанавливаю isort...${NC}"
        pip install isort
    fi
    isort .
    echo -e "${GREEN}✓ Команда: isort .${NC}"
}

# Дополнительные команды для Docker
cmd_docker_run() {
    echo -e "${CYAN}🐳 Запуск Docker контейнера...${NC}"
    if [ ! -f "Dockerfile" ]; then
        echo -e "${RED}❌ Dockerfile не найден${NC}"
        return
    fi
    local image_name=$(basename "$PROJECT_PATH")
    docker run -d -p 8000:8000 --name "${image_name}_container" "$image_name"
    echo -e "${GREEN}✓ Команда: docker run -d -p 8000:8000 --name ${image_name}_container $image_name${NC}"
}

cmd_docker_stop() {
    echo -e "${CYAN}🛑 Остановка контейнера...${NC}"
    echo -ne "${WHITE}Название контейнера: ${NC}"
    read container_name
    if [ -z "$container_name" ]; then
        container_name=$(basename "$PROJECT_PATH")"_container"
    fi
    docker stop "$container_name"
    echo -e "${GREEN}✓ Команда: docker stop $container_name${NC}"
}

# Дополнительные команды для БД
cmd_pg_dump() {
    echo -e "${CYAN}💾 Создание дампа PostgreSQL...${NC}"
    local dump_file="pg_dump_$(date +%Y%m%d_%H%M%S).sql"
    echo -ne "${WHITE}Имя базы данных: ${NC}"
    read db_name
    if [ -z "$db_name" ]; then
        db_name="myproject"
    fi
    pg_dump -h localhost -U postgres "$db_name" > "$dump_file"
    echo -e "${GREEN}✓ Дамп создан: $dump_file${NC}"
    echo -e "${BLUE}Команда: pg_dump -h localhost -U postgres $db_name > $dump_file${NC}"
}

cmd_pg_restore() {
    echo -e "${CYAN}🔄 Восстановление PostgreSQL...${NC}"
    echo -ne "${WHITE}Путь к файлу дампа: ${NC}"
    read dump_file
    if [ ! -f "$dump_file" ]; then
        echo -e "${RED}❌ Файл не найден: $dump_file${NC}"
        return
    fi
    echo -ne "${WHITE}Имя базы данных: ${NC}"
    read db_name
    if [ -z "$db_name" ]; then
        db_name="myproject"
    fi
    psql -h localhost -U postgres -d "$db_name" < "$dump_file"
    echo -e "${GREEN}✓ База данных восстановлена${NC}"
}

cmd_mysql_connect() {
    echo -e "${CYAN}🗄️ Подключение к MySQL...${NC}"
    echo -ne "${WHITE}Имя базы данных: ${NC}"
    read db_name
    if [ -z "$db_name" ]; then
        db_name="myproject"
    fi
    mysql -u root -p "$db_name"
    echo -e "${GREEN}✓ Команда: mysql -u root -p $db_name${NC}"
}

cmd_mysql_dump() {
    echo -e "${CYAN}💾 Создание дампа MySQL...${NC}"
    local dump_file="mysql_dump_$(date +%Y%m%d_%H%M%S).sql"
    echo -ne "${WHITE}Имя базы данных: ${NC}"
    read db_name
    if [ -z "$db_name" ]; then
        db_name="myproject"
    fi
    mysqldump -u root -p "$db_name" > "$dump_file"
    echo -e "${GREEN}✓ Дамп создан: $dump_file${NC}"
    echo -e "${BLUE}Команда: mysqldump -u root -p $db_name > $dump_file${NC}"
}

cmd_mysql_restore() {
    echo -e "${CYAN}🔄 Восстановление MySQL...${NC}"
    echo -ne "${WHITE}Путь к файлу дампа: ${NC}"
    read dump_file
    if [ ! -f "$dump_file" ]; then
        echo -e "${RED}❌ Файл не найден: $dump_file${NC}"
        return
    fi
    echo -ne "${WHITE}Имя базы данных: ${NC}"
    read db_name
    if [ -z "$db_name" ]; then
        db_name="myproject"
    fi
    mysql -u root -p "$db_name" < "$dump_file"
    echo -e "${GREEN}✓ База данных восстановлена${NC}"
}

# Дополнительные команды
cmd_celery_worker() {
    echo -e "${CYAN}🔄 Запуск Celery worker...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    celery -A myproject worker --loglevel=info
    echo -e "${GREEN}✓ Команда: celery -A myproject worker --loglevel=info${NC}"
}

cmd_celery_beat() {
    echo -e "${CYAN}⏰ Запуск Celery beat...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    celery -A myproject beat --loglevel=info
    echo -e "${GREEN}✓ Команда: celery -A myproject beat --loglevel=info${NC}"
}

cmd_gunicorn() {
    echo -e "${CYAN}🦄 Запуск Gunicorn сервера...${NC}"
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    gunicorn myproject.wsgi:application --bind 0.0.0.0:8000
    echo -e "${GREEN}✓ Команда: gunicorn myproject.wsgi:application --bind 0.0.0.0:8000${NC}"
}

cmd_curl_test() {
    echo -e "${CYAN}🌐 Тест API через curl...${NC}"
    echo -ne "${WHITE}URL для теста: ${NC}"
    read url
    if [ -z "$url" ]; then
        url="http://localhost:8000/"
    fi
    curl -X GET "$url" -H "Content-Type: application/json"
    echo
    echo -e "${GREEN}✓ Команда: curl -X GET $url${NC}"
}

cmd_find_files() {
    echo -e "${CYAN}🔍 Поиск файлов...${NC}"
    echo -ne "${WHITE}Маска файла (*.py): ${NC}"
    read mask
    if [ -z "$mask" ]; then
        mask="*.py"
    fi
    find . -name "$mask" -type f | head -20
    echo -e "${GREEN}✓ Команда: find . -name \"$mask\" -type f${NC}"
}

cmd_grep_search() {
    echo -e "${CYAN}🔎 Поиск в файлах...${NC}"
    echo -ne "${WHITE}Текст для поиска: ${NC}"
    read search_text
    if [ -z "$search_text" ]; then
        echo -e "${RED}❌ Текст не указан${NC}"
        return
    fi
    grep -r "$search_text" . --include="*.py" --include="*.js" --include="*.html" | head -20
    echo -e "${GREEN}✓ Команда: grep -r \"$search_text\" .${NC}"
}

# Проверка зависимостей
check_dependencies() {
    local missing=()
    
    command -v python3 >/dev/null || missing+=("python3")
    command -v docker >/dev/null || missing+=("docker")
    
    if [ ${#missing[@]} -gt 0 ]; then
        echo -e "${YELLOW}⚠️  Рекомендуется установить: ${missing[*]}${NC}"
        sleep 2
    fi
}

# Запуск
echo -e "${CYAN}🚀 Инициализация Backend Commands...${NC}"
loading_animation "Подготовка команд" 2
check_dependencies
main