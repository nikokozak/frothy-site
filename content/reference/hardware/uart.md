---
title: "UART"
weight: 8
url: /reference/modules/uart/
aliases:
  - /reference/hardware/uart/
description: "Open an auxiliary UART, send and receive bytes without blocking, and manage the handle."
icon: cable
tags: [uart, serial, bytes]
---

Auxiliary UARTs let a board talk to GPS modules, RS-232 gear, thermal printers, motor controllers, and anything else that speaks raw serial bytes, while leaving the main REPL console untouched on its own port.

(Note: `uart.*` is available on ESP32 boards; RP2040 boards don't ship auxiliary UART functions yet.)

## Sending and receiving a byte

```frothy
aux is uart.open-on: 1, 17, 16, $baud_115200
uart.write-byte: aux, 65

when (uart.available: aux) > 0 [
  uart.read-byte: aux
]

uart.close: aux
set aux to nil
```

`65` is ASCII `A`. UART reads and writes work one `0..255` integer byte at a time, so loop when you need to send or drain a longer frame.

## Function list

| Function | Result | What it does |
| --- | --- | --- |
| [`uart.open`](/reference/words/#uart-open) | `Handle` | Open a UART port on its default pins |
| [`uart.open-on`](/reference/words/#uart-open-on) | `Handle` | Open a UART port on explicit TX and RX pins |
| [`uart.available`](/reference/words/#uart-available) | `Int` | Number of bytes sitting in the RX buffer |
| [`uart.read-byte`](/reference/words/#uart-read-byte) | `Int` | Read one byte (`0..255`), or `-1` if the buffer is empty |
| [`uart.write-byte`](/reference/words/#uart-write-byte) | `nil` | Send one byte (`0..255`) |
| [`uart.close`](/reference/words/#uart-close) | `nil` | Close the port and free its handle |

## Baud constants

The `$baud_*` constants are plain integers, so you can pass any integer baud rate directly (for example, `uart.open: 1, 4800`):

| Constant | Baud |
| --- | ---: |
| [`$baud_1200`](/reference/words/#baud-1200) | 1200 |
| [`$baud_9600`](/reference/words/#baud-9600) | 9600 |
| [`$baud_19200`](/reference/words/#baud-19200) | 19200 |
| [`$baud_38400`](/reference/words/#baud-38400) | 38400 |
| [`$baud_57600`](/reference/words/#baud-57600) | 57600 |
| [`$baud_115200`](/reference/words/#baud-115200) | 115200 |

```frothy
aux is uart.open: 1, $baud_9600
```

`uart.open:` picks the port's default pins; use `uart.open-on:` when your circuit uses different TX/RX pins. Just make sure the port and pins don't collide with the active REPL console or another open peripheral.

## Exclusive ownership (`busy (25)`)

Each hardware UART port only belongs to one owner at a time. Trying to open a valid port that is already in use (including the port carrying the active REPL) fails with `busy (25)`:

```text
error: busy: 0 (25)
detail: uart.open argument 1 was rejected
```

Either reuse the handle you already opened, close it first, or pick a different port. Unlike a bad port number, code 25 specifically means the port exists and something else already holds it (see [code 25](/errors/#code-25)).

## Nonblocking reads

`uart.read-byte:` never hangs waiting for bytes. If nothing is in the receive queue, it immediately returns `-1`:

```frothy
to drain-uart with handle [
  while (uart.available: handle) > 0 [
    print.value: "byte", (uart.read-byte: handle)
  ]
]
```

## Auxiliary UART vs. console routing

- Use **`uart.*`** when your program needs to talk to another serial device while you stay connected to the REPL over USB.
- Use **[`console.read-line`](/reference/modules/console/#read-input-as-data)** when a running function needs to ask you for a line of input on the REPL itself.
- Use **[`console.uart`](/reference/modules/console/)** only when you actually want to move the entire REPL prompt onto another pair of UART pins (say, hooking up a serial typewriter or an external terminal).

Like all handles, an open UART won't survive a reboot, so reopen it in `boot`. A bare `save` at the prompt writes open handle variables as `nil` with [notice 100](/errors/#notice-100) while leaving your live port open; calling `save:` from inside a function returns [prompt only (26)](/errors/#code-26).
