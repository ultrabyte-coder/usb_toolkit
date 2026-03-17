# Расширенные команды для backend_config.sh - Часть 2
# Продолжение всех недостающих команд

# ═══════════════════════════════════════════════════════════════════════════════
# 🗄️ РАСШИРЕННЫЕ БД
# Зачем: Работа с современными БД (Redis, MongoDB, Elasticsearch)
# Когда использовать: Кэширование, NoSQL данные, поиск, аналитика
# ═══════════════════════════════════════════════════════════════════════════════

# Подключение к Redis - работа с кэшем и сессиями
cmd_redis_connect() {
    echo -e "${CYAN}🔴 Подключение к Redis...${NC}"
    echo -e "${BLUE}Выберите действие:${NC}"
    echo -e "1) Подключиться к локальному Redis"
    echo -e "2) Подключиться к удаленному Redis"
    echo -e "3) Проверить статус Redis"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            if command -v redis-cli >/dev/null; then
                echo -e "${BLUE}Подключаюсь к localhost:6379...${NC}"
                redis-cli
            else
                echo -e "${RED}❌ redis-cli не установлен${NC}"
                echo -e "${BLUE}Установка: sudo apt install redis-tools${NC}"
            fi
            ;;
        2)
            echo -ne "${WHITE}Хост Redis: ${NC}"
            read host
            echo -ne "${WHITE}Порт (6379): ${NC}"
            read port
            echo -ne "${WHITE}Пароль (Enter если нет): ${NC}"
            read -s password
            echo
            
            if [ -n "$password" ]; then
                redis-cli -h "${host:-localhost}" -p "${port:-6379}" -a "$password"
            else
                redis-cli -h "${host:-localhost}" -p "${port:-6379}"
            fi
            ;;
        3)
            if command -v redis-cli >/dev/null; then
                echo -e "${BLUE}Проверяю статус Redis...${NC}"
                redis-cli ping
                echo -e "${BLUE}Информация о сервере:${NC}"
                redis-cli info server | head -10
            else
                echo -e "${RED}❌ redis-cli не установлен${NC}"
            fi
            ;;
    esac
    echo -e "${GREEN}✓ Команда: redis-cli${NC}"
}

# Мониторинг Redis - отслеживание производительности
cmd_redis_monitor() {
    echo -e "${CYAN}📊 Мониторинг Redis...${NC}"
    
    if ! command -v redis-cli >/dev/null; then
        echo -e "${RED}❌ redis-cli не установлен${NC}"
        return
    fi
    
    echo -e "${BLUE}Выберите тип мониторинга:${NC}"
    echo -e "1) Статистика в реальном времени"
    echo -e "2) Информация о памяти"
    echo -e "3) Медленные запросы"
    echo -e "4) Активные соединения"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            echo -e "${BLUE}Мониторинг команд (Ctrl+C для выхода):${NC}"
            redis-cli monitor
            ;;
        2)
            echo -e "${BLUE}Использование памяти:${NC}"
            redis-cli info memory
            ;;
        3)
            echo -e "${BLUE}Медленные запросы:${NC}"
            redis-cli slowlog get 10
            ;;
        4)
            echo -e "${BLUE}Информация о клиентах:${NC}"
            redis-cli info clients
            redis-cli client list
            ;;
    esac
    echo -e "${GREEN}✓ Команда: redis-cli monitor/info${NC}"
}

