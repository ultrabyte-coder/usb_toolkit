#!/bin/bash

# System Monitor - Мониторинг системы в реальном времени
# Красивый интерфейс с графиками и статистикой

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

# Получение статистики CPU
get_cpu_usage() {
    grep 'cpu ' /proc/stat | awk '{usage=($2+$4)*100/($2+$4+$5)} END {printf "%.1f", usage}'
}

# Получение статистики RAM
get_memory_usage() {
    free | grep Mem | awk '{printf "%.1f", $3/$2 * 100.0}'
}

# Получение статистики диска
get_disk_usage() {
    df / | tail -1 | awk '{print $5}' | sed 's/%//'
}

# Получение температуры
get_temperature() {
    if [ -f /sys/class/thermal/thermal_zone0/temp ]; then
        temp=$(cat /sys/class/thermal/thermal_zone0/temp)
        echo "scale=1; $temp/1000" | bc 2>/dev/null || echo "N/A"
    else
        echo "N/A"
    fi
}

# Рисование прогресс-бара
draw_progress_bar() {
    local value=$1
    local max_width=30
    local filled=$(echo "scale=0; $value * $max_width / 100" | bc 2>/dev/null || echo 0)
    local empty=$((max_width - filled))
    
    # Защита от некорректных значений
    [[ ! "$filled" =~ ^[0-9]+$ ]] && filled=0
    [[ $filled -gt $max_width ]] && filled=$max_width
    [[ $filled -lt 0 ]] && filled=0
    
    empty=$((max_width - filled))
    
    printf "["
    for ((i=0; i<filled; i++)); do printf "█"; done
    for ((i=0; i<empty; i++)); do printf "░"; done
    # Просто выводим как строку
    printf "] %s%%\n" "$value"
}

# Получение топ процессов
get_top_processes() {
    ps aux --sort=-%cpu | head -6 | tail -5 | awk '{printf "%-12s %5.1f%% %5.1f%% %s\n", $1, $3, $4, $11}'
}

# Получение сетевой статистики
get_network_stats() {
    if [ -f /proc/net/dev ]; then
        awk '/eth0|wlan0|enp|wlp/ {
            rx_bytes += $2
            tx_bytes += $10
        } END {
            printf "ПОЛУЧЕНО: %.1f МБ  ОТПРАВЛЕНО: %.1f МБ\n", rx_bytes/1024/1024, tx_bytes/1024/1024
        }' /proc/net/dev
    else
        echo "СЕТЬ: НЕДОСТУПНО"
    fi
}

