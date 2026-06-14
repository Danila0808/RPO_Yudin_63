# Dart terminal bridge

This package connects Dart to:

- native C NFC API: `../terminal_native/build/app/libmifare_terminal.dylib`
- LR23 backend: `https://127.0.0.1:8888/api/v1`

## Commands

Mock native UID:

```sh
dart run bin/terminal_dart.dart uid --mock
```

Real PN532 UID:

```sh
dart run bin/terminal_dart.dart uid
```

Read MIFARE Classic block:

```sh
dart run bin/terminal_dart.dart read-block 4
```

Check backend:

```sh
dart run bin/terminal_dart.dart backend-health
```

Authorize a known card through the terminal backend API:

```sh
dart run bin/terminal_dart.dart authorize-card 2a572006 --amount 10
```

Read UID through NFC and authorize that UID:

```sh
dart run bin/terminal_dart.dart authorize-uid --amount 10
```

## Defaults

Default PN532 connstring:

```text
pn532_uart:/dev/cu.usbserial-TFGTPBFT:115200
```

Default terminal credentials:

```text
terminal1 / terminal123
```

