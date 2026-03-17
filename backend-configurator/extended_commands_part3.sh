# Расширенные команды для backend_config.sh - Часть 3
# Финальная часть всех недостающих команд

# ═══════════════════════════════════════════════════════════════════════════════
# 📦 СОВРЕМЕННЫЕ МЕНЕДЖЕРЫ ПАКЕТОВ
# Зачем: Современное управление зависимостями, виртуальными окружениями
# Когда использовать: Новые проекты, лучшее управление зависимостями
# ═══════════════════════════════════════════════════════════════════════════════

# Poetry управление - современный менеджер пакетов Python
cmd_poetry_manage() {
    echo -e "${CYAN}📚 Poetry управление...${NC}"
    
    if ! command -v poetry >/dev/null; then
        echo -e "${YELLOW}Poetry не установлен. Устанавливаю...${NC}"
        curl -sSL https://install.python-poetry.org | python3 -
        export PATH="$HOME/.local/bin:$PATH"
    fi
    
    echo -e "${BLUE}Выберите действие:${NC}"
    echo -e "1) Инициализировать новый проект"
    echo -e "2) Установить зависимости"
    echo -e "3) Добавить пакет"
    echo -e "4) Удалить пакет"
    echo -e "5) Показать зависимости"
    echo -e "6) Обновить зависимости"
    echo -e "7) Экспорт в requirements.txt"
    echo -e "8) Активировать shell"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            echo -ne "${WHITE}Название проекта: ${NC}"
            read project_name
            poetry new "${project_name:-myproject}"
            echo -e "${GREEN}✓ Проект создан${NC}"
            ;;
        2)
            poetry install
            echo -e "${GREEN}✓ Зависимости установлены${NC}"
            ;;
        3)
            echo -ne "${WHITE}Название пакета: ${NC}"
            read package_name
            echo -ne "${WHITE}Группа (main/dev): ${NC}"
            read group
            if [ "$group" = "dev" ]; then
                poetry add --group dev "$package_name"
            else
                poetry add "$package_name"
            fi
            ;;
        4)
            echo -ne "${WHITE}Название пакета: ${NC}"
            read package_name
            poetry remove "$package_name"
            ;;
        5)
            poetry show --tree
            ;;
        6)
            poetry update
            ;;
        7)
            poetry export -f requirements.txt --output requirements.txt
            echo -e "${GREEN}✓ requirements.txt создан${NC}"
            ;;
        8)
            poetry shell
            ;;
    esac
    echo -e "${GREEN}✓ Команда: poetry [action]${NC}"
}

# Pipenv команды - альтернативный менеджер пакетов
cmd_pipenv_commands() {
    echo -e "${CYAN}🐍 Pipenv команды...${NC}"
    
    if ! command -v pipenv >/dev/null; then
        echo -e "${YELLOW}Pipenv не установлен. Устанавливаю...${NC}"
        pip install --user pipenv
    fi
    
    echo -e "${BLUE}Выберите действие:${NC}"
    echo -e "1) Создать виртуальное окружение"
    echo -e "2) Установить зависимости"
    echo -e "3) Добавить пакет"
    echo -e "4) Удалить пакет"
    echo -e "5) Активировать shell"
    echo -e "6) Показать граф зависимостей"
    echo -e "7) Проверить безопасность"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            pipenv --python 3.9
            echo -e "${GREEN}✓ Окружение создано${NC}"
            ;;
        2)
            pipenv install
            echo -e "${GREEN}✓ Зависимости установлены${NC}"
            ;;
        3)
            echo -ne "${WHITE}Название пакета: ${NC}"
            read package_name
            echo -ne "${WHITE}Для разработки? (y/N): ${NC}"
            read is_dev
            if [[ "$is_dev" =~ ^[Yy]$ ]]; then
                pipenv install --dev "$package_name"
            else
                pipenv install "$package_name"
            fi
            ;;
        4)
            echo -ne "${WHITE}Название пакета: ${NC}"
            read package_name
            pipenv uninstall "$package_name"
            ;;
        5)
            pipenv shell
            ;;
        6)
            pipenv graph
            ;;
        7)
            pipenv check
            ;;
    esac
    echo -e "${GREEN}✓ Команда: pipenv [action]${NC}"
}