# Очистка Redis кэша - управление кэшем
cmd_redis_clear() {
    echo -e "${CYAN}🧹 Очистка Redis кэша...${NC}"
    
    if ! command -v redis-cli >/dev/null; then
        echo -e "${RED}❌ redis-cli не установлен${NC}"
        return
    fi
    
    echo -e "${BLUE}Выберите действие:${NC}"
    echo -e "1) Очистить всю БД (FLUSHDB)"
    echo -e "2) Очистить все БД (FLUSHALL)"
    echo -e "3) Удалить ключи по маске"
    echo -e "4) Показать размер БД"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            echo -e "${RED}⚠️  Это удалит все данные в текущей БД!${NC}"
            echo -ne "${YELLOW}Продолжить? (y/N): ${NC}"
            read confirm
            if [[ "$confirm" =~ ^[Yy]$ ]]; then
                redis-cli flushdb
                echo -e "${GREEN}✓ БД очищена${NC}"
            fi
            ;;
        2)
            echo -e "${RED}⚠️  Это удалит ВСЕ данные во ВСЕХ БД!${NC}"
            echo -ne "${YELLOW}Продолжить? (y/N): ${NC}"
            read confirm
            if [[ "$confirm" =~ ^[Yy]$ ]]; then
                redis-cli flushall
                echo -e "${GREEN}✓ Все БД очищены${NC}"
            fi
            ;;
        3)
            echo -ne "${WHITE}Маска ключей (например user:*): ${NC}"
            read pattern
            if [ -n "$pattern" ]; then
                redis-cli --scan --pattern "$pattern" | xargs redis-cli del
                echo -e "${GREEN}✓ Ключи по маске $pattern удалены${NC}"
            fi
            ;;
        4)
            echo -e "${BLUE}Размер БД:${NC}"
            redis-cli dbsize
            echo -e "${BLUE}Информация о памяти:${NC}"
            redis-cli info memory | grep used_memory_human
            ;;
    esac
    echo -e "${GREEN}✓ Команда: redis-cli flushdb/del${NC}"
}

# MongoDB подключение - работа с NoSQL
cmd_mongodb_connect() {
    echo -e "${CYAN}🍃 Подключение к MongoDB...${NC}"
    
    echo -e "${BLUE}Выберите действие:${NC}"
    echo -e "1) Подключиться к локальному MongoDB"
    echo -e "2) Подключиться к удаленному MongoDB"
    echo -e "3) Показать статистику БД"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            if command -v mongo >/dev/null; then
                echo -e "${BLUE}Подключаюсь к localhost:27017...${NC}"
                mongo
            elif command -v mongosh >/dev/null; then
                echo -e "${BLUE}Подключаюсь через mongosh...${NC}"
                mongosh
            else
                echo -e "${RED}❌ MongoDB клиент не установлен${NC}"
                echo -e "${BLUE}Установка: sudo apt install mongodb-clients${NC}"
            fi
            ;;
        2)
            echo -ne "${WHITE}Connection string (mongodb://...): ${NC}"
            read conn_string
            if command -v mongosh >/dev/null; then
                mongosh "$conn_string"
            else
                mongo "$conn_string"
            fi
            ;;
        3)
            echo -e "${BLUE}Статистика MongoDB:${NC}"
            if command -v mongosh >/dev/null; then
                mongosh --eval "db.stats()"
            else
                mongo --eval "db.stats()"
            fi
            ;;
    esac
    echo -e "${GREEN}✓ Команда: mongo/mongosh${NC}"
}

# Elasticsearch запросы - поиск и аналитика
cmd_elasticsearch_query() {
    echo -e "${CYAN}🔍 Elasticsearch запросы...${NC}"
    
    echo -ne "${WHITE}Elasticsearch URL (http://localhost:9200): ${NC}"
    read es_url
    es_url=${es_url:-"http://localhost:9200"}
    
    echo -e "${BLUE}Выберите действие:${NC}"
    echo -e "1) Проверить статус кластера"
    echo -e "2) Показать индексы"
    echo -e "3) Поиск в индексе"
    echo -e "4) Статистика индекса"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            echo -e "${BLUE}Статус кластера:${NC}"
            curl -s "$es_url/_cluster/health?pretty"
            ;;
        2)
            echo -e "${BLUE}Список индексов:${NC}"
            curl -s "$es_url/_cat/indices?v"
            ;;
        3)
            echo -ne "${WHITE}Название индекса: ${NC}"
            read index_name
            echo -ne "${WHITE}Поисковый запрос: ${NC}"
            read query
            curl -s -X GET "$es_url/$index_name/_search" -H 'Content-Type: application/json' -d"{
                \"query\": {
                    \"match\": {
                        \"_all\": \"$query\"
                    }
                }
            }" | python -m json.tool 2>/dev/null || cat
            ;;
        4)
            echo -ne "${WHITE}Название индекса: ${NC}"
            read index_name
            curl -s "$es_url/$index_name/_stats?pretty"
            ;;
    esac
    echo -e "${GREEN}✓ Команда: curl $es_url/_cluster/health${NC}"
}

