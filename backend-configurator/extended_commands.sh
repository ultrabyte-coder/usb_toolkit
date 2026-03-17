# Расширенные команды для backend_config.sh
# Все недостающие команды для полноценной бэкенд разработки

# ═══════════════════════════════════════════════════════════════════════════════
# 🔧 СИСТЕМНЫЙ МОНИТОРИНГ
# Зачем: Контроль ресурсов сервера, диагностика проблем производительности
# Когда использовать: При медленной работе приложения, высокой нагрузке
# ═══════════════════════════════════════════════════════════════════════════════

# Мониторинг процессов - показывает какие процессы потребляют ресурсы
cmd_system_processes() {
    echo -e "${CYAN}📊 Мониторинг процессов системы...${NC}"
    echo -e "${BLUE}Выберите инструмент:${NC}"
    echo -e "1) htop (интерактивный)"
    echo -e "2) ps aux (список процессов)"
    echo -e "3) top (базовый мониторинг)"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1) 
            if command -v htop >/dev/null; then
                htop
            else
                echo -e "${YELLOW}Устанавливаю htop...${NC}"
                sudo apt-get install htop -y 2>/dev/null || sudo yum install htop -y 2>/dev/null
                htop
            fi
            ;;
        2) ps aux | head -20 ;;
        3) top ;;
        *) ps aux | head -20 ;;
    esac
    echo -e "${GREEN}✓ Команда выполнена${NC}"
}

# Использование диска - проверка свободного места
cmd_disk_usage() {
    echo -e "${CYAN}💾 Анализ использования диска...${NC}"
    echo -e "${BLUE}Общее использование:${NC}"
    df -h
    echo
    echo -e "${BLUE}Топ-10 самых больших папок в текущей директории:${NC}"
    du -sh */ 2>/dev/null | sort -hr | head -10
    echo -e "${GREEN}✓ Команда: df -h && du -sh */ | sort -hr${NC}"
}

# Использование памяти - контроль RAM и swap
cmd_memory_usage() {
    echo -e "${CYAN}🧠 Анализ использования памяти...${NC}"
    echo -e "${BLUE}Общая информация о памяти:${NC}"
    free -h
    echo
    echo -e "${BLUE}Топ-10 процессов по использованию памяти:${NC}"
    ps aux --sort=-%mem | head -11
    echo -e "${GREEN}✓ Команда: free -h && ps aux --sort=-%mem${NC}"
}

# Сетевые подключения - активные соединения и порты
cmd_network_connections() {
    echo -e "${CYAN}🌐 Анализ сетевых подключений...${NC}"
    echo -e "${BLUE}Активные соединения:${NC}"
    if command -v ss >/dev/null; then
        ss -tuln
        echo -e "${GREEN}✓ Команда: ss -tuln${NC}"
    else
        netstat -tuln
        echo -e "${GREEN}✓ Команда: netstat -tuln${NC}"
    fi
    echo
    echo -e "${BLUE}Процессы, использующие сеть:${NC}"
    if command -v ss >/dev/null; then
        ss -tulpn | grep LISTEN | head -10
    else
        netstat -tulpn | grep LISTEN | head -10
    fi
}

# Системные логи - просмотр логов системы
cmd_system_logs() {
    echo -e "${CYAN}📋 Просмотр системных логов...${NC}"
    echo -e "${BLUE}Выберите тип логов:${NC}"
    echo -e "1) Последние системные события (journalctl)"
    echo -e "2) Логи веб-сервера (nginx/apache)"
    echo -e "3) Логи приложения (tail -f)"
    echo -e "4) Ошибки системы"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1) 
            if command -v journalctl >/dev/null; then
                journalctl -n 50 --no-pager
                echo -e "${GREEN}✓ Команда: journalctl -n 50${NC}"
            else
                tail -50 /var/log/syslog 2>/dev/null || tail -50 /var/log/messages
                echo -e "${GREEN}✓ Команда: tail -50 /var/log/syslog${NC}"
            fi
            ;;
        2) 
            tail -50 /var/log/nginx/error.log 2>/dev/null || \
            tail -50 /var/log/apache2/error.log 2>/dev/null || \
            echo -e "${RED}Логи веб-сервера не найдены${NC}"
            ;;
        3)
            echo -ne "${WHITE}Путь к лог-файлу: ${NC}"
            read log_file
            if [ -f "$log_file" ]; then
                tail -f "$log_file"
            else
                echo -e "${RED}Файл не найден: $log_file${NC}"
            fi
            ;;
        4)
            if command -v journalctl >/dev/null; then
                journalctl -p err -n 20 --no-pager
            else
                grep -i error /var/log/syslog | tail -20 2>/dev/null
            fi
            ;;
    esac
}

