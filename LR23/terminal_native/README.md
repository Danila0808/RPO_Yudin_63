# Native NFC terminal layer

This directory contains the native part of the lab:

- `libs/libusb-cmake`: local source copy of libusb CMake build.
- `libs/libnfc`: local source copy of libnfc 1.8.0.
- `vendor/libusb-cmake`: locally installed libusb-1.0 build.
- `vendor/libnfc`: locally installed libnfc 1.8.0 build.
- `include` and `src`: C API that will be called from Dart FFI.

## Build vendor libusb

```sh
cmake -S terminal_native/libs/libusb-cmake -B terminal_native/build/libusb-cmake \
  -DCMAKE_BUILD_TYPE=Release \
  -DLIBUSB_BUILD_SHARED_LIBS=ON \
  -DLIBUSB_BUILD_TESTING=OFF \
  -DLIBUSB_BUILD_EXAMPLES=OFF \
  -DCMAKE_INSTALL_PREFIX=terminal_native/vendor/libusb-cmake

cmake --build terminal_native/build/libusb-cmake
cmake --install terminal_native/build/libusb-cmake
```

## Build vendor libnfc

libnfc 1.8.0 uses legacy `libusb` for `pn53x_usb`, so macOS also needs:

```sh
brew install libusb-compat
```

Build with the two useful PN532 drivers:

```sh
cmake -S terminal_native/libs/libnfc -B terminal_native/build/libnfc-cmake \
  -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_C_FLAGS=-D_DARWIN_C_SOURCE \
  -DCMAKE_INSTALL_PREFIX=terminal_native/vendor/libnfc \
  -DSYSCONFDIR="$PWD/terminal_native/vendor/libnfc/etc" \
  -DLIBNFC_DRIVER_PCSC=OFF \
  -DLIBNFC_DRIVER_ACR122_PCSC=OFF \
  -DLIBNFC_DRIVER_ACR122_USB=OFF \
  -DLIBNFC_DRIVER_ACR122S=OFF \
  -DLIBNFC_DRIVER_ARYGON=OFF \
  -DLIBNFC_DRIVER_PN532_I2C=OFF \
  -DLIBNFC_DRIVER_PN532_SPI=OFF \
  -DLIBNFC_DRIVER_PN532_UART=ON \
  -DLIBNFC_DRIVER_PN53X_USB=ON

cmake --build terminal_native/build/libnfc-cmake
cmake --install terminal_native/build/libnfc-cmake
for f in terminal_native/vendor/libnfc/bin/*; do install_name_tool -add_rpath '@executable_path/../lib' "$f" 2>/dev/null || true; done
```

## Build terminal C API

```sh
cmake -S terminal_native -B terminal_native/build/app -DCMAKE_BUILD_TYPE=Release
cmake --build terminal_native/build/app
```

## Checks without hardware

```sh
terminal_native/vendor/libnfc/bin/nfc-list -v
terminal_native/build/app/mt-cli libusb-version
terminal_native/build/app/mt-cli --mock uid
```

Expected mock UID:

```text
UID: 1dfc7d05
```

## Checks with PN532 later

Direct PN53x USB:

```sh
terminal_native/vendor/libnfc/bin/nfc-list -v
terminal_native/build/app/mt-cli --connstring pn53x_usb uid
```

USB-UART PN532:

```sh
ls /dev/cu.*
terminal_native/build/app/mt-cli --connstring pn532_uart:/dev/cu.usbserial-XXXX:115200 uid
```

Current tested port:

```sh
terminal_native/build/app/mt-cli --connstring pn532_uart:/dev/cu.usbserial-TFGTPBFT:115200 uid
```

Read MIFARE Classic 1K blocks with default Key A `FFFFFFFFFFFF`:

```sh
terminal_native/build/app/mt-cli --connstring pn532_uart:/dev/cu.usbserial-TFGTPBFT:115200 read-block 4
terminal_native/build/app/mt-cli --connstring pn532_uart:/dev/cu.usbserial-TFGTPBFT:115200 dump
```

Write a safe data block only. The C API refuses block `0` and trailer blocks
`3,7,11,...,63`.

```sh
terminal_native/build/app/mt-cli --connstring pn532_uart:/dev/cu.usbserial-TFGTPBFT:115200 write-block-hex 4 52504f34010000000000000000000000
```

Current real-card check:

```text
UID: 2a572006
Card type: MIFARE Classic 1K
Readable blocks with Key A FFFFFFFFFFFF: 64/64
```

If macOS smart-card services capture the reader, try this only when the reader
is connected and libnfc cannot open it:

```sh
sudo launchctl disable system/com.apple.ifdreader
```
