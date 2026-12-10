# Каталог настольных игр (Практика 2–5)

Flutter Web: каталог, REST API (Dio), вход и роли.  
Mock API: `server/mock-server.js`.

## Запуск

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

## Учётные записи (сид)

| Логин | Пароль | Роль |
|-------|--------|------|
| `admin` | `Admin123!` | Администратор |
| `staff` | `Staff123!` | Кладовщик |
| `member` | `Member123!` | Участник |

## Роли

| | Участник | Кладовщик | Админ |
|--|----------|-----------|-------|
| Просмотр каталога | ✓ | ✓ | ✓ |
| CRUD игр/справочников | | ✓ | ✓ |
| Участники клуба | | ✓ | ✓ |
| Soft delete | | ✓ | ✓ |
| Hard delete / restore | | | ✓ |
| Пользователи / статистика | | | ✓ |
| `/my` профиль | ✓ | ✓ | ✓ |

## Маршруты

- Публичные: `/login`, `/register`
- Каталог: `/games`, `/designers`, `/genres`, `/publishers`
- Кладовщик+: `/members`, формы `.../new`, `.../edit`
- Админ: `/admin/users`, `/admin/stats`
- `/my`, `/forbidden`

## ПР5

- AuthNotifier + токены в SharedPreferences, restore при старте
- GoRouter `redirect` + `refreshListenable`
- Dio: Bearer, refresh на 401 без цикла на `/auth/`
- InactivityWatcher: 3 мин, предупреждение за 30 с, макс. сессия 8 ч
- Тесты ролей: `test/auth_roles_test.dart`

Репозиторий: https://github.com/Oxotnichek/boardgames_web
