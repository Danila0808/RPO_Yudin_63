# Transport Card Authorization API

REST API сервера авторизации платежей транспортными картами на Go, SQLite3, Gin, JWT и Nginx с HTTPS.

## Что реализовано

- JWT login для пользователей и терминалов
- CRUD API для `users`, `terminals`, `keys`, `cards`, `transactions`
- terminal API:
  - `POST /api/v1/terminal/transactions/authorize`
  - `GET /api/v1/terminal/keys`
- миграции SQLite через `goose`
- Swagger UI по `https://localhost:8888/api/v1/swagger/index.html`
- один Docker-образ: Go API + Nginx + TLS

## Быстрый старт

### Через Docker Compose

```bash
docker compose up --build
```

Если запускаете старый `docker-compose` из WSL или из папки с не-ASCII именем вроде `РПО`, compose может неправильно вывести имя проекта и упасть с ошибкой `invalid reference format`.
В этом случае используйте один из двух вариантов:

```bash
docker-compose -p transportauth up --build
```

или просто оставьте файл `.env` в корне проекта, где уже задано:

```env
COMPOSE_PROJECT_NAME=transportauth
```

После старта:

- API health: `https://localhost:8888/api/v1/health`
- Swagger: `https://localhost:8888/api/v1/swagger/index.html`

Контейнер использует self-signed сертификат, поэтому в браузере нужно подтвердить исключение безопасности.

## Демо-учетки

Пользователи:

- `admin` / `admin123`
- `operator` / `operator123`

Терминалы:

- `terminal1` / `terminal123`
- `terminal2` / `terminal123`

## Примеры запросов

### Логин пользователя

```bash
curl -k https://localhost:8888/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"login":"admin","password":"admin123"}'
```

### Логин терминала

```bash
curl -k https://localhost:8888/api/v1/terminal/auth/login \
  -H "Content-Type: application/json" \
  -d '{"login":"terminal1","password":"terminal123"}'
```

### Авторизация платежа терминалом

```bash
curl -k https://localhost:8888/api/v1/terminal/transactions/authorize \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <terminal_jwt>" \
  -d '{"card_number":"CARD-0001","amount":200,"terminal_serial":"TERM-0001"}'
```

## Переменные окружения

- `APP_HOST` default: `127.0.0.1`
- `APP_PORT` default: `8080`
- `DB_PATH` default: `./data/transport_auth.db`
- `MIGRATIONS_DIR` default: `./migrations`
- `JWT_SECRET` default: `change-me-super-secret`
- `INITIAL_ADMIN_LOGIN` default: `admin`
- `INITIAL_ADMIN_NAME` default: `Administrator`
- `INITIAL_ADMIN_PASSWORD` default: `admin123`
- `TLS_CERT_PATH` default: `/etc/nginx/certs/localhost.crt`
- `TLS_KEY_PATH` default: `/etc/nginx/certs/localhost.key`

## Тесты

```bash
go test -work ./...
```

Флаг `-work` нужен в этой Windows-среде, чтобы Go не падал на очистке временного build-каталога после успешного прогона тестов.
