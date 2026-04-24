#!/bin/bash
set -euo pipefail

mkdir -p /data
mkdir -p "$(dirname "$TLS_CERT_PATH")"

if [[ ! -f "$TLS_CERT_PATH" || ! -f "$TLS_KEY_PATH" ]]; then
  openssl req -x509 -nodes -newkey rsa:2048 -days 3650 \
    -keyout "$TLS_KEY_PATH" \
    -out "$TLS_CERT_PATH" \
    -subj "/CN=localhost"
fi

/app/server &
APP_PID=$!

nginx -g 'daemon off;' &
NGINX_PID=$!

cleanup() {
  kill "$APP_PID" 2>/dev/null || true
  kill "$NGINX_PID" 2>/dev/null || true
}

trap cleanup INT TERM EXIT

wait -n "$APP_PID" "$NGINX_PID"
EXIT_CODE=$?
cleanup
wait || true
exit "$EXIT_CODE"
