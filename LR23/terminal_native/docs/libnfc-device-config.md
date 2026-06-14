# libnfc device config

Active device configs are loaded from:

```text
terminal_native/vendor/libnfc/etc/nfc/devices.d
```

Do not keep placeholder files there: libnfc tries to open every `*.conf`.

For direct PN53x USB readers:

```text
name = "PN532 USB"
connstring = "pn53x_usb"
```

For USB-UART PN532 boards, replace the serial port with the value from
`ls /dev/cu.*`:

```text
name = "PN532 UART"
connstring = "pn532_uart:/dev/cu.usbserial-XXXX:115200"
```

For the currently connected CP2102 board:

```text
name = "PN532 UART"
connstring = "pn532_uart:/dev/cu.usbserial-TFGTPBFT:115200"
```
