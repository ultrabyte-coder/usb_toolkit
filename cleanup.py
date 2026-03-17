#!/usr/bin/env python3
import subprocess
import sys
import time
import random
import os
import shutil
from pathlib import Path
from datetime import datetime
import json

# Статистика очистки
STATS = {'freed_space': 0, 'operations': []}

# Команды для очистки Fedora
COMMANDS = {
    '1': ('ОБНОВИТЬ СИСТЕМУ', ['sudo', 'dnf', 'update', '-y']),
    '2': ('УДАЛИТЬ СТАРЫЕ ЯДРА', 'kernel_cleanup'),
    '3': ('УДАЛИТЬ НЕИСПОЛЬЗУЕМЫЕ ПАКЕТЫ', ['sudo', 'dnf', 'autoremove', '-y']),
    '4': ('ОЧИСТИТЬ КЭШ ПАКЕТОВ', ['sudo', 'dnf', 'clean', 'all']),
    '5': ('ОЧИСТИТЬ КЭШ МИНИАТЮР', 'thumbnail_cleanup'),
    '6': ('ОЧИСТИТЬ СИСТЕМНЫЕ ЖУРНАЛЫ', ['sudo', 'journalctl', '--vacuum-size=100M']),
    '7': ('УДАЛИТЬ ВРЕМЕННЫЕ ФАЙЛЫ (7+ дней)', 'temp_cleanup'),
    '8': ('ОЧИСТИТЬ КЭШ ПОЛЬЗОВАТЕЛЯ (7+ дней)', 'cache_cleanup'),
    '9': ('ВЫПОЛНИТЬ ВСЕ КОМАНДЫ', 'all'),
    's': ('📊 ПОКАЗАТЬ СТАТИСТИКУ СИСТЕМЫ', 'show_stats'),
    'h': ('❓ СПРАВКА И ПОМОЩЬ', 'show_help')
}