# npm/yarn для фронтенда - управление JS зависимостями
cmd_npm_yarn() {
    echo -e "${CYAN}📦 npm/yarn управление...${NC}"
    
    echo -e "${BLUE}Выберите менеджер пакетов:${NC}"
    echo -e "1) npm"
    echo -e "2) yarn"
    echo -ne "${WHITE}Выбор: ${NC}"
    read manager_choice
    
    if [ "$manager_choice" = "2" ]; then
        manager="yarn"
        if ! command -v yarn >/dev/null; then
            echo -e "${YELLOW}Yarn не установлен. Устанавливаю...${NC}"
            npm install -g yarn
        fi
    else
        manager="npm"
    fi
    
    echo -e "${BLUE}Выберите действие:${NC}"
    echo -e "1) Инициализировать проект"
    echo -e "2) Установить зависимости"
    echo -e "3) Добавить пакет"
    echo -e "4) Удалить пакет"
    echo -e "5) Обновить пакеты"
    echo -e "6) Аудит безопасности"
    echo -e "7) Показать устаревшие пакеты"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            $manager init
            ;;
        2)
            $manager install
            ;;
        3)
            echo -ne "${WHITE}Название пакета: ${NC}"
            read package_name
            echo -ne "${WHITE}Для разработки? (y/N): ${NC}"
            read is_dev
            if [[ "$is_dev" =~ ^[Yy]$ ]]; then
                if [ "$manager" = "yarn" ]; then
                    yarn add --dev "$package_name"
                else
                    npm install --save-dev "$package_name"
                fi
            else
                $manager add "$package_name" 2>/dev/null || npm install --save "$package_name"
            fi
            ;;
        4)
            echo -ne "${WHITE}Название пакета: ${NC}"
            read package_name
            $manager remove "$package_name" 2>/dev/null || npm uninstall "$package_name"
            ;;
        5)
            if [ "$manager" = "yarn" ]; then
                yarn upgrade
            else
                npm update
            fi
            ;;
        6)
            if [ "$manager" = "yarn" ]; then
                yarn audit
            else
                npm audit
            fi
            ;;
        7)
            if [ "$manager" = "yarn" ]; then
                yarn outdated
            else
                npm outdated
            fi
            ;;
    esac
    echo -e "${GREEN}✓ Команда: $manager [action]${NC}"
}

# Проверка устаревших пакетов - обновление зависимостей
cmd_check_outdated() {
    echo -e "${CYAN}📊 Проверка устаревших пакетов...${NC}"
    
    echo -e "${BLUE}Выберите тип проекта:${NC}"
    echo -e "1) Python (pip)"
    echo -e "2) Python (Poetry)"
    echo -e "3) Node.js (npm)"
    echo -e "4) Node.js (yarn)"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            if [ -d "venv" ]; then
                source venv/bin/activate
            fi
            echo -e "${BLUE}Устаревшие Python пакеты:${NC}"
            pip list --outdated
            echo
            echo -e "${BLUE}Обновить все пакеты? (ОСТОРОЖНО!)${NC}"
            echo -ne "${YELLOW}Продолжить? (y/N): ${NC}"
            read confirm
            if [[ "$confirm" =~ ^[Yy]$ ]]; then
                pip list --outdated --format=freeze | grep -v '^\-e' | cut -d = -f 1 | xargs -n1 pip install -U
            fi
            ;;
        2)
            if command -v poetry >/dev/null; then
                echo -e "${BLUE}Устаревшие пакеты (Poetry):${NC}"
                poetry show --outdated
                echo -ne "${YELLOW}Обновить все? (y/N): ${NC}"
                read confirm
                if [[ "$confirm" =~ ^[Yy]$ ]]; then
                    poetry update
                fi
            else
                echo -e "${RED}❌ Poetry не установлен${NC}"
            fi
            ;;
        3)
            echo -e "${BLUE}Устаревшие npm пакеты:${NC}"
            npm outdated
            echo -ne "${YELLOW}Обновить все? (y/N): ${NC}"
            read confirm
            if [[ "$confirm" =~ ^[Yy]$ ]]; then
                npm update
            fi
            ;;
        4)
            if command -v yarn >/dev/null; then
                echo -e "${BLUE}Устаревшие yarn пакеты:${NC}"
                yarn outdated
                echo -ne "${YELLOW}Обновить все? (y/N): ${NC}"
                read confirm
                if [[ "$confirm" =~ ^[Yy]$ ]]; then
                    yarn upgrade
                fi
            else
                echo -e "${RED}❌ Yarn не установлен${NC}"
            fi
            ;;
    esac
    echo -e "${GREEN}✓ Команда выполнена${NC}"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 🔄 ОЧЕРЕДИ И КЭШИРОВАНИЕ
# Зачем: Асинхронная обработка задач, ускорение приложения
# Когда использовать: Фоновые задачи, кэширование данных, очереди
# ═══════════════════════════════════════════════════════════════════════════════