# Главный экран мониторинга (ручное обновление)
show_monitor() {
    while true; do
        clear
        
        # Заголовок
            echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
            echo -e "${PURPLE}║${NC}                  ${WHITE}📊 МОНИТОР СИСТЕМЫ${NC}                          ${PURPLE}║${NC}"
            echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
            echo
            
            # Системная информация
            echo -e "${CYAN}🖥️  ИНФОРМАЦИЯ О СИСТЕМЕ:${NC}"
            
            # Определяем OS
            local os_info="Unknown"
            if [ -f /etc/os-release ]; then
                os_info=$(grep '^PRETTY_NAME=' /etc/os-release 2>/dev/null | cut -d'"' -f2)
                [ -z "$os_info" ] && os_info=$(grep '^NAME=' /etc/os-release 2>/dev/null | cut -d'"' -f2)
            fi
            if [ -z "$os_info" ] || [ "$os_info" = "Unknown" ]; then
                if [ -f /etc/redhat-release ]; then
                    os_info=$(cat /etc/redhat-release 2>/dev/null)
                elif command -v lsb_release >/dev/null 2>&1; then
                    os_info=$(lsb_release -d 2>/dev/null | cut -f2)
                else
                    os_info="$(uname -s) $(uname -r)"
                fi
            fi
            
            echo -e "${WHITE}OS:${NC} $os_info"
            echo -e "${WHITE}ИМЯ ХОСТА:${NC} $(hostname)"
            echo -e "${WHITE}ВРЕМЯ РАБОТЫ:${NC} $(uptime -p | sed 's/up/работает/; s/days/дней/; s/day/день/; s/hours/часов/; s/hour/час/; s/minutes/минут/; s/minute/минута/')"
            echo -e "${WHITE}ЯДРО:${NC} $(uname -r)"
            echo -e "${WHITE}АРХИТЕКТУРА:${NC} $(uname -m)"
            echo
            
            # CPU мониторинг
            cpu_usage=$(get_cpu_usage)
            echo -e "${YELLOW}🔥 ЗАГРУЗКА ПРОЦЕССОРА:${NC}"
            printf "   "
            if (( $(echo "$cpu_usage > 80" | bc -l) )); then
                echo -ne "${RED}"
            elif (( $(echo "$cpu_usage > 50" | bc -l) )); then
                echo -ne "${YELLOW}"
            else
                echo -ne "${GREEN}"
            fi
            draw_progress_bar "$cpu_usage"
            echo -e "${NC}"
            
            # Memory мониторинг
            mem_usage=$(get_memory_usage)
            echo -e "${BLUE}💾 ИСПОЛЬЗОВАНИЕ ПАМЯТИ:${NC}"
            printf "   "
            if (( $(echo "$mem_usage > 80" | bc -l) )); then
                echo -ne "${RED}"
            elif (( $(echo "$mem_usage > 50" | bc -l) )); then
                echo -ne "${YELLOW}"
            else
                echo -ne "${GREEN}"
            fi
            draw_progress_bar "$mem_usage"
            echo -e "${NC}"
            
            # Disk мониторинг
            disk_usage=$(get_disk_usage)
            echo -e "${PURPLE}💿 ИСПОЛЬЗОВАНИЕ ДИСКА (/):${NC}"
            printf "   "
            if (( disk_usage > 80 )); then
                echo -ne "${RED}"
            elif (( disk_usage > 50 )); then
                echo -ne "${YELLOW}"
            else
                echo -ne "${GREEN}"
            fi
            draw_progress_bar "$disk_usage"
            echo -e "${NC}"
            
            # Температура
            temp=$(get_temperature)
            echo -e "${RED}🌡️ ТЕМПЕРАТУРА: ${temp}°C${NC}"
            echo
            
            # Топ процессы
            echo -e "${CYAN}🔝 ТОП ПРОЦЕССЫ (по CPU):${NC}"
            echo -e "${GRAY}ПОЛЬЗОВАТЕЛЬ CPU%  MEM%  КОМАНДА${NC}"
            get_top_processes
            echo
            
            # Сетевая статистика
            echo -e "${GREEN}🌐 СЕТЬ:${NC}"
            echo "   $(get_network_stats)"
            echo
            
        # Управление
        echo -e "${WHITE}УПРАВЛЕНИЕ: ${YELLOW}[О]бновить ${YELLOW}[В]ыход ${YELLOW}[П]роцессы ${YELLOW}[С]еть${NC}"
        
        # Ожидание ввода без таймаута
        read -n 1 key
        case $key in
            в|В|q|Q) break ;;
            п|П|p|P) show_processes ;;
            с|С|n|N) show_network ;;
            о|О|r|R) continue ;;
        esac
    done
}

# Детальный просмотр процессов
show_processes() {
    clear
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║${NC}                    ${WHITE}🔍 ПРОЦЕССЫ${NC}                               ${PURPLE}║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
    
    echo -e "${CYAN}ТОП 15 ПРОЦЕССОВ ПО ЗАГРУЗКЕ CPU:${NC}"
    echo -e "${GRAY}PID    ПОЛЬЗОВАТЕЛЬ CPU%  MEM%  КОМАНДА${NC}"
    ps aux --sort=-%cpu | head -16 | tail -15 | awk '{printf "%-6s %-12s %5.1f %5.1f %s\n", $2, $1, $3, $4, $11}'
    
    echo
    echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ВОЗВРАТА...${NC}"
    read -n 1
}

# Сетевой мониторинг
show_network() {
    clear
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║${NC}                    ${WHITE}🌐 СЕТЬ${NC}                                   ${PURPLE}║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
    
    echo -e "${CYAN}СЕТЕВЫЕ ИНТЕРФЕЙСЫ:${NC}"
    ip addr show | grep -E "^[0-9]+:|inet " | sed 's/^[[:space:]]*/  /'
    
    echo
    echo -e "${CYAN}АКТИВНЫЕ СОЕДИНЕНИЯ:${NC}"
    netstat -tuln 2>/dev/null | head -10
    
    echo
    echo -e "${YELLOW}НАЖМИТЕ ЛЮБУЮ КЛАВИШУ ДЛЯ ВОЗВРАТА...${NC}"
    read -n 1
}

# Проверка зависимостей
check_dependencies() {
    local missing=()
    
    command -v bc >/dev/null || missing+=("bc")
    
    if [ ${#missing[@]} -gt 0 ]; then
        echo -e "${RED}❌ ОТСУТСТВУЮТ ЗАВИСИМОСТИ: ${missing[*]}${NC}"
        echo -e "${YELLOW}УСТАНОВИТЕ КОМАНДОЙ: sudo dnf install ${missing[*]}${NC}"
        exit 1
    fi
}

# Главная функция
main() {
    check_dependencies
    show_monitor
}

main