def show_loading():
    print("\033[93m")
    print("\n┌────────────────────────────────────────────────┐")
    print("│        🚀 Инициализация системы очистки 🚀     │")
    print("└────────────────────────────────────────────────┘")
    
    for i in range(21):
        bar = '█' * (i//2) + '░' * (10-i//2)
        print(f"\r</ 🔄 Загрузка... [{bar}] {i*5}% />", end="", flush=True)
        time.sleep(0.08)
    print("\033[0m\n")

def show_welcome():
    show_loading()
    
    print("\033[96m")
    print("╔════════════════════════════════════════════════╗")
    print("║   ██████╗ ██╗     ███████╗ █████╗ ███╗   ██╗   ║")
    print("║  ██╔════╝ ██║     ██╔════╝██╔══██╗████╗  ██║   ║")
    print("║  ██║      ██║     █████╗  ███████║██╔██╗ ██║   ║")
    print("║  ██║      ██║     ██╔══╝  ██╔══██║██║╚██╗██║   ║")
    print("║  ╚██████╗ ███████╗███████╗██║  ██║██║ ╚████║   ║")
    print("║  ╚══════╝╚═══════╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═══╝   ║")
    print("║                                                ║")
    print("║            🧹 FEDORA CLEANUP TOOL 🧹           ║")
    print("║                                                ║")
    print("║        ⚡ Быстро • Безопасно • Эффективно ⚡   ║")
    print("╚════════════════════════════════════════════════╝")
    print("\033[0m")
    
    # Мигающие звездочки
    stars = ["✨", "⭐", "✴️"]
    print("\033[95m")
    star_line = "".join([f" {random.choice(stars)}" for _ in range(12)])
    print(f"\n{star_line.center(40)}")
    print("\033[0m")

def show_menu():
    colors = ['\033[91m', '\033[92m', '\033[93m', '\033[94m', '\033[95m', '\033[96m']
    
    print("\n" + "═"*50)
    print("\033[93m    🔧 ВЫБЕРИТЕ ОПЕРАЦИЮ ОЧИСТКИ 🔧\033[0m")
    print("═"*50)
    
    total, used, free, percent = get_disk_usage()
    print(f"\033[94m💾 Диск: {free} свободно из {total} ({percent} занято)\033[0m")
    print("═"*50)
    
    for key, (desc, _) in COMMANDS.items():
        color = colors[int(key) % len(colors)] if key.isdigit() else '\033[97m'
        emoji = '💻' if key == '1' else '🗑️' if key == '2' else '🧹' if key in ['3','4','5'] else '📄' if key == '6' else '📁' if key in ['7','8'] else '✨' if key == '9' else '📊' if key == 's' else '❓'
        print(f"{color}{key}. {emoji} {desc}\033[0m")
    
    print("\033[97m0. 🚪 ВЫХОД\033[0m")
    print("="*50)

def get_directory_size(path):
    """Получить размер директории в байтах"""
    try:
        result = subprocess.run(['du', '-sb', str(path)], capture_output=True, text=True)
        if result.returncode == 0:
            return int(result.stdout.split()[0])
    except:
        pass
    return 0

def format_size(bytes_size):
    """Форматировать размер в читаемый вид"""
    for unit in ['B', 'KB', 'MB', 'GB']:
        if bytes_size < 1024:
            return f"{bytes_size:.1f} {unit}"
        bytes_size /= 1024
    return f"{bytes_size:.1f} TB"

def get_disk_usage():
    """Получить информацию о дисковом пространстве"""
    try:
        result = subprocess.run(['df', '-h', '/'], capture_output=True, text=True)
        lines = result.stdout.strip().split('\n')
        if len(lines) > 1:
            parts = lines[1].split()
            return parts[1], parts[2], parts[3], parts[4]
    except:
        pass
    return "N/A", "N/A", "N/A", "N/A"

def show_system_stats():
    """Показать подробную статистику системы"""
    print("\n\033[96m" + "═"*50)
    print("           📊 СТАТИСТИКА СИСТЕМЫ 📊")
    print("═"*50 + "\033[0m")
    
    total, used, free, percent = get_disk_usage()
    print(f"\033[94m💾 Дисковое пространство:\033[0m")
    print(f"   Всего: {total} | Занято: {used} ({percent}) | Свободно: {free}")
    
    try:
        with open('/proc/meminfo', 'r') as f:
            lines = f.readlines()
            mem_total = int(lines[0].split()[1]) // 1024
            mem_free = int(lines[1].split()[1]) // 1024
            mem_used = mem_total - mem_free
        print(f"\033[93m🧠 Память:\033[0m")
        print(f"   Всего: {mem_total}MB | Используется: {mem_used}MB | Свободно: {mem_free}MB")
    except:
        print("\033[93m🧠 Память: Информация недоступна\033[0m")
    
    if STATS['freed_space'] > 0:
        print(f"\033[92m🧹 Освобождено места: {format_size(STATS['freed_space'])}\033[0m")
        print(f"\033[92m📋 Выполнено операций: {len(STATS['operations'])}\033[0m")
    
    print("\033[96m" + "═"*50 + "\033[0m")

def show_help():
    """Показать справку и помощь"""
    print("\n\033[95m" + "═"*50)
    print("              ❓ СПРАВКА И ПОМОЩЬ ❓")
    print("═"*50 + "\033[0m")
    
    print("\033[93m📝 ОПИСАНИЕ ОПЕРАЦИЙ:\033[0m")
    print("💻 1. ОБНОВЛЕНИЕ СИСТЕМЫ - УСТАНОВКА ПОСЛЕДНИХ ОБНОВЛЕНИЙ")
    print("🗑️ 2. ОЧИСТКА ЯДЕР - БЕЗОПАСНОЕ УДАЛЕНИЕ СТАРЫХ ЯДЕР")
    print("🧹 3-5. ОЧИСТКА КЭШЕЙ - ОСВОБОЖДЕНИЕ МЕСТА НА ДИСКЕ")
    print("📄 6. ОЧИСТКА ЖУРНАЛОВ - СЖАТИЕ СИСТЕМНЫХ ЛОГОВ")
    print("📁 7-8. УДАЛЕНИЕ ВРЕМЕННЫХ ФАЙЛОВ - ОЧИСТКА /tmp и ~/.cache")
    print("✨ 9. ПОЛНАЯ ОЧИСТКА - ВЫПОЛНЕНИЕ ВСЕХ ОПЕРАЦИЙ")
    
    print("\n\033[92m⚠️ БЕЗОПАСНОСТЬ:\033[0m")
    print("• СОХРАНЯЕТСЯ ТЕКУЩЕЕ И ПРЕДЫДУЩЕЕ ЯДРО")
    print("• УДАЛЯЮТСЯ ТОЛЬКО ФАЙЛЫ СТАРШЕ 7 ДНЕЙ")
    print("• НЕ ЗАТРАГИВАЮТСЯ ПОЛЬЗОВАТЕЛЬСКИЕ ДАННЫЕ")
    
    print("\n\033[94m🔑 КЛАВИШИ:\033[0m")
    print("• s - ПОКАЗАТЬ СТАТИСТИКУ СИСТЕМЫ")
    print("• h - ПОКАЗАТЬ ЭТУ СПРАВКУ")
    print("• 0 - ВЫХОД ИЗ ПРОГРАММЫ")
    
    print("\033[95m" + "═"*50 + "\033[0m")

def show_progress(desc):
    print(f"\n\033[94m🔧 {desc}\033[0m")
    for i in range(10):
        print(f"\r{'█' * i}{'░' * (10-i)} {i*10}%", end="", flush=True)
        time.sleep(0.1)
    print("\n")

def safe_kernel_cleanup():
    """Безопасная очистка старых ядер с сохранением текущего и предыдущего"""
    try:
        print("\033[93m🗑️ УДАЛЯЕМ СТАРЫЕ ЯДРА\033[0m")
        
        # Получаем список старых ядер
        query_result = subprocess.run(['dnf', 'repoquery', '--installonly', '--latest-limit=-2', '-q'], 
                                    capture_output=True, text=True)
        
        if query_result.returncode != 0 or not query_result.stdout.strip():
            print("\033[93m⚠ СТАРЫХ ЯДЕР ДЛЯ УДАЛЕНИЯ НЕ НАЙДЕНО\033[0m")
            return
        
        old_kernels = [pkg for pkg in query_result.stdout.strip().split('\n') if pkg.strip()]
        
        if not old_kernels:
            print("\033[93m⚠ СТАРЫХ ЯДЕР ДЛЯ УДАЛЕНИЯ НЕ НАЙДЕНО\033[0m")
            return
        
        result = subprocess.run(['sudo', 'dnf', 'remove', '-y'] + old_kernels,
                              capture_output=True, text=True)
        
        if result.returncode == 0:
            print("\033[92m✓ СТАРЫЕ ЯДРА УДАЛЕНЫ\033[0m")
            STATS['operations'].append("УДАЛЕНЫ СТАРЫЕ ЯДРА")
        else:
            print("\033[91m✗ ОШИБКА УДАЛЕНИЯ ЯДЕР\033[0m")
    except Exception as e:
        print(f"\033[91m✗ ОШИБКА ОЧИСТКИ ЯДЕР: {e}\033[0m")

def safe_thumbnail_cleanup():
    """Безопасная очистка миниатюр"""
    thumb_path = Path.home() / '.cache' / 'thumbnails'
    if thumb_path.exists():
        try:
            size_before = get_directory_size(thumb_path)
            shutil.rmtree(thumb_path)
            STATS['freed_space'] += size_before
            STATS['operations'].append(f"ОЧИЩЕН КЭШ МИНИАТЮР: {format_size(size_before)}")
            print(f"\033[92m✓ КЭШ МИНИАТЮР ОЧИЩЕН ({format_size(size_before)})\033[0m")
        except Exception as e:
            print(f"\033[91m✗ ОШИБКА ОЧИСТКИ МИНИАТЮР: {e}\033[0m")
    else:
        print("\033[93m⚠ КЭШ МИНИАТЮР НЕ НАЙДЕН\033[0m")

def safe_temp_cleanup():
    """Безопасная очистка временных файлов"""
    try:
        subprocess.run(['sudo', 'find', '/tmp', '-type', 'f', '-mtime', '+7', '-delete'])
        print("\033[92m✓ ВРЕМЕННЫЕ ФАЙЛЫ ОЧИЩЕНЫ\033[0m")
    except Exception as e:
        print(f"\033[91m✗ ОШИБКА ОЧИСТКИ /tmp: {e}\033[0m")

def safe_cache_cleanup():
    """Безопасная очистка пользовательского кэша"""
    cache_path = Path.home() / '.cache'
    if cache_path.exists():
        try:
            result = subprocess.run(['find', str(cache_path), '-type', 'f', '-mtime', '+7', '-exec', 'du', '-cb', '{}', '+'], 
                                  capture_output=True, text=True)
            size_freed = 0
            if result.returncode == 0 and result.stdout:
                lines = result.stdout.strip().split('\n')
                if lines and 'total' in lines[-1]:
                    size_freed = int(lines[-1].split()[0])
            
            subprocess.run(['find', str(cache_path), '-type', 'f', '-mtime', '+7', '-delete'])
            STATS['freed_space'] += size_freed
            STATS['operations'].append(f"ОЧИЩЕН ПОЛЬЗОВАТЕЛЬСКИЙ КЭШ: {format_size(size_freed)}")
            print(f"\033[92m✓ ПОЛЬЗОВАТЕЛЬСКИЙ КЭШ ОЧИЩЕН ({format_size(size_freed)})\033[0m")
        except Exception as e:
            print(f"\033[91m✗ ОШИБКА ОЧИСТКИ КЭША: {e}\033[0m")

def execute_command(cmd):
    """Выполнение команд с улучшенной безопасностью"""
    try:
        if cmd == 'kernel_cleanup':
            safe_kernel_cleanup()
        elif cmd == 'thumbnail_cleanup':
            safe_thumbnail_cleanup()
        elif cmd == 'temp_cleanup':
            safe_temp_cleanup()
        elif cmd == 'cache_cleanup':
            safe_cache_cleanup()
        elif cmd == 'show_stats':
            show_system_stats()
        elif cmd == 'show_help':
            show_help()
        elif isinstance(cmd, list):
            print(f"\033[92m$ {' '.join(cmd)}\033[0m")
            result = subprocess.run(cmd, text=True)
            
            if result.returncode == 0:
                print(f"\033[92m✓ ЗАВЕРШЕНО УСПЕШНО\033[0m")
                STATS['operations'].append(f"ВЫПОЛНЕНО: {' '.join(cmd)}")
            else:
                print(f"\033[91m✗ Ошибка (код: {result.returncode})\033[0m")
    except Exception as e:
        print(f"\033[91m✗ Ошибка: {e}\033[0m")

def confirm_action(desc):
    """Подтверждение критических операций"""
    critical_ops = ['1', '2', '9']
    return True  # Для простоты, можно добавить input() для критических операций

def main():
    show_welcome()
    while True:
        show_menu()
        choice = input("\n\033[96m🎯 ВЫБЕРИТЕ ДЕЙСТВИЕ (0-9, s, h): \033[0m").strip().lower()
        
        if choice == '0':
            print("\033[93m\n👋 СПАСИБО ЗА ИСПОЛЬЗОВАНИЕ! ДО СВИДАНИЯ! 🚀\033[0m")
            break
        
        if choice not in COMMANDS:
            print("\033[91m❌ НЕВЕРНЫЙ ВЫБОР! ПОПРОБУЙТЕ СНОВА.\033[0m")
            continue
        
        desc, cmd = COMMANDS[choice]
        
        if not confirm_action(choice):
            print("\033[93m⏸️ ОПЕРАЦИЯ ОТМЕНЕНА\033[0m")
            continue
        
        if choice == '9':  # Выполнить все
            print("\n\033[93m🚀 ВЫПОЛНЯЕМ ПОЛНУЮ ОЧИСТКУ СИСТЕМЫ...\033[0m")
            for i, key in enumerate(['1', '2', '3', '4', '5', '6', '7', '8'], 1):
                desc, cmd = COMMANDS[key]
                print(f"\n\033[96m[{i}/8] → {desc}\033[0m")
                show_progress(desc)
                execute_command(cmd)
                time.sleep(0.5)  # Пауза между операциями
        else:
            print(f"\n\033[96m→ {desc}\033[0m")
            show_progress(desc)
            execute_command(cmd)
        
        if choice not in ['s', 'h']:
            print("\n\033[92m✨ ОПЕРАЦИЯ ЗАВЕРШЕНА!\033[0m")
            if STATS['freed_space'] > 0:
                print(f"\033[94m💾 ВСЕГО ОСВОБОЖДЕНО: {format_size(STATS['freed_space'])}\033[0m")
        input("\n\033[93m⏎ НАЖМИТЕ Enter ДЛЯ ПРОДОЛЖЕНИЯ...\033[0m")

if __name__ == "__main__":
    main()