# RabbitMQ управление - брокер сообщений
cmd_rabbitmq_manage() {
    echo -e "${CYAN}🐰 RabbitMQ управление...${NC}"
    
    echo -e "${BLUE}Выберите действие:${NC}"
    echo -e "1) Проверить статус RabbitMQ"
    echo -e "2) Показать очереди"
    echo -e "3) Создать пользователя"
    echo -e "4) Показать соединения"
    echo -e "5) Очистить очередь"
    echo -e "6) Веб-интерфейс управления"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            if command -v rabbitmqctl >/dev/null; then
                sudo rabbitmqctl status
            else
                echo -e "${RED}❌ RabbitMQ не установлен${NC}"
                echo -e "${BLUE}Установка: sudo apt install rabbitmq-server${NC}"
            fi
            ;;
        2)
            sudo rabbitmqctl list_queues name messages consumers
            ;;
        3)
            echo -ne "${WHITE}Имя пользователя: ${NC}"
            read username
            echo -ne "${WHITE}Пароль: ${NC}"
            read -s password
            echo
            sudo rabbitmqctl add_user "$username" "$password"
            sudo rabbitmqctl set_user_tags "$username" administrator
            sudo rabbitmqctl set_permissions -p / "$username" ".*" ".*" ".*"
            echo -e "${GREEN}✓ Пользователь $username создан${NC}"
            ;;
        4)
            sudo rabbitmqctl list_connections
            ;;
        5)
            echo -ne "${WHITE}Название очереди: ${NC}"
            read queue_name
            sudo rabbitmqctl purge_queue "$queue_name"
            ;;
        6)
            echo -e "${BLUE}Включаю веб-интерфейс управления...${NC}"
            sudo rabbitmq-plugins enable rabbitmq_management
            echo -e "${GREEN}✓ Веб-интерфейс доступен на http://localhost:15672${NC}"
            echo -e "${BLUE}Логин: guest, Пароль: guest${NC}"
            ;;
    esac
    echo -e "${GREEN}✓ Команда: rabbitmqctl [action]${NC}"
}

# Memcached операции - кэширование в памяти
cmd_memcached_ops() {
    echo -e "${CYAN}💾 Memcached операции...${NC}"
    
    echo -e "${BLUE}Выберите действие:${NC}"
    echo -e "1) Проверить статус Memcached"
    echo -e "2) Статистика кэша"
    echo -e "3) Очистить весь кэш"
    echo -e "4) Получить значение по ключу"
    echo -e "5) Установить значение"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            if pgrep memcached >/dev/null; then
                echo -e "${GREEN}✓ Memcached запущен${NC}"
                ps aux | grep memcached | grep -v grep
            else
                echo -e "${RED}❌ Memcached не запущен${NC}"
                echo -e "${BLUE}Запуск: sudo systemctl start memcached${NC}"
            fi
            ;;
        2)
            echo "stats" | nc localhost 11211
            ;;
        3)
            echo -e "${RED}⚠️  Это очистит весь кэш!${NC}"
            echo -ne "${YELLOW}Продолжить? (y/N): ${NC}"
            read confirm
            if [[ "$confirm" =~ ^[Yy]$ ]]; then
                echo "flush_all" | nc localhost 11211
                echo -e "${GREEN}✓ Кэш очищен${NC}"
            fi
            ;;
        4)
            echo -ne "${WHITE}Ключ: ${NC}"
            read key
            echo "get $key" | nc localhost 11211
            ;;
        5)
            echo -ne "${WHITE}Ключ: ${NC}"
            read key
            echo -ne "${WHITE}Значение: ${NC}"
            read value
            echo -ne "${WHITE}Время жизни (секунды): ${NC}"
            read ttl
            echo "set $key 0 ${ttl:-3600} ${#value}" | nc localhost 11211
            echo "$value" | nc localhost 11211
            ;;
    esac
    echo -e "${GREEN}✓ Команда: nc localhost 11211${NC}"
}

# Мониторинг очередей - отслеживание задач
cmd_monitor_queues() {
    echo -e "${CYAN}📊 Мониторинг очередей...${NC}"
    
    echo -e "${BLUE}Выберите тип очередей:${NC}"
    echo -e "1) Celery (Redis backend)"
    echo -e "2) Celery (RabbitMQ backend)"
    echo -e "3) Django RQ (Redis)"
    echo -e "4) Общий мониторинг Redis"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            if [ -d "venv" ]; then
                source venv/bin/activate
            fi
            echo -e "${BLUE}Celery статистика (Redis):${NC}"
            if command -v celery >/dev/null; then
                celery -A myproject inspect stats 2>/dev/null || echo "Укажите правильное имя проекта"
                echo -e "${BLUE}Активные задачи:${NC}"
                celery -A myproject inspect active 2>/dev/null
            else
                echo -e "${RED}❌ Celery не установлен${NC}"
            fi
            ;;
        2)
            echo -e "${BLUE}RabbitMQ очереди:${NC}"
            sudo rabbitmqctl list_queues name messages consumers 2>/dev/null || \
            echo -e "${RED}❌ RabbitMQ недоступен${NC}"
            ;;
        3)
            if [ -d "venv" ]; then
                source venv/bin/activate
            fi
            echo -e "${BLUE}Django RQ статистика:${NC}"
            if [ -f "manage.py" ]; then
                python manage.py rq_stats 2>/dev/null || echo "Django RQ не настроен"
            fi
            ;;
        4)
            echo -e "${BLUE}Redis очереди:${NC}"
            if command -v redis-cli >/dev/null; then
                redis-cli info keyspace
                echo -e "${BLUE}Ключи очередей:${NC}"
                redis-cli keys "*queue*" | head -10
                redis-cli keys "*celery*" | head -10
            else
                echo -e "${RED}❌ Redis недоступен${NC}"
            fi
            ;;
    esac
    echo -e "${GREEN}✓ Команда выполнена${NC}"
}

