# 🚀 USB Toolkit

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![GitHub release](https://img.shields.io/badge/release-v1.0.0-green.svg)](https://github.com/ultrabyte-coder/usb_toolkit/releases)
[![Platform: Linux](https://img.shields.io/badge/Platform-Linux-lightgrey.svg)](https://www.linux.org/)
[![Bash](https://img.shields.io/badge/Bash-4.0+-blue.svg)](https://www.gnu.org/software/bash/)
[![Python](https://img.shields.io/badge/Python-3.7+-blue.svg)](https://www.python.org/)

**Портативный набор утилит для Linux** — запускается с USB-накопителя или любой директории на вашем компьютере.

![Screenshot](screenshots/usb_toolkit_main.png)

---

## 📋 Описание

USB Toolkit — это коллекция из 11 интерактивных утилит для системных администраторов и разработчиков. Все инструменты работают в терминале с красивым TUI-интерфейсом (Text User Interface).

### ✨ Особенности

- 🎨 **Красивый интерфейс** — ANSI-цвета, анимации, Unicode-символы
- 🔒 **Безопасность** — обход ограничений FAT32, работа через /tmp
- 📦 **Портативность** — не требует установки, работает с флешки
- 🛠️ **Модульность** — каждая утилита в отдельной папке
- 🚀 **Автономность** — минимальные зависимости (bash, python3)

---

## 🚀 Быстрый запуск

### 1️⃣ Простой запуск
```bash
bash ./launcher.sh
```

### 2️⃣ Через ярлык
```bash
bash ./start
```

### 3️⃣ Из любой директории
```bash
bash /path/to/usb_toolkit/launcher.sh
```

### 🔧 Если не работает (FAT32 проблема)
```bash
cp ./launcher.sh /tmp/
chmod +x /tmp/launcher.sh
bash /tmp/launcher.sh /path/to/usb_toolkit
```

---

## 📁 Каталог приложений

| № | Утилита | Описание |
|---|---------|----------|
| 1 | 🧹 **Fedora Cleanup Tool** | Очистка системы: кэш, старые ядра, логи, временные файлы |
| 2 | 🔒 **Zapret** | Обход блокировок Discord/YouTube (требует sudo) |
| 3 | 📝 **TODO Manager** | Менеджер задач с аналитикой и прогресс-баром |
| 4 | 📋 **Notes Manager** | Интерактивный менеджер заметок с поиском |
| 5 | 📊 **System Monitor** | Мониторинг системы в реальном времени |
| 6 | 🔄 **Git Manager** | Управление Git-репозиториями |
| 7 | 🔐 **Password Manager** | Безопасное хранение паролей (AES-256) |
| 8 | 🛠️ **Backend Configurator** | 109 команд для бэкенд-разработки |
| 9 | 🔐 **Encryption Tools** | Шифрование и защита данных |
| 10 | 🕐 **Digital Clock** | Цифровые часы на рабочий стол |
| 11 | 🌐 **Internet Speed Test** | Тест скорости интернета |

---

## 📁 Структура проекта

```
usb_toolkit/
├── 🚀 launcher.sh                 # Главный лаунчер
├── ⚡ start                       # Быстрый ярлык
├── 🧹 cleanup.py                  # Fedora Cleanup Tool
├── 🌐 qms_lib                     # Internet Speed Test (бинарник)
├── 📸 screenshots/
│   └── usb_toolkit_main.png       # Скриншот интерфейса
│
├── 📄 Основная документация:
│   ├── README.md                  # 📖 Главная документация
│   ├── README_LAUNCHER.md         # 📖 Документация лаунчера
│   ├── QUICK_START.txt            # ⚡ Быстрый старт
│   ├── LICENSE                    # 📄 MIT License
│   ├── THIRD_PARTY_LICENSES.md    # 📄 Лицензии сторонних проектов
│   ├── CHANGELOG.md               # 📝 История изменений
│   ├── CONTRIBUTING.md            # 🤝 Руководство для контрибьюторов
│   ├── SECURITY.md                # 🔒 Политика безопасности
│   ├── CODE_OF_CONDUCT.md         # 📜 Кодекс поведения
│   └── .gitignore                 # 📝 Git ignore
│
├── 🕐 Digit_Clock/                # Цифровые часы (авторский проект)
├── 🛠️ backend-configurator/       # 109 команд для разработки
├── 🔐 encryption-tools/           # Шифрование данных
├── 🔄 git-manager/                # Управление Git
├── 📋 notes-manager/              # Менеджер заметок
├── 🔐 password-manager/           # Менеджер паролей
├── 📊 system-monitor/             # Мониторинг системы
├── 📝 todo-manager/               # Менеджер задач
└── 🔓 zapret-discord-youtube-linux/ # Обход блокировок (сторонний проект)
```

---

## 🔧 Требования

### Минимальные
- **ОС:** Linux (Fedora, Ubuntu, Debian, Arch, CentOS)
- **Bash:** 4.0+
- **Python:** 3.7+ (для некоторых утилит)

### Зависимости
```bash
# Fedora/RHEL
sudo dnf install -y python3 python3-tkinter openssl

# Ubuntu/Debian
sudo apt install -y python3 python3-tk openssl

# Arch Linux
sudo pacman -S python tk openssl
```

---

## 🛡️ Безопасность

### 🔐 Password Manager
- **AES-256-CBC** шифрование
- **Защита от взлома** — максимум 3 попытки ввода пароля
- **Самоуничтожение** — автоматическое удаление базы при превышении попыток
- **OpenSSL** — проверенная криптографическая библиотека

### 🔒 Zapret
- Требует права **sudo**
- Работает через **NFQWS** (NetFilter Queue Web Server)
- Автоматическая очистка после использования

### 📝 Защита личных данных
- Все личные данные хранятся локально
- Файл `.gitignore` исключает конфиденциальные файлы
- Рекомендуется шифровать USB-накопитель

---

## 📚 Документация

### 📄 Основная документация проекта:

| Файл | Описание |
|------|----------|
| [README.md](README.md) | 📖 Главная документация |
| [README_LAUNCHER.md](README_LAUNCHER.md) | 📖 Документация лаунчера |
| [QUICK_START.txt](QUICK_START.txt) | ⚡ Быстрый старт |
| [LICENSE](LICENSE) | 📄 MIT License |
| [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md) | 📄 Лицензии сторонних проектов |
| [CHANGELOG.md](CHANGELOG.md) | 📝 История изменений |
| [CONTRIBUTING.md](CONTRIBUTING.md) | 🤝 Руководство для контрибьюторов |
| [SECURITY.md](SECURITY.md) | 🔒 Политика безопасности |
| [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) | 📜 Кодекс поведения |

### 🛠️ Документация утилит:

| Утилита | Документация |
|---------|-------------|
| Launcher | [README_LAUNCHER.md](README_LAUNCHER.md) |
| TODO Manager | [todo-manager/README.md](todo-manager/README.md) |
| Notes Manager | [notes-manager/README.md](notes-manager/README.md) |
| Password Manager | [password-manager/README.md](password-manager/README.md) |
| System Monitor | [system-monitor/README.md](system-monitor/README.md) |
| Git Manager | [git-manager/README.md](git-manager/README.md) |
| Backend Configurator | [backend-configurator/README.md](backend-configurator/README.md) |
| Encryption Tools | [encryption-tools/README.md](encryption-tools/README.md) |
| Digital Clock | [Digit_Clock/README.md](Digit_Clock/README.md) |

---

## 🎯 Сценарии использования

### 💼 Для системных администраторов
- Очистка системы (Fedora Cleanup)
- Мониторинг ресурсов (System Monitor)
- Обход блокировок (Zapret)

### 👨‍💻 Для разработчиков
- Управление задачами (TODO Manager)
- Работа с Git (Git Manager)
- Бэкенд утилиты (Backend Configurator)
- Шифрование данных (Encryption Tools)

### 🔐 Для безопасности
- Хранение паролей (Password Manager)
- Шифрование файлов (Encryption Tools)

### 🕐 Для продуктивности
- Цифровые часы (Digital Clock)
- Заметки (Notes Manager)
- Тест скорости интернета (Speed Test)

---

## 🐛 Решение проблем

### Проблема: Файлы не запускаются с флешки
**Решение:** Копируем в `/tmp` и запускаем оттуда
```bash
cp ./launcher.sh /tmp/
chmod +x /tmp/launcher.sh
bash /tmp/launcher.sh /path/to/usb_toolkit
```

### Проблема: Нет прав на выполнение
**Решение:** Добавляем права
```bash
chmod +x ./launcher.sh ./start
```

### Проблема: Не установлен Python
**Решение:** Устанавливаем
```bash
# Fedora
sudo dnf install python3

# Ubuntu
sudo apt install python3
```

### Проблема: Не работает tkinter
**Решение:** Устанавливаем
```bash
# Fedora
sudo dnf install python3-tkinter

# Ubuntu
sudo apt install python3-tk
```

---

## 🤝 Вклад в проект

---

## 📦 Сторонние проекты и лицензии

В состав toolkit входят следующие сторонние компоненты:

### 🔓 zapret-discord-youtube-linux
- **Оригинал:** https://github.com/Sergeydigl3/zapret-discord-youtube-linux
- **Лицензия:** MIT License
- **Авторы:** bol-van, Flowseal
- **Назначение:** Обход блокировок Discord и YouTube
- **Зависимости:** WinDivert (LGPL v3.0 / GPL v2.0)

### 🕐 Digit_Clock
- **Оригинал:** https://github.com/ultrabyte-coder/Digit_Clock
- **Лицензия:** MIT License
- **Назначение:** Цифровые часы на рабочий стол

### 🌐 qms_lib
- **Назначение:** Тест скорости интернета (Speedtest)
- **Тип:** Проприетарный бинарный файл (ELF 64-bit)
- **Версия:** 1.1.2 x86_64
- **Примечание:** Только для личного использования

📄 **Полная информация о лицензиях:** См. файл [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)

---

## 🤝 Вклад в проект

Если у вас есть предложения по улучшению:

1. Создайте [Issue](https://github.com/ultrabyte-coder/usb_toolkit/issues) с описанием
2. Сделайте Fork репозитория
3. Создайте ветку `feature/your-feature-name`
4. Внесите изменения
5. Создайте Pull Request

---

## 📄 Лицензия

Этот проект распространяется под лицензией **MIT License**.

Подробнее см. файл [LICENSE](LICENSE).

---

## 📊 Статистика

- **11 утилит** — полный набор инструментов
- **100+ команд** — в Backend Configurator
- **TUI интерфейс** — красивый и удобный
- **Минимальные зависимости** — работает везде

---

## 🎓 Обучающие материалы

- [QUICK_START.txt](QUICK_START.txt) — краткое руководство
- [README_LAUNCHER.md](README_LAUNCHER.md) — полная документация лаунчера

---

## 📞 Контакты

- **GitHub:** [@ultrabyte-coder](https://github.com/ultrabyte-coder)
- **Issues:** [Сообщить о проблеме](https://github.com/ultrabyte-coder/usb_toolkit/issues)

---

## ⭐ Поддержка проекта

Если проект был вам полезен, поставьте ⭐ звезду на GitHub!

**Создано для упрощения работы с Linux** 🚀
