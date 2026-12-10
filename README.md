# Каталог настольных игр (Практика 2–4)

Flutter Web: списки, поиск, фильтры, пагинация, формы, валидация и REST API через Dio.  
Mock API: `server/mock-server.js` (Node.js, in-memory).

## Сущности и связи

| Сущность | Связи |
|----------|--------|
| **BoardGame** | M:1 Publisher, M:N Genre, M:N Designer |
| **Designer** | M:N BoardGame |
| **Genre** | M:N BoardGame |
| **Publisher** | 1:N BoardGame |
| **ClubMember** | 1:1 MembershipCard |

## Запуск

Терминал 1 — API:

```bash
cd server
node mock-server.js --port 8080 --origin http://localhost:5555
```

Терминал 2 — клиент:

```bash
flutter pub get
flutter run -d chrome --web-port=5555 --dart-define=API_BASE_URL=http://localhost:8080/api
```

Проверка API: `http://127.0.0.1:8080/api/__health` → `{"status":"ok"}`.

Отладочные query: `__delay=1500`, `__fail=500`, `__fail=422`.

## Маршруты

- `/games`, `/games/new`, `/games/:id`, `/games/:id/edit`
- `/designers`, `/genres`, `/publishers`, `/members` — аналогично

## ПР4: что реализовано

- Dio-клиент (`lib/core/api_client.dart`), `API_BASE_URL` через `--dart-define`
- `Api*Repository` для всех сущностей: CRUD, пагинация, soft/hard delete
- Иерархия `ApiException` (сеть, 401/403/404, 409 conflict, 422 validation, 5xx)
- Интерцептор логирования, `CancelToken` + retry для GET, кэш справочников
- Формы ловят `ValidationException` / `ConflictException`
- Списки: loading / error / empty / data
- Тесты репозитория: `test/api_board_game_repository_test.dart`

Репозиторий: https://github.com/Oxotnichek/boardgames_web