# Очистка всех кэшей - полная очистка
cmd_clear_all_caches() {
    echo -e "${CYAN}🧹 Очистка всех кэшей...${NC}"
    
    echo -e "${RED}⚠️  Это очистит все виды кэша!${NC}"
    echo -ne "${YELLOW}Продолжить? (y/N): ${NC}"
    read confirm
    
    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
        return
    fi
    
    echo -e "${BLUE}Очищаю Redis кэш...${NC}"
    if command -v redis-cli >/dev/null; then
        redis-cli flushall
        echo -e "${GREEN}✓ Redis очищен${NC}"
    fi
    
    echo -e "${BLUE}Очищаю Memcached...${NC}"
    if pgrep memcached >/dev/null; then
        echo "flush_all" | nc localhost 11211
        echo -e "${GREEN}✓ Memcached очищен${NC}"
    fi
    
    echo -e "${BLUE}Очищаю Django кэш...${NC}"
    if [ -f "manage.py" ]; then
        if [ -d "venv" ]; then
            source venv/bin/activate
        fi
        python manage.py clear_cache 2>/dev/null || echo "Django кэш недоступен"
    fi
    
    echo -e "${BLUE}Очищаю системный кэш...${NC}"
    sudo sync && sudo sysctl -w vm.drop_caches=3 2>/dev/null || echo "Нет прав для очистки системного кэша"
    
    echo -e "${BLUE}Очищаю npm кэш...${NC}"
    if command -v npm >/dev/null; then
        npm cache clean --force
        echo -e "${GREEN}✓ npm кэш очищен${NC}"
    fi
    
    echo -e "${BLUE}Очищаю pip кэш...${NC}"
    pip cache purge 2>/dev/null || echo "pip кэш недоступен"
    
    echo -e "${GREEN}✓ Все кэши очищены${NC}"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 📝 ЛОГИРОВАНИЕ И ОТЛАДКА
# Зачем: Диагностика проблем, отладка приложения, мониторинг ошибок
# Когда использовать: Поиск багов, анализ производительности, отладка
# ═══════════════════════════════════════════════════════════════════════════════

# Настройка логирования - конфигурация логов
cmd_setup_logging() {
    echo -e "${CYAN}📝 Настройка логирования...${NC}"
    
    echo -e "${BLUE}Выберите тип проекта:${NC}"
    echo -e "1) Django проект"
    echo -e "2) FastAPI проект"
    echo -e "3) Flask проект"
    echo -e "4) Общий Python проект"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            echo -e "${BLUE}Создаю конфигурацию логирования для Django...${NC}"
            cat >> settings.py << 'EOF'

# Настройка логирования
LOGGING = {
    'version': 1,
    'disable_existing_loggers': False,
    'formatters': {
        'verbose': {
            'format': '{levelname} {asctime} {module} {process:d} {thread:d} {message}',
            'style': '{',
        },
        'simple': {
            'format': '{levelname} {message}',
            'style': '{',
        },
    },
    'handlers': {
        'file': {
            'level': 'INFO',
            'class': 'logging.FileHandler',
            'filename': 'django.log',
            'formatter': 'verbose',
        },
        'console': {
            'level': 'DEBUG',
            'class': 'logging.StreamHandler',
            'formatter': 'simple',
        },
    },
    'root': {
        'handlers': ['console', 'file'],
        'level': 'INFO',
    },
    'loggers': {
        'django': {
            'handlers': ['console', 'file'],
            'level': 'INFO',
            'propagate': False,
        },
        'django.db.backends': {
            'handlers': ['console'],
            'level': 'DEBUG',
            'propagate': False,
        },
    },
}
EOF
            echo -e "${GREEN}✓ Конфигурация добавлена в settings.py${NC}"
            ;;
        2)
            echo -e "${BLUE}Создаю конфигурацию для FastAPI...${NC}"
            cat > logging_config.py << 'EOF'
import logging
import sys
from pathlib import Path

# Создаем папку для логов
Path("logs").mkdir(exist_ok=True)

# Настройка логирования
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(name)s - %(levelname)s - %(message)s",
    handlers=[
        logging.FileHandler("logs/app.log"),
        logging.StreamHandler(sys.stdout)
    ]
)

logger = logging.getLogger(__name__)
EOF
            echo -e "${GREEN}✓ Файл logging_config.py создан${NC}"
            ;;
        3)
            echo -e "${BLUE}Создаю конфигурацию для Flask...${NC}"
            cat > logging_config.py << 'EOF'
import logging
from logging.handlers import RotatingFileHandler
import os

def setup_logging(app):
    if not app.debug:
        if not os.path.exists('logs'):
            os.mkdir('logs')
        
        file_handler = RotatingFileHandler('logs/app.log', maxBytes=10240, backupCount=10)
        file_handler.setFormatter(logging.Formatter(
            '%(asctime)s %(levelname)s: %(message)s [in %(pathname)s:%(lineno)d]'
        ))
        file_handler.setLevel(logging.INFO)
        app.logger.addHandler(file_handler)
        
        app.logger.setLevel(logging.INFO)
        app.logger.info('Application startup')
