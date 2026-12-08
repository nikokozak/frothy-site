---
title: "Hardware Modules"
weight: 3
url: /reference/modules/
aliases:
  - /reference/hardware/
  - /guide/09-talking-to-hardware/
  - /guide/08-hardware-and-the-protoboard/
description: "Guides for GPIO, ADC, timing, events, math, Text/Bytes/PAD, I2C, UART, PWM, digital signals, console routing, Wi-Fi, BLE, and power."
tags: [gpio, wifi, i2c, ble]
guideTopic: true
---

Each module page shows how one peripheral or data area actually works in practice — a small working example, the quirks and limits worth knowing up front, and links straight into the [Word Catalog](/reference/words/) for exact signatures.

## Starting with the board

- [Board Constants & Helpers](/reference/modules/board/): named board pins (`$led_builtin`, `$a0`, `$sda`, `$scl`), LED helpers, and the small source library loaded at boot.
- [GPIO & ADC](/reference/modules/gpio/): digital inputs/outputs, internal pull-ups, edge watchers, and analog reads.
- [Timing](/reference/modules/timing/): interruptible millisecond sleeps and monotonic uptime clocks.
- [Events](/reference/modules/events/): timers, GPIO edges, Wi-Fi drop/reconnect hooks, cancellation, and `! ` output.

## Working with data

- [Math & Random](/reference/modules/math-and-random/): integer scaling, clamping, floor square roots, wrapping, and deterministic pseudo-random numbers.
- [Text, Bytes & PAD](/reference/modules/text-bytes-pad/): durable `Text`, transient I/O `Bytes`, reusable buffers, and the 64-byte scratch `PAD`.

## Talking to hardware

- [I2C](/reference/modules/i2c/): opening a bus, raw byte reads/writes, and 8-bit / 16-bit register helpers.
- [UART](/reference/modules/uart/): auxiliary serial ports and nonblocking byte reads.
- [PWM](/reference/modules/pwm/): opening frequency channels and setting `0..10000` duty cycles.
- [Digital Signals](/reference/modules/signals/): 100-nanosecond edge capture (`trace.*`) and finite pulse playback (`pulse.*`).
- [Console Input & Routing](/reference/modules/console/): reading lines as data with `console.read-line`, moving the REPL onto a UART, and getting back to default.

## Radios and power

- [Wi-Fi, HTTP & TCP](/reference/modules/wifi/): stored credentials, captive access points, bounded HTTP `GET`/`POST`, and streaming TCP sockets.
- [Bluetooth Low Energy](/reference/modules/bluetooth/): scanning, advertising, connecting, and talking to local or remote GATT characteristics.
- [Power](/reference/modules/power/): hardware watchdog supervision, GPIO wake, and deep sleep.

The ESP32 builds include everything listed here (except `trace.*` on the XIAO ESP32C3). RP2040 and custom profiles omit some modules — running `words` on the board itself always shows exactly what your firmware has compiled in.

One rule applies across all I/O modules: reads return transient `Bytes` (pack into `Text` or copy into a buffer if you need to keep them), and open peripherals return live `Handle` values that don't survive a reboot. Reopen needed handles inside `boot`.