# Анализ индексов БД - оптимизация запросов
cmd_db_indexes() {
    echo -e "${CYAN}📊 Анализ индексов БД...${NC}"
    
    echo -e "${BLUE}Выберите тип БД:${NC}"
    echo -e "1) PostgreSQL"
    echo -e "2) MySQL"
    echo -e "3) Django ORM"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            echo -e "${BLUE}Анализ индексов PostgreSQL:${NC}"
            echo "
            -- Неиспользуемые индексы
            SELECT schemaname, tablename, indexname, idx_scan
            FROM pg_stat_user_indexes 
            WHERE idx_scan = 0;
            
            -- Размеры индексов
            SELECT schemaname, tablename, indexname, pg_size_pretty(pg_relation_size(indexrelid))
            FROM pg_stat_user_indexes 
            ORDER BY pg_relation_size(indexrelid) DESC;
            " | psql -h localhost -U postgres 2>/dev/null || echo -e "${RED}Подключитесь к PostgreSQL${NC}"
            ;;
        2)
            echo -e "${BLUE}Анализ индексов MySQL:${NC}"
            echo "
            SELECT TABLE_SCHEMA, TABLE_NAME, INDEX_NAME, CARDINALITY
            FROM information_schema.STATISTICS 
            WHERE TABLE_SCHEMA NOT IN ('mysql', 'information_schema', 'performance_schema')
            ORDER BY CARDINALITY DESC;
            " | mysql -u root -p 2>/dev/null || echo -e "${RED}Подключитесь к MySQL${NC}"
            ;;
        3)
            if [ -f "manage.py" ]; then
                echo -e "${BLUE}Django индексы (добавьте в модели):${NC}"
                echo "class Meta:"
                echo "    indexes = ["
                echo "        models.Index(fields=['field_name']),"
                echo "        models.Index(fields=['field1', 'field2']),"
                echo "    ]"
                echo
                echo -e "${BLUE}Проверка медленных запросов Django:${NC}"
                echo "python manage.py shell -c \"
from django.db import connection
print('Queries:', len(connection.queries))
for query in connection.queries[-5:]:
    print(query['time'], query['sql'][:100])
\""
            fi
            ;;
    esac
    echo -e "${GREEN}✓ Команда выполнена${NC}"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 🚀 CI/CD И ДЕПЛОЙ
# Зачем: Автоматизация развертывания, непрерывная интеграция
# Когда использовать: Настройка автодеплоя, создание пайплайнов
# ═══════════════════════════════════════════════════════════════════════════════