EOF
            echo -e "${GREEN}✓ Файл logging_config.py создан${NC}"
            ;;
        4)
            echo -e "${BLUE}Создаю общую конфигурацию Python...${NC}"
            cat > logging_config.py << 'EOF'
import logging
import logging.config

LOGGING_CONFIG = {
    'version': 1,
    'disable_existing_loggers': False,
    'formatters': {
        'standard': {
            'format': '%(asctime)s [%(levelname)s] %(name)s: %(message)s'
        },
    },
    'handlers': {
        'default': {
            'level': 'INFO',
            'formatter': 'standard',
            'class': 'logging.StreamHandler',
        },
        'file': {
            'level': 'INFO',
            'formatter': 'standard',
            'class': 'logging.FileHandler',
            'filename': 'app.log',
            'mode': 'a',
        },
    },
    'loggers': {
        '': {
            'handlers': ['default', 'file'],
            'level': 'INFO',
            'propagate': False
        }
    }
}

logging.config.dictConfig(LOGGING_CONFIG)
logger = logging.getLogger(__name__)
EOF
            echo -e "${GREEN}✓ Файл logging_config.py создан${NC}"
            ;;
    esac
    
    echo -e "${BLUE}Создаю пример использования...${NC}"
    cat > example_logging.py << 'EOF'
import logging

# Получаем логгер
logger = logging.getLogger(__name__)

# Примеры использования
logger.debug("Отладочное сообщение")
logger.info("Информационное сообщение")
logger.warning("Предупреждение")
logger.error("Ошибка")
logger.critical("Критическая ошибка")

# Логирование исключений
try:
    result = 1 / 0
except Exception as e:
    logger.exception("Произошла ошибка: %s", e)
EOF
    
    echo -e "${GREEN}✓ Пример создан: example_logging.py${NC}"
}

# Python дебаггер - отладка кода
cmd_python_debugger() {
    echo -e "${CYAN}🐛 Python дебаггер...${NC}"
    
    echo -e "${BLUE}Выберите дебаггер:${NC}"
    echo -e "1) pdb (встроенный)"
    echo -e "2) ipdb (улучшенный)"
    echo -e "3) pudb (визуальный)"
    echo -e "4) Добавить точку останова в код"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            echo -e "${BLUE}Запуск pdb:${NC}"
            echo -ne "${WHITE}Путь к Python файлу: ${NC}"
            read python_file
            if [ -f "$python_file" ]; then
                python -m pdb "$python_file"
            else
                echo -e "${RED}❌ Файл не найден${NC}"
            fi
            ;;
        2)
            if [ -d "venv" ]; then
                source venv/bin/activate
            fi
            if ! pip show ipdb >/dev/null 2>&1; then
                echo -e "${YELLOW}Устанавливаю ipdb...${NC}"
                pip install ipdb
            fi
            echo -ne "${WHITE}Путь к Python файлу: ${NC}"
            read python_file
            if [ -f "$python_file" ]; then
                python -m ipdb "$python_file"
            else
                echo -e "${RED}❌ Файл не найден${NC}"
            fi
            ;;
        3)
            if [ -d "venv" ]; then
                source venv/bin/activate
            fi
            if ! pip show pudb >/dev/null 2>&1; then
                echo -e "${YELLOW}Устанавливаю pudb...${NC}"
                pip install pudb
            fi
            echo -ne "${WHITE}Путь к Python файлу: ${NC}"
            read python_file
            if [ -f "$python_file" ]; then
                python -m pudb "$python_file"
            else
                echo -e "${RED}❌ Файл не найден${NC}"
            fi
            ;;
        4)
            echo -e "${BLUE}Добавьте в код точку останова:${NC}"
            echo
            echo -e "${GREEN}Для pdb:${NC}"
            echo "import pdb; pdb.set_trace()"
            echo
            echo -e "${GREEN}Для ipdb:${NC}"
            echo "import ipdb; ipdb.set_trace()"
            echo
            echo -e "${GREEN}Для Python 3.7+:${NC}"
            echo "breakpoint()"
            echo
            echo -e "${BLUE}Команды дебаггера:${NC}"
            echo "n - следующая строка"
            echo "s - войти в функцию"
            echo "c - продолжить выполнение"
            echo "l - показать код"
            echo "p <variable> - показать переменную"
            echo "pp <variable> - красиво показать переменную"
            echo "q - выйти"
            ;;
    esac
    echo -e "${GREEN}✓ Команда: python -m pdb/ipdb/pudb${NC}"
}

