FROM golang:1.24-bookworm AS builder

WORKDIR /src

RUN apt-get update && apt-get install -y --no-install-recommends gcc g++ make pkg-config libsqlite3-dev && rm -rf /var/lib/apt/lists/*

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=1 GOOS=linux GOARCH=amd64 go build -o /out/server ./cmd/server

FROM debian:bookworm-slim

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends nginx openssl ca-certificates bash libsqlite3-0 && rm -rf /var/lib/apt/lists/* && rm -f /etc/nginx/sites-enabled/default

COPY --from=builder /out/server /app/server
COPY migrations /app/migrations
COPY build/nginx/nginx.conf /etc/nginx/nginx.conf
COPY build/entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh && mkdir -p /data /etc/nginx/certs

ENV APP_HOST=127.0.0.1
ENV APP_PORT=8080
ENV DB_PATH=/data/transport_auth.db
ENV MIGRATIONS_DIR=/app/migrations
ENV JWT_SECRET=change-me-super-secret
ENV INITIAL_ADMIN_LOGIN=admin
ENV INITIAL_ADMIN_NAME=Administrator
ENV INITIAL_ADMIN_PASSWORD=admin123
ENV TLS_CERT_PATH=/etc/nginx/certs/localhost.crt
ENV TLS_KEY_PATH=/etc/nginx/certs/localhost.key

EXPOSE 8888

ENTRYPOINT ["/entrypoint.sh"]
