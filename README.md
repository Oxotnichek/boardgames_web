# Каталог настольных игр (Практика 2–6)

Flutter Web: каталог, REST API (Dio), вход и роли, адаптив, релизная сборка и GitHub Pages.  
Mock API: `server/mock-server.js`.

**Репозиторий:** https://github.com/Oxotnichek/boardgames_web  
**Публикация:** https://oxotnichek.github.io/boardgames_web/

## Запуск (разработка)

Терминал 1 — API:

```bash
cd server
node mock-server.js --port 8080 --origin http://localhost:5555 --ttl 900
```

Терминал 2 — клиент:

```bash
flutter pub get
flutter run -d chrome --web-port=5555 --dart-define=API_BASE_URL=http://localhost:8080/api
```

## Релизная сборка

```bash
flutter build web --release \
  --base-href /boardgames_web/ \
  --dart-define=API_BASE_URL=http://localhost:8080/api

# SPA на GitHub Pages
cp build/web/index.html build/web/404.html

# Локальная проверка
cd build/web && python -m http.server 8000
```

Wasm-сборка (для сравнения в отчёте):

```bash
flutter build web --release --wasm \
  --base-href /boardgames_web/ \
  --dart-define=API_BASE_URL=http://localhost:8080/api
```

Адрес API **только** через `--dart-define=API_BASE_URL=...` (см. `lib/core/config.dart`).

> GitHub Pages отдаёт сайт по HTTPS. Браузер блокирует запросы к HTTP API (mixed content).
> Для полного демо с API поднимите mock-server локально и откройте клиент с `localhost`, либо укажите HTTPS API.

## Адаптив (ПР6)

| Ширина | Навигация | Списки |
|--------|-----------|--------|
| 360 | снизу | карточки, 1 колонка |
| 768 | боковой rail | карточки, 2 колонки |
| 1280 | rail с подписями | таблицы |
| 1920 | то же | контент ≤ 1400 px |

## Учётные записи

| Логин | Пароль | Роль |
|-------|--------|------|
| `admin` | `Admin123!` | Администратор |
| `staff` | `Staff123!` | Кладовщик |
| `member` | `Member123!` | Участник |

## CI / CD

Файл `.github/workflows/deploy.yml` (в репозитории): `format` → `analyze` → `test` → `build web` → Pages.

Сейчас сайт опубликован из ветки `gh-pages` (`404.html` = копия `index.html`, `--base-href /boardgames_web/`).

Чтобы Actions мог обновлять Pages сам, нужен push workflow с токеном scope `workflow`, затем в Settings → Pages выбрать **GitHub Actions**.

## Тесты и качество

```bash
flutter test
flutter analyze
dart format --set-exit-if-changed lib test
```

## Оптимизация размера

- Отложенная загрузка (`deferred as`) админ-экранов и форм сущностей
- Splash в `web/index.html` до `flutter-first-frame`
- Tree-shake иконок в release
