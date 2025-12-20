# Cosmo AI (Flutter, Android MVP)

Визуализация орбит и анализ сближений (SGP4) с AI‑подсказками. Локализация в приложении: kk/ru/en. **Текущая версия — MVP под Android.** Flutter выбран для будущего расширения на iOS/Web/Desktop, но эти платформы сейчас не настроены/не тестировались.

## Содержание
- [Возможности](#возможности)
- [Стек](#стек)
- [Платформы и статус](#платформы-и-статус)
- [Требования](#требования)
- [Установка и запуск (Android)](#установка-и-запуск-android)
- [Использование (краткий сценарий)](#использование-краткий-сценарий)
- [Переменные окружения](#переменные-окружения)
- [Структура проекта](#структура-проекта)
- [Скриншоты](#скриншоты)
- [Тесты и проверка](#тесты-и-проверка)
- [Лицензия](#лицензия)

## Возможности
- Загрузка TLE с CelesTrak, парсинг и фильтрация debris / rocket bodies / inactive satellites.
- Анализ сближений через SGP4, расчёт расстояний и уровней риска.
- AI‑советы/отчёты через OpenRouter (fallback на локальные ответы при отсутствии ключа).
- AI‑ассистент и генерация сценариев (диалоги).
- Многоязычие kk/ru/en, переключение языка в UI.

## Стек
- Flutter 3.10.3+ (Dart 3.1.x)
- HTTP + dotenv для API ключа
- sgp4_sdp4 для расчётов орбит
- flutter_earth_globe для визуализации
- provider + shared_preferences для состояния/настроек

## Платформы и статус
- ✅ Android — основная платформа, тестируется и работает.
- ⚠️ iOS/Web/Desktop — не настраивались и не тестировались; сборка может требовать доп. правки (профили/gradle/веб-конфиги).

## Требования
- Flutter SDK ≥ 3.10.3
- Android SDK + Java 17
- Эмулятор или устройство Android для запуска

## Установка и запуск (Android)
```bash
git clone https://github.com/Beksh0800/Cosmo-AI.git
cd cosmo_ai_mvp

# зависимости
flutter pub get

# переменные окружения (см. ниже)
# при необходимости создайте .env вручную

# запуск на устройстве/эмуляторе
flutter run -d android

# сборка релизного APK (debug keystore по умолчанию)
flutter build apk
```

## Использование (краткий сценарий)
1) Откройте приложение → выберите спутник (например, ISS) и фильтры объектов (debris/rocket bodies/inactive).  
2) Установите лимит объектов (по умолчанию 150) и запустите анализ.  
3) Дождитесь загрузки TLE и расчёта SGP4 → смотрите список сближений и уровни риска.  
4) Откройте AI Report для текстового отчёта или AI Assistant для диалога/сценариев.  
5) Переключайте языки в UI (kk/ru/en).

## Переменные окружения
Создайте `.env` в корне (не коммитить, уже в .gitignore) — используется только один ключ:
```
OPENROUTER_API_KEY=your_key_here
```
Ключ читается в `main.dart` и используется в `OpenRouterService` для AI‑ответов (при отсутствии ключа будут локальные подсказки).

## Структура проекта
- `lib/main.dart` — точка входа, темы, локализация.
- `lib/screens/setup_screen.dart` — главный экран, фильтры объектов, запуск анализа.
- `lib/screens/ai_assistant_screen.dart`, `ai_report_screen.dart` — AI помощник и отчёты.
- `lib/services/analysis_service.dart`, `real_analysis_engine.dart` — расчёт сближений SGP4.
- `lib/services/openrouter_service.dart` — работа с OpenRouter (AI‑советы/отчёты).
- `docs/` — документация конкурса; сюда же можно добавить скриншоты.
- Быстрые ссылки на документацию: `docs/README_docs.md` (оглавление), `docs/IDEA.md`, `docs/BUSINESS.md`, `docs/PRODUCT.md`, `docs/ROADMAP.md`, `docs/TECH_DOC.md`, `docs/pitch_deck.md`.

## Скриншоты
Изображения лежат в `docs/screens/` (`setup_screen_*.png`, `loading_debris_*.png`, ...). Пример набора (RU):

| Setup | Loading | Results |
| --- | --- | --- |
| ![Setup](docs/screens/setup_screen_RU.png) | ![Loading](docs/screens/loading_debris_RU.png) | ![Results](docs/screens/analysis_results_RU.png) |

| AI Report | Overview | AI Assistant |
| --- | --- | --- |
| ![AI Report](docs/screens/ai_report_RU.png) | ![Overview](docs/screens/objects_overview_RU.png) | ![AI Assistant](docs/screens/ai_assistant_chat_RU.png) |

> При необходимости добавьте отдельные таблицы для KZ/EN версий, используя файлы в `docs/screens/` (`*_KZ.png`, `*_EN.png`).

## Тесты и проверка
```bash
flutter analyze
flutter test
```

## Лицензия
MIT — файл `LICENSE` в корне.