# GitHub Actions workflow - создание CI/CD пайплайна
cmd_github_actions() {
    echo -e "${CYAN}🚀 Создание GitHub Actions workflow...${NC}"
    
    mkdir -p .github/workflows
    
    echo -e "${BLUE}Выберите тип проекта:${NC}"
    echo -e "1) Django приложение"
    echo -e "2) FastAPI приложение"
    echo -e "3) Node.js приложение"
    echo -e "4) Docker приложение"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            cat > .github/workflows/django.yml << 'EOF'
name: Django CI/CD

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest
    
    services:
      postgres:
        image: postgres:13
        env:
          POSTGRES_PASSWORD: postgres
          POSTGRES_DB: test_db
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Set up Python
      uses: actions/setup-python@v3
      with:
        python-version: '3.9'
    
    - name: Install dependencies
      run: |
        python -m pip install --upgrade pip
        pip install -r requirements.txt
    
    - name: Run tests
      run: |
        python manage.py test
      env:
        DATABASE_URL: postgres://postgres:postgres@localhost:5432/test_db
    
    - name: Run linting
      run: |
        flake8 .
        black --check .
    
  deploy:
    needs: test
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Deploy to production
      run: |
        echo "Deploy to production server"
        # Добавьте команды деплоя
EOF
            echo -e "${GREEN}✓ Django workflow создан: .github/workflows/django.yml${NC}"
            ;;
        2)
            cat > .github/workflows/fastapi.yml << 'EOF'
name: FastAPI CI/CD

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Set up Python
      uses: actions/setup-python@v3
      with:
        python-version: '3.9'
    
    - name: Install dependencies
      run: |
        python -m pip install --upgrade pip
        pip install -r requirements.txt
    
    - name: Run tests
      run: |
        pytest
    
    - name: Run linting
      run: |
        flake8 .
        black --check .
EOF
            echo -e "${GREEN}✓ FastAPI workflow создан: .github/workflows/fastapi.yml${NC}"
            ;;
        3)
            cat > .github/workflows/node.yml << 'EOF'
name: Node.js CI/CD

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Setup Node.js
      uses: actions/setup-node@v3
      with:
        node-version: '16'
        cache: 'npm'
    
    - name: Install dependencies
      run: npm ci
    
    - name: Run tests
      run: npm test
    
    - name: Run linting
      run: npm run lint
EOF
            echo -e "${GREEN}✓ Node.js workflow создан: .github/workflows/node.yml${NC}"
            ;;
        4)
            cat > .github/workflows/docker.yml << 'EOF'
name: Docker CI/CD

on:
  push:
    branches: [ main ]

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Build Docker image
      run: |
        docker build -t myapp:latest .
    
    - name: Run tests in container
      run: |
        docker run --rm myapp:latest python -m pytest
    
    - name: Login to Docker Hub
      uses: docker/login-action@v2
      with:
        username: ${{ secrets.DOCKER_USERNAME }}
        password: ${{ secrets.DOCKER_PASSWORD }}
    
    - name: Push to Docker Hub
      run: |
        docker tag myapp:latest username/myapp:latest
        docker push username/myapp:latest
EOF
            echo -e "${GREEN}✓ Docker workflow создан: .github/workflows/docker.yml${NC}"
            ;;
    esac
    
    echo -e "${BLUE}Не забудьте добавить секреты в GitHub:${NC}"
    echo -e "- Settings → Secrets → Actions"
    echo -e "- Добавьте необходимые переменные окружения"
}