# Проверка портов - какие порты заняты
cmd_check_ports() {
    echo -e "${CYAN}🔍 Проверка занятых портов...${NC}"
    echo -e "${BLUE}Часто используемые порты в разработке:${NC}"
    
    ports=(80 443 8000 8080 3000 5000 5432 3306 6379 27017 9200)
    for port in "${ports[@]}"; do
        if command -v lsof >/dev/null; then
            result=$(lsof -i :$port 2>/dev/null)
            if [ -n "$result" ]; then
                echo -e "${GREEN}✓ Порт $port занят:${NC}"
                echo "$result" | head -2
            else
                echo -e "${RED}✗ Порт $port свободен${NC}"
            fi
        else
            if netstat -tuln 2>/dev/null | grep -q ":$port "; then
                echo -e "${GREEN}✓ Порт $port занят${NC}"
            else
                echo -e "${RED}✗ Порт $port свободен${NC}"
            fi
        fi
    done
    echo -e "${GREEN}✓ Команда: lsof -i :PORT${NC}"
}

# Убить процесс по порту - освобождение заблокированного порта
cmd_kill_process_by_port() {
    echo -e "${CYAN}💀 Завершение процесса по порту...${NC}"
    echo -ne "${WHITE}Номер порта: ${NC}"
    read port
    
    if [ -z "$port" ]; then
        echo -e "${RED}❌ Порт не указан${NC}"
        return
    fi
    
    if command -v lsof >/dev/null; then
        pid=$(lsof -ti :$port)
        if [ -n "$pid" ]; then
            echo -e "${YELLOW}Найден процесс PID: $pid${NC}"
            lsof -i :$port
            echo -ne "${RED}Завершить процесс? (y/N): ${NC}"
            read confirm
            if [[ "$confirm" =~ ^[Yy]$ ]]; then
                kill -9 $pid
                echo -e "${GREEN}✓ Процесс завершен${NC}"
            fi
        else
            echo -e "${BLUE}Порт $port свободен${NC}"
        fi
    else
        echo -e "${RED}lsof не установлен. Установите: sudo apt install lsof${NC}"
    fi
    echo -e "${GREEN}✓ Команда: lsof -ti :$port | xargs kill -9${NC}"
}

