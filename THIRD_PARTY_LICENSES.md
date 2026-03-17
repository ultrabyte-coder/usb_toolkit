# 📄 СТОРОННИЕ ЛИЦЕНЗИИ И ПРОЕКТЫ

Этот проект включает в себя следующие сторонние компоненты:

---

## 🔓 1. zapret-discord-youtube-linux

**Оригинал:** https://github.com/Sergeydigl3/zapret-discord-youtube-linux

**Лицензия:** MIT License (для основного кода)

**Авторы:**
- Copyright (c) 2016-2025 bol-van
- Copyright (c) 2024-2025 Flowseal

**Зависимости:**
- **WinDivert** (https://github.com/basil00/WinDivert)
  - Лицензия: LGPL v3.0 **ИЛИ** GPL v2.0 (на выбор)
  - Используется для перехвата сетевых пакетов

**Полный текст лицензии:** См. `zapret-discord-youtube-linux/zapret-latest/LICENSE.txt`

---

## 🌐 2. qms_lib (Speedtest)

**Тип:** Проприетарный бинарный файл

**Назначение:** Тест скорости интернета

**Версия:** 1.1.2 x86_64

**Лицензия:** Проприетарная (закрытая)

**Примечание:**
- Это бинарный файл от speedtest.net (Ookla) или совместимый клиент
- Распространяется "как есть" для личного использования
- Не является открытым ПО

**Использование в проекте:**
- Включён как вспомогательная утилита для тестирования скорости
- Не модифицирован
- Используется только для локального запуска с USB-накопителя

---

## 🕐 3. Digit_Clock

**Оригинал:** https://github.com/ultrabyte-coder/Digit_Clock

**Лицензия:** MIT License

**Автор:** ultrabyte-coder

**Описание:** Цифровые часы на рабочий стол (Python + tkinter)

**Полный текст лицензии:** См. `LICENSE` в корне проекта

---

## 📋 СОВМЕСТИМОСТЬ ЛИЦЕНЗИЙ

| Компонент | Лицензия | Совместимость |
|-----------|----------|---------------|
| USB Toolkit (основной) | MIT | ✅ |
| Digit_Clock | MIT | ✅ Совместимо |
| zapret-discord-youtube-linux | MIT | ✅ Совместимо |
| qms_lib | Проприетарная | ⚠️ Только для личного использования |

---

## ⚠️ ВАЖНЫЕ ПРИМЕЧАНИЯ

### Для коммерческого использования:
- **qms_lib** может требовать отдельной лицензии от Ookla
- Рекомендуется использовать альтернативы с открытой лицензией (например, speedtest-cli)

### Для распространения:
- Сохраняйте все уведомления об авторских правах
- Указывайте оригинальных авторов сторонних компонентов
- WinDivert (в составе zapret) требует соблюдения LGPL/GPL

---

## 🔗 ССЫЛКИ

- [bol-van/zapret](https://github.com/bol-van/zapret)
- [Flowseal/zapret-discord-youtube](https://github.com/Flowseal/zapret-discord-youtube)
- [Sergeydigl3/zapret-discord-youtube-linux](https://github.com/Sergeydigl3/zapret-discord-youtube-linux)
- [basil00/WinDivert](https://github.com/basil00/WinDivert)
- [ultrabyte-coder/Digit_Clock](https://github.com/ultrabyte-coder/Digit_Clock)

---

**Дата обновления:** 2026-03-17
