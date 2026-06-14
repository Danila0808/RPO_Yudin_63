#!/bin/sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
CONNSTRING=${1:-pn532_uart:/dev/cu.usbserial-TFGTPBFT:115200}

echo "Serial ports:"
ls /dev/cu.* || true

echo
echo "libnfc scan:"
LIBNFC_LOG_LEVEL=${LIBNFC_LOG_LEVEL:-1} "$ROOT_DIR/vendor/libnfc/bin/nfc-list" -v

echo
echo "Native C API UID check:"
LIBNFC_LOG_LEVEL=${LIBNFC_LOG_LEVEL:-1} "$ROOT_DIR/build/app/mt-cli" --connstring "$CONNSTRING" uid

