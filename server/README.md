# Board Games Mock API

In-memory REST mock for the Flutter board-games catalog. Uses only Node.js built-ins (`http`, `fs`, `url`, `crypto`).

## Run

```bash
cd server
node mock-server.js --port 8080 --origin http://localhost:5555
```

Or:

```bash
npm start
```

| Flag | Description |
|------|-------------|
| `--port` | HTTP port (default `8080`) |
| `--origin` | `Access-Control-Allow-Origin` (default `*`) |
| `--ttl` | Access token lifetime in seconds (default `900` = 15 min) |

Refresh tokens live **7 days** (in-memory).

## Health check (no auth)

```bash
curl http://127.0.0.1:8080/api/__health
```

Expected: `{"status":"ok"}`

## Authentication

All `/api/*` routes except `GET /api/__health` and `POST /api/auth/register`, `POST /api/auth/login`, `POST /api/auth/refresh` require:

```http
Authorization: Bearer <accessToken>
```

### Seed users (`seed/users.json`)

Passwords are stored as plain text in this mock (do not use in production).

| Username | Password | Role | Описание |
|----------|----------|------|----------|
| `admin` | `Admin123!` | `admin` | Полный доступ |
| `staff` | `Staff123!` | `staff` | CRUD каталога, выдача игр |
| `member` | `Member123!` | `member` | Только чтение каталога |

### Auth endpoints

| Method | Path | Auth | Описание |
|--------|------|------|----------|
| `POST` | `/api/auth/register` | — | `{username, password, displayName?}` → пользователь с ролью `member`; пароль: ≥8 символов, цифра, спецсимвол |
| `POST` | `/api/auth/login` | — | `{username, password}` → `{accessToken, refreshToken, user}` или `401` |
| `POST` | `/api/auth/refresh` | — | `{refreshToken}` → новая пара токенов |
| `GET` | `/api/auth/me` | Bearer | Текущий пользователь |
| `POST` | `/api/auth/logout` | — | `{refreshToken?}` — удалить refresh из памяти |

### Member convenience

| Method | Path | Описание |
|--------|------|----------|
| `GET` | `/api/me/profile` | Как `/api/auth/me` |
| `GET` | `/api/me/loans` | Список выдач для текущего пользователя (если при checkout указан `userId`) |

### Admin only

| Method | Path | Описание |
|--------|------|----------|
| `GET` | `/api/users` | Список пользователей (без паролей) |
| `PUT` | `/api/users/:id/role` | Тело `{role}` — `member` \| `staff` \| `admin` |
| `GET` | `/api/stats` | Счётчики сущностей (без удалённых) + `users` |

## Role matrix

| Действие | `member` | `staff` | `admin` |
|----------|----------|---------|---------|
| GET каталоги (`games`, `publishers`, …) | ✓ | ✓ | ✓ |
| POST/PUT/DELETE (soft) каталоги + `members` | ✗ | ✓ | ✓ |
| `POST …/bulk-delete` (soft) | ✗ | ✓ | ✓ |
| `DELETE …?hard=true` | ✗ | ✗ | ✓ |
| `POST …/:id/restore` | ✗ | ✗ | ✓ |
| `POST /api/games/:id/checkout` | ✗ | ✓ | ✓ |
| `/api/users`, `/api/stats` | ✗ | ✗ | ✓ |

При недостатке прав: `403` `{ "message": "Недостаточно прав" }`.  
Без токена или с неверным токеном: `401`.

## Examples

```bash
# Login as admin
curl -s -X POST http://127.0.0.1:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"admin\",\"password\":\"Admin123!\"}"

# List games (use accessToken from login)
curl -s http://127.0.0.1:8080/api/games?page=1&size=5 \
  -H "Authorization: Bearer ACCESS_TOKEN_HERE"

curl "http://127.0.0.1:8080/api/games?search=catan" \
  -H "Authorization: Bearer ACCESS_TOKEN_HERE"

curl -X POST http://127.0.0.1:8080/api/games/9/checkout \
  -H "Authorization: Bearer STAFF_OR_ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"userId\":3}"
```

## Debug query params (all routes)

- `__delay=1500` — delay response in milliseconds
- `__fail=500` — force HTTP 500 with `{ "message": "Forced failure" }`
- `__fail=422` — force validation-style error with sample `errors` object

## Data

Seed JSON lives in `seed/` and is loaded at startup. Changes are in-memory only until the server restarts.