# Очистка системного кэша - освобождение памяти
cmd_clear_system_cache() {
    echo -e "${CYAN}🧹 Очистка системного кэша...${NC}"
    echo -e "${RED}⚠️  Требуются права администратора${NC}"
    echo -ne "${YELLOW}Продолжить? (y/N): ${NC}"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        echo -e "${BLUE}Очистка кэша страниц...${NC}"
        sudo sync && sudo sysctl -w vm.drop_caches=1
        echo -e "${BLUE}Очистка кэша dentries и inodes...${NC}"
        sudo sysctl -w vm.drop_caches=2
        echo -e "${BLUE}Полная очистка кэша...${NC}"
        sudo sysctl -w vm.drop_caches=3
        echo -e "${GREEN}✓ Системный кэш очищен${NC}"
    fi
    echo -e "${GREEN}✓ Команда: sudo sysctl -w vm.drop_caches=3${NC}"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 🌐 NGINX И ВЕБ-СЕРВЕР
# Зачем: Управление веб-сервером, проверка конфигурации, SSL сертификатов
# Когда использовать: При настройке продакшена, проблемах с доступностью сайта
# ═══════════════════════════════════════════════════════════════════════════════

# Проверка конфигурации Nginx - валидация настроек
cmd_nginx_test_config() {
    echo -e "${CYAN}🔧 Проверка конфигурации Nginx...${NC}"
    if command -v nginx >/dev/null; then
        nginx -t
        echo -e "${GREEN}✓ Команда: nginx -t${NC}"
    else
        echo -e "${RED}❌ Nginx не установлен${NC}"
        echo -e "${BLUE}Установка: sudo apt install nginx${NC}"
    fi
}

# Перезагрузка Nginx - применение изменений конфигурации
cmd_nginx_reload() {
    echo -e "${CYAN}🔄 Перезагрузка Nginx...${NC}"
    if command -v nginx >/dev/null; then
        echo -e "${BLUE}Проверяю конфигурацию...${NC}"
        if nginx -t; then
            sudo systemctl reload nginx
            echo -e "${GREEN}✓ Nginx перезагружен${NC}"
        else
            echo -e "${RED}❌ Ошибка в конфигурации. Перезагрузка отменена${NC}"
        fi
    else
        echo -e "${RED}❌ Nginx не установлен${NC}"
    fi
    echo -e "${GREEN}✓ Команда: nginx -t && sudo systemctl reload nginx${NC}"
}

# Статус Nginx - проверка работы сервера
cmd_nginx_status() {
    echo -e "${CYAN}📊 Статус Nginx...${NC}"
    if command -v nginx >/dev/null; then
        sudo systemctl status nginx --no-pager
        echo
        echo -e "${BLUE}Активные соединения:${NC}"
        if [ -f /var/log/nginx/access.log ]; then
            echo "Последние 5 запросов:"
            tail -5 /var/log/nginx/access.log
        fi
    else
        echo -e "${RED}❌ Nginx не установлен${NC}"
    fi
    echo -e "${GREEN}✓ Команда: systemctl status nginx${NC}"
}

# Тест SSL сертификата - проверка валидности сертификата
cmd_ssl_test() {
    echo -e "${CYAN}🔐 Тест SSL сертификата...${NC}"
    echo -ne "${WHITE}Домен для проверки: ${NC}"
    read domain
    
    if [ -z "$domain" ]; then
        echo -e "${RED}❌ Домен не указан${NC}"
        return
    fi
    
    echo -e "${BLUE}Проверяю SSL сертификат для $domain...${NC}"
    if command -v openssl >/dev/null; then
        echo | openssl s_client -servername "$domain" -connect "$domain:443" 2>/dev/null | \
        openssl x509 -noout -dates -subject -issuer
        echo -e "${GREEN}✓ Команда: openssl s_client -connect $domain:443${NC}"
    else
        echo -e "${RED}❌ OpenSSL не установлен${NC}"
    fi
}

# Проверка доступности сайта - тест HTTP ответов
cmd_website_check() {
    echo -e "${CYAN}🌍 Проверка доступности сайта...${NC}"
    echo -ne "${WHITE}URL для проверки: ${NC}"
    read url
    
    if [ -z "$url" ]; then
        url="http://localhost:8000"
    fi
    
    echo -e "${BLUE}Проверяю доступность $url...${NC}"
    if command -v curl >/dev/null; then
        response=$(curl -s -o /dev/null -w "%{http_code}" "$url")
        echo -e "${BLUE}HTTP код ответа: $response${NC}"
        
        if [ "$response" = "200" ]; then
            echo -e "${GREEN}✓ Сайт доступен${NC}"
        else
            echo -e "${RED}❌ Проблемы с доступностью${NC}"
        fi
        
        echo -e "${BLUE}Время ответа:${NC}"
        curl -s -o /dev/null -w "Время подключения: %{time_connect}s\nВремя ответа: %{time_total}s\n" "$url"
    else
        echo -e "${RED}❌ curl не установлен${NC}"
    fi
    echo -e "${GREEN}✓ Команда: curl -s -o /dev/null -w \"%{http_code}\" $url${NC}"
}

# Анализ логов Nginx - поиск ошибок и статистика
cmd_nginx_logs_analysis() {
    echo -e "${CYAN}📊 Анализ логов Nginx...${NC}"
    
    access_log="/var/log/nginx/access.log"
    error_log="/var/log/nginx/error.log"
    
    if [ -f "$error_log" ]; then
        echo -e "${BLUE}Последние ошибки:${NC}"
        tail -10 "$error_log"
        echo
    fi
    
    if [ -f "$access_log" ]; then
        echo -e "${BLUE}Топ-10 IP адресов:${NC}"
        awk '{print $1}' "$access_log" | sort | uniq -c | sort -nr | head -10
        echo
        echo -e "${BLUE}Топ-10 запрашиваемых страниц:${NC}"
        awk '{print $7}' "$access_log" | sort | uniq -c | sort -nr | head -10
        echo
        echo -e "${BLUE}Коды ответов:${NC}"
        awk '{print $9}' "$access_log" | sort | uniq -c | sort -nr
    else
        echo -e "${RED}❌ Лог файлы не найдены${NC}"
    fi
    echo -e "${GREEN}✓ Команда: tail /var/log/nginx/*.log${NC}"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 🔐 БЕЗОПАСНОСТЬ И SSL
# Зачем: Обеспечение безопасности приложения, проверка уязвимостей
# Когда использовать: Перед деплоем, регулярные проверки безопасности
# ═══════════════════════════════════════════════════════════════════════════════

# Генерация SSH ключей - создание ключей для безопасного подключения
cmd_generate_ssh_keys() {
    echo -e "${CYAN}🔑 Генерация SSH ключей...${NC}"
    echo -ne "${WHITE}Email для ключа: ${NC}"
    read email
    
    if [ -z "$email" ]; then
        email="user@example.com"
    fi
    
    key_path="$HOME/.ssh/id_rsa"
    if [ -f "$key_path" ]; then
        echo -e "${YELLOW}⚠️  SSH ключ уже существует${NC}"
        echo -ne "${YELLOW}Создать новый? (y/N): ${NC}"
        read confirm
        if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
            return
        fi
    fi
    
    ssh-keygen -t rsa -b 4096 -C "$email" -f "$key_path"
    echo -e "${GREEN}✓ SSH ключ создан${NC}"
    echo -e "${BLUE}Публичный ключ:${NC}"
    cat "$key_path.pub"
    echo
    echo -e "${BLUE}Добавьте этот ключ на GitHub/GitLab/сервер${NC}"
    echo -e "${GREEN}✓ Команда: ssh-keygen -t rsa -b 4096 -C \"$email\"${NC}"
}

# Проверка SSL сертификата - детальная информация о сертификате
cmd_check_ssl_cert() {
    echo -e "${CYAN}🔐 Проверка SSL сертификата...${NC}"
    echo -ne "${WHITE}Домен или IP: ${NC}"
    read target
    
    if [ -z "$target" ]; then
        echo -e "${RED}❌ Цель не указана${NC}"
        return
    fi
    
    echo -e "${BLUE}Проверяю сертификат для $target...${NC}"
    if command -v openssl >/dev/null; then
        echo | openssl s_client -servername "$target" -connect "$target:443" 2>/dev/null | \
        openssl x509 -noout -text | grep -E "(Subject:|Issuer:|Not Before|Not After)"
        
        echo -e "${BLUE}Проверка срока действия:${NC}"
        expiry=$(echo | openssl s_client -servername "$target" -connect "$target:443" 2>/dev/null | \
                openssl x509 -noout -enddate | cut -d= -f2)
        echo "Сертификат действителен до: $expiry"
    else
        echo -e "${RED}❌ OpenSSL не установлен${NC}"
    fi
    echo -e "${GREEN}✓ Команда: openssl s_client -connect $target:443${NC}"
}

# Сканирование портов - проверка открытых портов
cmd_port_scan() {
    echo -e "${CYAN}🔍 Сканирование портов...${NC}"
    echo -ne "${WHITE}IP или домен для сканирования: ${NC}"
    read target
    
    if [ -z "$target" ]; then
        target="localhost"
    fi
    
    if command -v nmap >/dev/null; then
        echo -e "${BLUE}Сканирую популярные порты на $target...${NC}"
        nmap -F "$target"
        echo -e "${GREEN}✓ Команда: nmap -F $target${NC}"
    else
        echo -e "${YELLOW}nmap не установлен. Использую базовое сканирование...${NC}"
        echo -e "${BLUE}Проверяю основные порты:${NC}"
        ports=(22 80 443 3306 5432 6379 27017)
        for port in "${ports[@]}"; do
            if timeout 3 bash -c "</dev/tcp/$target/$port" 2>/dev/null; then
                echo -e "${GREEN}✓ Порт $port открыт${NC}"
            else
                echo -e "${RED}✗ Порт $port закрыт${NC}"
            fi
        done
        echo -e "${BLUE}Установите nmap для полного сканирования: sudo apt install nmap${NC}"
    fi
}

# Проверка уязвимостей - сканирование Python пакетов
cmd_security_check() {
    echo -e "${CYAN}🛡️ Проверка уязвимостей в зависимостях...${NC}"
    
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    
    if command -v safety >/dev/null; then
        echo -e "${BLUE}Проверяю известные уязвимости...${NC}"
        safety check
    else
        echo -e "${YELLOW}Устанавливаю safety...${NC}"
        pip install safety
        safety check
    fi
    
    if [ -f "requirements.txt" ]; then
        echo -e "${BLUE}Проверяю requirements.txt...${NC}"
        safety check -r requirements.txt
    fi
    
    echo -e "${GREEN}✓ Команда: safety check${NC}"
}

# Аудит зависимостей - проверка устаревших и небезопасных пакетов
cmd_audit_dependencies() {
    echo -e "${CYAN}🔍 Аудит зависимостей...${NC}"
    
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    
    echo -e "${BLUE}Устаревшие пакеты:${NC}"
    pip list --outdated
    
    echo -e "${BLUE}Проверка безопасности:${NC}"
    if command -v safety >/dev/null; then
        safety check
    else
        pip install safety
        safety check
    fi
    
    if [ -f "package.json" ]; then
        echo -e "${BLUE}Проверяю npm пакеты...${NC}"
        if command -v npm >/dev/null; then
            npm audit
        fi
    fi
    
    echo -e "${GREEN}✓ Команда: pip list --outdated && safety check${NC}"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 📊 ПРОИЗВОДИТЕЛЬНОСТЬ
# Зачем: Оптимизация скорости работы приложения, поиск узких мест
# Когда использовать: При медленной работе, перед релизом, оптимизация
# ═══════════════════════════════════════════════════════════════════════════════

# Профилирование Python кода - поиск медленных участков
cmd_python_profiling() {
    echo -e "${CYAN}⚡ Профилирование Python кода...${NC}"
    echo -ne "${WHITE}Путь к Python файлу: ${NC}"
    read python_file
    
    if [ ! -f "$python_file" ]; then
        echo -e "${RED}❌ Файл не найден: $python_file${NC}"
        return
    fi
    
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    
    echo -e "${BLUE}Выберите тип профилирования:${NC}"
    echo -e "1) cProfile (встроенный)"
    echo -e "2) line_profiler (построчно)"
    echo -e "3) memory_profiler (память)"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            python -m cProfile -s cumulative "$python_file"
            echo -e "${GREEN}✓ Команда: python -m cProfile -s cumulative $python_file${NC}"
            ;;
        2)
            if ! pip show line_profiler >/dev/null 2>&1; then
                pip install line_profiler
            fi
            kernprof -l -v "$python_file"
            echo -e "${GREEN}✓ Команда: kernprof -l -v $python_file${NC}"
            ;;
        3)
            if ! pip show memory_profiler >/dev/null 2>&1; then
                pip install memory_profiler
            fi
            python -m memory_profiler "$python_file"
            echo -e "${GREEN}✓ Команда: python -m memory_profiler $python_file${NC}"
            ;;
    esac
}

# Анализ медленных запросов БД - поиск проблемных запросов
cmd_db_slow_queries() {
    echo -e "${CYAN}🐌 Анализ медленных запросов БД...${NC}"
    echo -e "${BLUE}Выберите тип БД:${NC}"
    echo -e "1) PostgreSQL"
    echo -e "2) MySQL"
    echo -e "3) Django ORM (показать запросы)"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            echo -e "${BLUE}PostgreSQL медленные запросы:${NC}"
            echo "SELECT query, mean_time, calls FROM pg_stat_statements ORDER BY mean_time DESC LIMIT 10;" | \
            psql -h localhost -U postgres 2>/dev/null || \
            echo -e "${RED}Подключитесь к PostgreSQL и выполните: SELECT query, mean_time, calls FROM pg_stat_statements ORDER BY mean_time DESC LIMIT 10;${NC}"
            ;;
        2)
            echo -e "${BLUE}MySQL медленные запросы:${NC}"
            echo "SELECT * FROM mysql.slow_log ORDER BY start_time DESC LIMIT 10;" | \
            mysql -u root -p 2>/dev/null || \
            echo -e "${RED}Включите slow query log в MySQL${NC}"
            ;;
        3)
            if [ -f "manage.py" ]; then
                echo -e "${BLUE}Добавьте в settings.py для отладки запросов:${NC}"
                echo "LOGGING = {"
                echo "    'version': 1,"
                echo "    'handlers': {"
                echo "        'console': {'class': 'logging.StreamHandler'},"
                echo "    },"
                echo "    'loggers': {"
                echo "        'django.db.backends': {"
                echo "            'handlers': ['console'],"
                echo "            'level': 'DEBUG',"
                echo "        },"
                echo "    },"
                echo "}"
            fi
            ;;
    esac
    echo -e "${GREEN}✓ Команда выполнена${NC}"
}