# Профилирование памяти - анализ использования памяти
cmd_memory_profiling() {
    echo -e "${CYAN}🧠 Профилирование памяти...${NC}"
    
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    
    echo -e "${BLUE}Выберите инструмент:${NC}"
    echo -e "1) memory_profiler (построчно)"
    echo -e "2) tracemalloc (встроенный)"
    echo -e "3) pympler (детальный анализ)"
    echo -e "4) objgraph (граф объектов)"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            if ! pip show memory_profiler >/dev/null 2>&1; then
                echo -e "${YELLOW}Устанавливаю memory_profiler...${NC}"
                pip install memory_profiler psutil
            fi
            echo -ne "${WHITE}Путь к Python файлу: ${NC}"
            read python_file
            if [ -f "$python_file" ]; then
                echo -e "${BLUE}Добавьте @profile перед функциями для анализа${NC}"
                python -m memory_profiler "$python_file"
            fi
            ;;
        2)
            echo -e "${BLUE}Создаю пример с tracemalloc:${NC}"
            cat > memory_trace_example.py << 'EOF'
import tracemalloc

# Начинаем трассировку
tracemalloc.start()

# Ваш код здесь
data = []
for i in range(100000):
    data.append(i)

# Получаем статистику
current, peak = tracemalloc.get_traced_memory()
print(f"Текущее использование: {current / 1024 / 1024:.1f} MB")
print(f"Пиковое использование: {peak / 1024 / 1024:.1f} MB")

# Останавливаем трассировку
tracemalloc.stop()
EOF
            python memory_trace_example.py
            ;;
        3)
            if ! pip show pympler >/dev/null 2>&1; then
                echo -e "${YELLOW}Устанавливаю pympler...${NC}"
                pip install pympler
            fi
            echo -e "${BLUE}Создаю пример с pympler:${NC}"
            cat > pympler_example.py << 'EOF'
from pympler import tracker, muppy, summary

# Трекер изменений памяти
tr = tracker.SummaryTracker()

# Ваш код здесь
data = [i for i in range(10000)]

# Показать изменения
tr.print_diff()

# Снимок всех объектов
all_objects = muppy.get_objects()
sum1 = summary.summarize(all_objects)
summary.print_(sum1)
EOF
            python pympler_example.py
            ;;
        4)
            if ! pip show objgraph >/dev/null 2>&1; then
                echo -e "${YELLOW}Устанавливаю objgraph...${NC}"
                pip install objgraph
            fi
            echo -e "${BLUE}Создаю пример с objgraph:${NC}"
            cat > objgraph_example.py << 'EOF'
import objgraph

# Показать самые частые типы объектов
objgraph.show_most_common_types()

# Показать рост объектов
objgraph.show_growth()

# Найти утечки памяти
# objgraph.show_backrefs([obj], filename='refs.png')
EOF
            python objgraph_example.py
            ;;
    esac
    echo -e "${GREEN}✓ Команда выполнена${NC}"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 🌍 API И МИКРОСЕРВИСЫ
# Зачем: Документирование API, тестирование, работа с микросервисами
# Когда использовать: Создание API, документация, интеграция сервисов
# ═══════════════════════════════════════════════════════════════════════════════

# OpenAPI/Swagger генерация - автодокументация API
cmd_openapi_swagger() {
    echo -e "${CYAN}📚 OpenAPI/Swagger генерация...${NC}"
    
    echo -e "${BLUE}Выберите фреймворк:${NC}"
    echo -e "1) Django REST Framework"
    echo -e "2) FastAPI"
    echo -e "3) Flask"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            if [ -d "venv" ]; then
                source venv/bin/activate
            fi
            echo -e "${BLUE}Настройка Swagger для Django REST Framework...${NC}"
            pip install drf-yasg
            
            echo -e "${BLUE}Добавьте в settings.py:${NC}"
            echo "INSTALLED_APPS = ["
            echo "    ..."
            echo "    'rest_framework',"
            echo "    'drf_yasg',"
            echo "]"
            echo
            echo -e "${BLUE}Добавьте в urls.py:${NC}"
            cat > swagger_urls_example.py << 'EOF'
from django.urls import path, include
from rest_framework import permissions
from drf_yasg.views import get_schema_view
from drf_yasg import openapi

schema_view = get_schema_view(
   openapi.Info(
      title="My API",
      default_version='v1',
      description="API документация",
      contact=openapi.Contact(email="contact@myapi.local"),
   ),
   public=True,
   permission_classes=[permissions.AllowAny],
)

urlpatterns = [
    path('swagger/', schema_view.with_ui('swagger', cache_timeout=0), name='schema-swagger-ui'),
    path('redoc/', schema_view.with_ui('redoc', cache_timeout=0), name='schema-redoc'),
]
EOF
            echo -e "${GREEN}✓ Пример создан: swagger_urls_example.py${NC}"
            ;;
        2)
            echo -e "${BLUE}FastAPI автоматически генерирует OpenAPI документацию${NC}"
            cat > fastapi_swagger_example.py << 'EOF'
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI(
    title="My API",
    description="API документация",
    version="1.0.0",
)

class Item(BaseModel):
    name: str
    description: str = None
    price: float

@app.get("/")
def read_root():
    """Главная страница API"""
    return {"Hello": "World"}

@app.post("/items/")
def create_item(item: Item):
    """Создать новый элемент"""
    return item