# Деплой на сервер - развертывание приложения
cmd_deploy_server() {
    echo -e "${CYAN}🚀 Деплой на сервер...${NC}"
    
    echo -ne "${WHITE}IP сервера: ${NC}"
    read server_ip
    echo -ne "${WHITE}Пользователь: ${NC}"
    read username
    echo -ne "${WHITE}Путь на сервере: ${NC}"
    read remote_path
    
    if [ -z "$server_ip" ] || [ -z "$username" ] || [ -z "$remote_path" ]; then
        echo -e "${RED}❌ Не все параметры указаны${NC}"
        return
    fi
    
    echo -e "${BLUE}Выберите метод деплоя:${NC}"
    echo -e "1) rsync (синхронизация файлов)"
    echo -e "2) git pull на сервере"
    echo -e "3) Docker деплой"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            echo -e "${BLUE}Синхронизация файлов...${NC}"
            rsync -avz --exclude='.git' --exclude='venv' --exclude='__pycache__' \
                  . "$username@$server_ip:$remote_path"
            
            echo -e "${BLUE}Перезапуск сервисов на сервере...${NC}"
            ssh "$username@$server_ip" "cd $remote_path && \
                source venv/bin/activate && \
                pip install -r requirements.txt && \
                python manage.py migrate && \
                python manage.py collectstatic --noinput && \
                sudo systemctl restart myapp"
            ;;
        2)
            echo -e "${BLUE}Git pull на сервере...${NC}"
            ssh "$username@$server_ip" "cd $remote_path && \
                git pull origin main && \
                source venv/bin/activate && \
                pip install -r requirements.txt && \
                python manage.py migrate && \
                sudo systemctl restart myapp"
            ;;
        3)
            echo -e "${BLUE}Docker деплой...${NC}"
            docker build -t myapp:latest .
            docker save myapp:latest | ssh "$username@$server_ip" "docker load"
            ssh "$username@$server_ip" "docker stop myapp || true && \
                docker rm myapp || true && \
                docker run -d --name myapp -p 80:8000 myapp:latest"
            ;;
    esac
    
    echo -e "${GREEN}✓ Деплой завершен${NC}"
    echo -e "${GREEN}✓ Команда: rsync/ssh/docker${NC}"
}

# Создание systemd сервиса - автозапуск приложения
cmd_systemd_service() {
    echo -e "${CYAN}⚙️ Создание systemd сервиса...${NC}"
    
    echo -ne "${WHITE}Название сервиса: ${NC}"
    read service_name
    echo -ne "${WHITE}Путь к проекту: ${NC}"
    read project_path
    echo -ne "${WHITE}Команда запуска: ${NC}"
    read exec_command
    echo -ne "${WHITE}Пользователь: ${NC}"
    read service_user
    
    if [ -z "$service_name" ]; then
        service_name="myapp"
    fi
    if [ -z "$project_path" ]; then
        project_path="$PWD"
    fi
    if [ -z "$exec_command" ]; then
        exec_command="gunicorn myproject.wsgi:application --bind 0.0.0.0:8000"
    fi
    if [ -z "$service_user" ]; then
        service_user="$USER"
    fi
    
    service_file="/tmp/${service_name}.service"
    
    cat > "$service_file" << EOF
[Unit]
Description=$service_name Django Application
After=network.target

[Service]
Type=notify
User=$service_user
Group=$service_user
WorkingDirectory=$project_path
Environment=PATH=$project_path/venv/bin
ExecStart=$project_path/venv/bin/$exec_command
ExecReload=/bin/kill -s HUP \$MAINPID
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
    
    echo -e "${GREEN}✓ Сервис создан: $service_file${NC}"
    echo -e "${BLUE}Для установки выполните:${NC}"
    echo "sudo cp $service_file /etc/systemd/system/"
    echo "sudo systemctl daemon-reload"
    echo "sudo systemctl enable $service_name"
    echo "sudo systemctl start $service_name"
    echo "sudo systemctl status $service_name"
    
    echo -ne "${YELLOW}Установить сервис сейчас? (y/N): ${NC}"
    read install_now
    if [[ "$install_now" =~ ^[Yy]$ ]]; then
        sudo cp "$service_file" /etc/systemd/system/
        sudo systemctl daemon-reload
        sudo systemctl enable "$service_name"
        sudo systemctl start "$service_name"
        sudo systemctl status "$service_name" --no-pager
        echo -e "${GREEN}✓ Сервис установлен и запущен${NC}"
    fi
}