# Мониторинг в реальном времени - отслеживание ресурсов
cmd_realtime_monitoring() {
    echo -e "${CYAN}📊 Мониторинг в реальном времени...${NC}"
    echo -e "${BLUE}Выберите инструмент:${NC}"
    echo -e "1) htop (процессы)"
    echo -e "2) iotop (диск I/O)"
    echo -e "3) nethogs (сеть по процессам)"
    echo -e "4) watch (команда каждые N секунд)"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            if command -v htop >/dev/null; then
                htop
            else
                echo -e "${YELLOW}Устанавливаю htop...${NC}"
                sudo apt-get install htop -y 2>/dev/null
                htop
            fi
            ;;
        2)
            if command -v iotop >/dev/null; then
                sudo iotop
            else
                echo -e "${YELLOW}Установите iotop: sudo apt install iotop${NC}"
            fi
            ;;
        3)
            if command -v nethogs >/dev/null; then
                sudo nethogs
            else
                echo -e "${YELLOW}Установите nethogs: sudo apt install nethogs${NC}"
            fi
            ;;
        4)
            echo -ne "${WHITE}Команда для мониторинга: ${NC}"
            read cmd
            echo -ne "${WHITE}Интервал (секунды): ${NC}"
            read interval
            watch -n "${interval:-2}" "$cmd"
            ;;
    esac
    echo -e "${GREEN}✓ Мониторинг завершен${NC}"
}