# Документация доступна на:
# http://localhost:8000/docs (Swagger UI)
# http://localhost:8000/redoc (ReDoc)
EOF
            echo -e "${GREEN}✓ Пример создан: fastapi_swagger_example.py${NC}"
            ;;
        3)
            if [ -d "venv" ]; then
                source venv/bin/activate
            fi
            echo -e "${BLUE}Настройка Swagger для Flask...${NC}"
            pip install flask-restx
            
            cat > flask_swagger_example.py << 'EOF'
from flask import Flask
from flask_restx import Api, Resource, fields

app = Flask(__name__)
api = Api(app, doc='/docs/', title='My API', description='API документация')

# Модель для документации
item_model = api.model('Item', {
    'name': fields.String(required=True, description='Название'),
    'description': fields.String(description='Описание'),
    'price': fields.Float(required=True, description='Цена')
})

@api.route('/items')
class ItemList(Resource):
    @api.doc('list_items')
    def get(self):
        """Получить список элементов"""
        return []
    
    @api.doc('create_item')
    @api.expect(item_model)
    def post(self):
        """Создать новый элемент"""
        return api.payload

if __name__ == '__main__':
    app.run(debug=True)
    # Документация доступна на http://localhost:5000/docs/
EOF
            echo -e "${GREEN}✓ Пример создан: flask_swagger_example.py${NC}"
            ;;
    esac
    echo -e "${GREEN}✓ Команда выполнена${NC}"
}

# GraphQL запросы - работа с GraphQL API
cmd_graphql_query() {
    echo -e "${CYAN}🔍 GraphQL запросы...${NC}"
    
    echo -ne "${WHITE}GraphQL endpoint URL: ${NC}"
    read graphql_url
    
    if [ -z "$graphql_url" ]; then
        graphql_url="http://localhost:8000/graphql"
    fi
    
    echo -e "${BLUE}Выберите действие:${NC}"
    echo -e "1) Простой запрос"
    echo -e "2) Запрос с переменными"
    echo -e "3) Мутация"
    echo -e "4) Интроспекция схемы"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            echo -ne "${WHITE}GraphQL запрос: ${NC}"
            read query
            curl -X POST "$graphql_url" \
                -H "Content-Type: application/json" \
                -d "{\"query\": \"$query\"}" | python -m json.tool 2>/dev/null || cat
            ;;
        2)
            echo -ne "${WHITE}GraphQL запрос: ${NC}"
            read query
            echo -ne "${WHITE}Переменные (JSON): ${NC}"
            read variables
            curl -X POST "$graphql_url" \
                -H "Content-Type: application/json" \
                -d "{\"query\": \"$query\", \"variables\": $variables}" | python -m json.tool 2>/dev/null || cat
            ;;
        3)
            echo -e "${BLUE}Пример мутации:${NC}"
            echo "mutation CreateUser(\$name: String!) {"
            echo "  createUser(name: \$name) {"
            echo "    id"
            echo "    name"
            echo "  }"
            echo "}"
            ;;
        4)
            echo -e "${BLUE}Получаю схему GraphQL...${NC}"
            curl -X POST "$graphql_url" \
                -H "Content-Type: application/json" \
                -d '{"query": "query IntrospectionQuery { __schema { types { name } } }"}' | \
                python -m json.tool 2>/dev/null || cat
            ;;
    esac
    echo -e "${GREEN}✓ Команда: curl -X POST $graphql_url${NC}"
}

