# SpaceGuardian AI — Technical Documentation (MVP)

*Версия:* 0.1 · *Дата:* 20 декабря 2025  
*Область:* AEROO Space AI Competition 2025 · Flutter (Android MVP)

## 1. Назначение и границы
- Мобильное приложение для анализа сближений спутника с объектами (debris/rocket/inactive) на основе TLE и SGP4.
- MVP без 2D/3D визуализаций: список событий + AI-отчёт.
- Платформа: Android (Flutter). iOS/Web/Desktop не тестировались.

## 2. Архитектура (высокоуровнево)
- UI (Flutter screens): setup_screen → loading_screen → results_list_screen → ai_report_screen / ai_assistant_screen.
- Domain/Services: analysis_service + real_analysis_engine (SGP4 расчёты), openrouter_service (AI ответы).
- Data: загрузка TLE с CelesTrak (HTTP), парсинг на устройстве, расчёт SGP4 на устройстве.
- State: provider + shared_preferences (настройки/локаль).
- Мультиязычие: l10n (kk/ru/en).

## 3. Зависимости и окружение
- Flutter 3.10.3+, Dart 3.1.x
- Android SDK, Java 17
- Пакеты: sgp4_sdp4 (орбиты), http, dotenv, provider, shared_preferences, flutter_earth_globe.
- Env: `.env` → `OPENROUTER_API_KEY=...` (необязателен, при отсутствии — локальные ответы).

## 4. Сборка и запуск (Android)
```bash
flutter pub get
flutter run -d android        # отладка
flutter build apk             # релизный APK (debug keystore)
```
Требуется эмулятор или устройство Android.

## 5. Поток данных (анализ)
1) Пользователь выбирает спутник и фильтры объектов (debris/rocket/inactive).  
2) Загрузка TLE с CelesTrak → парсинг.  
3) SGP4 расчёт на устройстве (analysis_service / real_analysis_engine).  
4) Формирование списка сближений (Top N, дистанции, риск).  
5) По запросу — AI-отчёт через OpenRouter (если есть ключ) или локальный fallback.

## 6. AI-интеграция
- Клиент: `openrouter_service.dart` — использует `OPENROUTER_API_KEY`.
- Формат: текстовые подсказки/отчёты, чат ассистента.
- Fallback: локальные ответы при отсутствии ключа.

## 7. Локализация
- Поддержка kk/ru/en. Файлы l10n в `lib/l10n/`.
- Переключение языка в UI.

## 8. Ограничения MVP
- Нет 2D/3D визуализаций, только списки.
- Только Android проверен; iOS/Web/Desktop не настроены.
- Нет экспорта результатов (TXT/JSON) — в плане.
- Нет офлайн встроенного TLE пресета (в плане).

## 9. Безопасность и приватность
- API ключ хранится в `.env` (не коммитить).
- Сетевые вызовы: CelesTrak (TLE), OpenRouter (опционально).
- Логи/кэш: нет чувствительных данных, но рекомендуется не логировать ключ.

## 10. Тестирование
```bash
flutter analyze
flutter test
```

## 11. Статус и TODO (MVP)
- Готово: выбор спутника, TLE загрузка, SGP4 расчёт, фильтры, список событий, AI-чат/отчёт, мультиязычие.
- TODO (2–4 недели): пресеты debris (Cosmos-2251, Iridium-33), параметры анализа (24/48/72h, шаг, Top-N), экспорт TXT/JSON, офлайн пресет TLE, ETA прогресса, карточка «ограничения».

## 12. Ссылки
- Код: основной README.md (установка/стек).
- Бизнес/видение: BUSINESS.md, PRODUCT.md, ROADMAP.md, IDEA.md.