# Бенчмарк API - тестирование производительности API
cmd_api_benchmark() {
    echo -e "${CYAN}🚀 Бенчмарк API...${NC}"
    echo -ne "${WHITE}URL для тестирования: ${NC}"
    read url
    
    if [ -z "$url" ]; then
        url="http://localhost:8000/"
    fi
    
    echo -e "${BLUE}Выберите инструмент:${NC}"
    echo -e "1) ab (Apache Bench)"
    echo -e "2) wrk (современный)"
    echo -e "3) curl (простой тест)"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            if command -v ab >/dev/null; then
                echo -ne "${WHITE}Количество запросов: ${NC}"
                read requests
                echo -ne "${WHITE}Конкурентность: ${NC}"
                read concurrency
                ab -n "${requests:-100}" -c "${concurrency:-10}" "$url"
                echo -e "${GREEN}✓ Команда: ab -n $requests -c $concurrency $url${NC}"
            else
                echo -e "${YELLOW}Установите ab: sudo apt install apache2-utils${NC}"
            fi
            ;;
        2)
            if command -v wrk >/dev/null; then
                echo -ne "${WHITE}Длительность (например 30s): ${NC}"
                read duration
                echo -ne "${WHITE}Потоки: ${NC}"
                read threads
                echo -ne "${WHITE}Соединения: ${NC}"
                read connections
                wrk -t"${threads:-4}" -c"${connections:-100}" -d"${duration:-30s}" "$url"
                echo -e "${GREEN}✓ Команда: wrk -t$threads -c$connections -d$duration $url${NC}"
            else
                echo -e "${YELLOW}Установите wrk: sudo apt install wrk${NC}"
            fi
            ;;
        3)
            echo -e "${BLUE}Простой тест производительности:${NC}"
            time curl -s "$url" > /dev/null
            echo -e "${GREEN}✓ Команда: time curl -s $url${NC}"
            ;;
    esac
}

