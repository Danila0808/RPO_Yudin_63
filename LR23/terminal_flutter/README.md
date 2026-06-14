# Flutter terminal UI

This folder contains the Flutter shell for the real PN532/MIFARE terminal.

The UI depends on the existing Dart bridge package:

```text
../terminal_dart
```

It expects the native library at the same relative path already used by the
Dart CLI:

```text
../terminal_native/build/app/libmifare_terminal.dylib
```

## Run

Install Flutter SDK first, then generate platform files in this directory:

```sh
flutter create . --platforms=macos
flutter pub get
flutter run -d macos
```

Before running, keep the backend container available:

```sh
cd ..
docker compose up -d
```

Default terminal credentials in the UI:

```text
terminal1 / terminal123
```