# PM2 управление процессами - менеджер процессов для Node.js
cmd_pm2_manage() {
    echo -e "${CYAN}⚡ PM2 управление процессами...${NC}"
    
    if ! command -v pm2 >/dev/null; then
        echo -e "${YELLOW}PM2 не установлен. Устанавливаю...${NC}"
        npm install -g pm2
    fi
    
    echo -e "${BLUE}Выберите действие:${NC}"
    echo -e "1) Запустить приложение"
    echo -e "2) Показать статус"
    echo -e "3) Перезапустить приложение"
    echo -e "4) Остановить приложение"
    echo -e "5) Показать логи"
    echo -e "6) Мониторинг"
    echo -ne "${WHITE}Выбор: ${NC}"
    read choice
    
    case "$choice" in
        1)
            echo -ne "${WHITE}Файл для запуска: ${NC}"
            read app_file
            echo -ne "${WHITE}Название приложения: ${NC}"
            read app_name
            pm2 start "$app_file" --name "${app_name:-myapp}"
            ;;
        2)
            pm2 status
            ;;
        3)
            echo -ne "${WHITE}Название приложения (или all): ${NC}"
            read app_name
            pm2 restart "${app_name:-all}"
            ;;
        4)
            echo -ne "${WHITE}Название приложения (или all): ${NC}"
            read app_name
            pm2 stop "${app_name:-all}"
            ;;
        5)
            echo -ne "${WHITE}Название приложения: ${NC}"
            read app_name
            pm2 logs "$app_name"
            ;;
        6)
            pm2 monit
            ;;
    esac
    echo -e "${GREEN}✓ Команда: pm2 [action]${NC}"
}

# Kubernetes манифесты - создание K8s конфигурации
cmd_kubernetes_manifests() {
    echo -e "${CYAN}☸️ Создание Kubernetes манифестов...${NC}"
    
    mkdir -p k8s
    
    echo -ne "${WHITE}Название приложения: ${NC}"
    read app_name
    echo -ne "${WHITE}Docker образ: ${NC}"
    read docker_image
    echo -ne "${WHITE}Порт приложения: ${NC}"
    read app_port
    
    if [ -z "$app_name" ]; then app_name="myapp"; fi
    if [ -z "$docker_image" ]; then docker_image="myapp:latest"; fi
    if [ -z "$app_port" ]; then app_port="8000"; fi
    
    # Deployment
    cat > k8s/deployment.yaml << EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $app_name
  labels:
    app: $app_name
spec:
  replicas: 3
  selector:
    matchLabels:
      app: $app_name
  template:
    metadata:
      labels:
        app: $app_name
    spec:
      containers:
      - name: $app_name
        image: $docker_image
        ports:
        - containerPort: $app_port
        env:
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: $app_name-secrets
              key: database-url
        resources:
          requests:
            memory: "256Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
EOF
    
    # Service
    cat > k8s/service.yaml << EOF
apiVersion: v1
kind: Service
metadata:
  name: $app_name-service
spec:
  selector:
    app: $app_name
  ports:
    - protocol: TCP
      port: 80
      targetPort: $app_port
  type: LoadBalancer
EOF
    
    # ConfigMap
    cat > k8s/configmap.yaml << EOF
apiVersion: v1
kind: ConfigMap
metadata:
  name: $app_name-config
data:
  DEBUG: "False"
  ALLOWED_HOSTS: "*"
EOF
    
    # Secret (пример)
    cat > k8s/secret.yaml << EOF
apiVersion: v1
kind: Secret
metadata:
  name: $app_name-secrets
type: Opaque
data:
  database-url: cG9zdGdyZXNxbDovL3VzZXI6cGFzc0BkYi9teWRi  # base64 encoded
  secret-key: bXlzZWNyZXRrZXk=  # base64 encoded
EOF
    
    echo -e "${GREEN}✓ Kubernetes манифесты созданы в папке k8s/${NC}"
    echo -e "${BLUE}Для деплоя выполните:${NC}"
    echo "kubectl apply -f k8s/"
    echo "kubectl get pods"
    echo "kubectl get services"
    
    echo -e "${BLUE}Полезные команды:${NC}"
    echo "kubectl logs -f deployment/$app_name"
    echo "kubectl describe pod <pod-name>"
    echo "kubectl exec -it <pod-name> -- /bin/bash"
}

# Продолжение в следующем файле...