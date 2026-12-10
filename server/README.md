# Board Games Mock API

In-memory REST mock for the Flutter board-games catalog. Uses only Node.js built-ins (`http`, `fs`, `url`).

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

## Health check

```bash
curl http://127.0.0.1:8080/api/__health
```

Expected: `{"status":"ok"}`

## Examples

```bash
curl "http://127.0.0.1:8080/api/games?page=1&size=5"
curl "http://127.0.0.1:8080/api/games?search=catan"
curl -X POST http://127.0.0.1:8080/api/games/9/checkout
```

## Debug query params (all routes)

- `__delay=1500` — delay response in milliseconds
- `__fail=500` — force HTTP 500 with `{ "message": "Forced failure" }`
- `__fail=422` — force validation-style error with sample `errors` object

## Data

Seed JSON lives in `seed/` and is loaded at startup. Changes are in-memory only until the server restarts.