# API документация - создание документации
cmd_api_documentation() {
    echo -e "${CYAN}📖 Создание API документации...${NC}"
    
    echo -e "${BLUE}Выберите тип документации:${NC}"
    echo -e "1) README.md с примерами API"
    echo -e "2) Postman коллекция"
    echo -e "3) OpenAPI спецификация"
    echo -e "4) Insomnia коллекция"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            cat > API_DOCUMENTATION.md << 'EOF'
# API Документация

## Базовый URL
```
http://localhost:8000/api/v1
```

## Аутентификация
```bash
# Получение токена
curl -X POST http://localhost:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username": "user", "password": "pass"}'

# Использование токена
curl -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:8000/api/users/
```

## Endpoints

### GET /users/
Получить список пользователей

**Параметры запроса:**
- `page` (int, optional) - Номер страницы
- `limit` (int, optional) - Количество элементов на странице

**Пример запроса:**
```bash
curl -H "Authorization: Bearer TOKEN" \
  "http://localhost:8000/api/users/?page=1&limit=10"
```

**Пример ответа:**
```json
{
  "count": 100,
  "next": "http://localhost:8000/api/users/?page=2",
  "previous": null,
  "results": [
    {
      "id": 1,
      "username": "john_doe",
      "email": "john@example.com"
    }
  ]
}
```

### POST /users/
Создать нового пользователя

**Тело запроса:**
```json
{
  "username": "new_user",
  "email": "user@example.com",
  "password": "secure_password"
}
```

**Пример запроса:**
```bash
curl -X POST http://localhost:8000/api/users/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer TOKEN" \
  -d '{"username": "new_user", "email": "user@example.com", "password": "secure_password"}'
```

## Коды ошибок
- `400` - Неверный запрос
- `401` - Не авторизован
- `403` - Доступ запрещен
- `404` - Не найдено
- `500` - Внутренняя ошибка сервера
EOF
            echo -e "${GREEN}✓ Документация создана: API_DOCUMENTATION.md${NC}"
            ;;
        2)
            cat > postman_collection.json << 'EOF'
{
  "info": {
    "name": "My API Collection",
    "description": "API коллекция для тестирования",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
    {
      "name": "Auth",
      "item": [
        {
          "name": "Login",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"username\": \"{{username}}\",\n  \"password\": \"{{password}}\"\n}"
            },
            "url": {
              "raw": "{{base_url}}/api/auth/login",
              "host": ["{{base_url}}"],
              "path": ["api", "auth", "login"]
            }
          }
        }
      ]
    },
    {
      "name": "Users",
      "item": [
        {
          "name": "Get Users",
          "request": {
            "method": "GET",
            "header": [
              {
                "key": "Authorization",
                "value": "Bearer {{token}}"
              }
            ],
            "url": {
              "raw": "{{base_url}}/api/users/",
              "host": ["{{base_url}}"],
              "path": ["api", "users", ""]
            }
          }
        }
      ]
    }
  ],
  "variable": [
    {
      "key": "base_url",
      "value": "http://localhost:8000"
    },
    {
      "key": "username",
      "value": "admin"
    },
    {
      "key": "password",
      "value": "password"
    },
    {
      "key": "token",
      "value": ""
    }
  ]
}
EOF
            echo -e "${GREEN}✓ Postman коллекция создана: postman_collection.json${NC}"
            echo -e "${BLUE}Импортируйте файл в Postman${NC}"
            ;;
        3)
            cat > openapi.yaml << 'EOF'
openapi: 3.0.0
info:
  title: My API
  description: API документация
  version: 1.0.0
  contact:
    email: api@example.com

servers:
  - url: http://localhost:8000/api/v1
    description: Development server

paths:
  /users/:
    get:
      summary: Получить список пользователей
      tags:
        - Users
      parameters:
        - name: page
          in: query
          description: Номер страницы
          schema:
            type: integer
            default: 1
        - name: limit
          in: query
          description: Количество элементов
          schema:
            type: integer
            default: 20
      responses:
        '200':
          description: Успешный ответ
          content:
            application/json:
              schema:
                type: object
                properties:
                  count:
                    type: integer
                  results:
                    type: array
                    items:
                      $ref: '#/components/schemas/User'
    post:
      summary: Создать пользователя
      tags:
        - Users
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/UserCreate'
      responses:
        '201':
          description: Пользователь создан
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/User'

components:
  schemas:
    User:
      type: object
      properties:
        id:
          type: integer
        username:
          type: string
        email:
          type: string
          format: email
    UserCreate:
      type: object
      required:
        - username
        - email
        - password
      properties:
        username:
          type: string
        email:
          type: string
          format: email
        password:
          type: string
          minLength: 8

  securitySchemes:
    BearerAuth:
      type: http
      scheme: bearer
      bearerFormat: JWT

security:
  - BearerAuth: []
EOF
            echo -e "${GREEN}✓ OpenAPI спецификация создана: openapi.yaml${NC}"
            echo -e "${BLUE}Просмотр: https://editor.swagger.io/${NC}"
            ;;
        4)
            cat > insomnia_collection.json << 'EOF'
{
  "_type": "export",
  "__export_format": 4,
  "resources": [
    {
      "_id": "req_login",
      "_type": "request",
      "name": "Login",
      "method": "POST",
      "url": "{{ _.base_url }}/api/auth/login",
      "headers": [
        {
          "name": "Content-Type",
          "value": "application/json"
        }
      ],
      "body": {
        "mimeType": "application/json",
        "text": "{\n  \"username\": \"admin\",\n  \"password\": \"password\"\n}"
      }
    },
    {
      "_id": "req_users",
      "_type": "request",
      "name": "Get Users",
      "method": "GET",
      "url": "{{ _.base_url }}/api/users/",
      "headers": [
        {
          "name": "Authorization",
          "value": "Bearer {{ _.token }}"
        }
      ]
    }
  ],
  "environment": {
    "base_url": "http://localhost:8000",
    "token": ""
  }
}
EOF
            echo -e "${GREEN}✓ Insomnia коллекция создана: insomnia_collection.json${NC}"
            echo -e "${BLUE}Импортируйте файл в Insomnia${NC}"
            ;;
    esac
    echo -e "${GREEN}✓ Документация создана${NC}"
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
    echo -e "${GREEN}✓ Команда: find . -name "$mask" -type f${NC}"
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
    echo -e "${GREEN}✓ Команда: grep -r "$search_text" .${NC}"
}

echo -e "${GREEN}✓ Все расширенные команды загружены${NC}"