# Анализ размера пакетов - оптимизация зависимостей
cmd_package_size_analysis() {
    echo -e "${CYAN}📦 Анализ размера пакетов...${NC}"
    
    if [ -d "venv" ]; then
        source venv/bin/activate
    fi
    
    echo -e "${BLUE}Размеры установленных пакетов:${NC}"
    if command -v pip-autoremove >/dev/null; then
        pip-autoremove --list
    else
        pip list --format=freeze | while read package; do
            name=$(echo "$package" | cut -d'=' -f1)
            size=$(pip show "$name" 2>/dev/null | grep "Location:" | head -1)
            if [ -n "$size" ]; then
                location=$(echo "$size" | cut -d' ' -f2)
                if [ -d "$location/$name" ]; then
                    du -sh "$location/$name" 2>/dev/null
                fi
            fi
        done | sort -hr | head -20
    fi
    
    if [ -f "requirements.txt" ]; then
        echo -e "${BLUE}Анализ requirements.txt:${NC}"
        wc -l requirements.txt
        echo -e "${BLUE}Топ зависимости по размеру:${NC}"
        cat requirements.txt | head -10
    fi
    
    echo -e "${GREEN}✓ Команда: pip list && du -sh site-packages/*${NC}"
}

# Продолжение следует в следующем файле...