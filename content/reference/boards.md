---
title: "Boards"
weight: 2
url: /boards/
description: "The seven ESP32 and RP2040 boards with official Frothy firmware, how each connects, and which boards aren't supported."
icon: cpu
tags: [boards, esp32, rp2040, hardware]
guideTopic: true
---

Frothy ships prebuilt firmware for seven boards. Flash it once from the [browser flasher](https://app.frothy.dev/flash) (or with `frothy flash`), then connect from the [browser editor](https://app.frothy.dev/editor) or any serial terminal.

| Board | CLI board ID | Chip | USB interface | `$led_builtin` | Radio |
| --- | --- | --- | --- | --- | --- |
| ESP32 DevKit V1 | `esp32_devkit_v1` | ESP32 | USB-to-UART bridge | LED pin | Wi-Fi, Bluetooth LE |
| NodeMCU ESP-32S | `nodemcu_esp32s` | ESP32 | USB-to-UART bridge | `nil` | Wi-Fi, Bluetooth LE |
| Seeed Studio XIAO ESP32C3 | `seeed_xiao_esp32c3` | ESP32-C3 | USB Serial/JTAG | `nil` | Wi-Fi, Bluetooth LE |
| Seeed Studio XIAO ESP32C6 | `seeed_xiao_esp32c6` | ESP32-C6 | USB Serial/JTAG | LED pin | Wi-Fi, Bluetooth LE |
| Seeed Studio XIAO ESP32S3 | `seeed_xiao_esp32s3` | ESP32-S3 | USB Serial/JTAG | LED pin | Wi-Fi, Bluetooth LE |
| Seeed Studio XIAO RP2040 | `seeed_xiao_rp2040` | RP2040 | Native USB | LED pin | none |
| Arduino Nano RP2040 Connect | `arduino_nano_rp2040_connect` | RP2040 | Native USB | LED pin | Wi-Fi, Bluetooth LE |

Every supported board defines `$a0`, `$sda`, and `$scl`, and all five ESP32 boards also define `$boot_button`. Using those constants instead of hardcoded pin numbers lets the same `.fr` file move between boards unchanged. On boards where `$led_builtin` is `nil`, calling `led.*` raises an error, so you'll need to wire an external LED and resistor to a GPIO pin and drive it with `gpio.write: pin, 1`.

Every pin on these boards runs at 3.3 V. Don't feed a 5 V signal into any GPIO or ADC pin.

## ESP32 boards

The browser flasher writes ESP32 boards directly over Web Serial. If the flasher can't talk to the bootloader, put the board into download mode manually (see [If no serial port appears](/start/#if-no-port-appears)).

Right after reset, every ESP32 board prints `boot: Ctrl-C or BOOT skips saved code` and gives you a 600 ms safe-boot window. Press Ctrl-C or tap **BOOT** during that window to bypass your saved program whenever a bad `boot` function locks out the prompt.

A few board-specific quirks to know up front:

- **DevKit V1 and NodeMCU ESP-32S** sit behind a CP210x or CH340 USB-to-UART bridge chip, which on some systems requires installing the vendor's serial driver first.
- **XIAO ESP32C3, ESP32C6, and ESP32S3** talk through the chip's built-in USB Serial/JTAG block, which has no hardware flow control. Pasting more than ~1 KB straight into a raw terminal or `frothy connect` can drop bytes silently. Use the browser editor or `frothy send` for larger chunks because both wait for the board's prompt after every form.
- **XIAO ESP32C3** doesn't include `trace.*` and has a smaller pending-code budget (1,114 bytes vs. 4,178 bytes on the other boards).

## RP2040 boards {#rp2040-boards}

For RP2040 boards, the flasher downloads a `.uf2` file. Reboot the board into BOOTSEL mode and drag that file onto the `RPI-RP2` USB drive. The browser flasher can trigger BOOTSEL over USB automatically; if `RPI-RP2` doesn't appear:

- **XIAO RP2040:** hold **BOOT**, tap **RESET**, then release **BOOT**.
- **Nano RP2040 Connect:** with USB plugged in, jumper **REC** to **GND** and tap **RESET**, then pull the jumper once `RPI-RP2` mounts.

RP2040 boards don't have a 600 ms safe-boot window; press Ctrl-C to break out of a `boot` routine that won't return.

A few modules aren't available on RP2040 yet: `uart.*`, `trace.*`, `pulse.*`, `sleep.*`, `watchdog.*`, and the console-routing functions (`console.uart`, `console.default`, `console.info`). The Nano RP2040 Connect has Wi-Fi, HTTP, and TCP, plus BLE scanning and advertising (no BLE connections yet). The XIAO RP2040 has no radio at all. Both RP2040 boards also ship with slightly smaller fixed tables (see [Limits](/limits/)).

## Boards that aren't supported

Frothy doesn't run on the Arduino UNO, UNO R4, Nano, Nano Every, Nano 33 IoT, or Nano R4 because none of those use ESP32 or RP2040 silicon. The Arduino Nano ESP32 does use an ESP32-S3, though it doesn't have an official Frothy board definition yet.
