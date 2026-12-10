---
title: "Console Input & Routing"
weight: 13
url: /reference/modules/console/
description: "Read a line of text from the prompt as data with console.read-line, or move the entire REPL onto a UART."
icon: terminal
tags: [console, input, uart, repl, recovery]
---

The console is whatever serial link is currently carrying your REPL prompt, responses, `! ` event output, and Ctrl-C recovery. This module lets a running function read a line of plain data from that console, or move the entire REPL onto a different pair of UART pins (useful when you want to wire a board directly to an external serial terminal or a vintage RS-232 typewriter).

## Read input as data {#read-input-as-data}

`console.read-line:` pauses a running function until one line arrives on the active console, strips the line ending, and returns the printable characters as temporary `Bytes` instead of evaluating them as Frothy code:

```frothy
echo-once is fn [
  here line is console.read-line:
  print: line
  print: "\n"
]
```

An empty line returns zero-length `Bytes`, and Ctrl-C interrupts the wait. Because the result is temporary `Bytes`, either use it right away, copy it into a buffer, or pack it into `Text`:

```frothy
answer is text.pack: console.read-line:
```

In the browser editor, run the function and type your response into the **Input for console.read-line** field underneath Output. The editor can't tell which function the board is currently blocked inside, so only submit there while the board is actually waiting at `console.read-line:`.

## Moving the REPL onto a UART

(Note: `console.info`, `console.uart`, and `console.default` are available on ESP32 boards; RP2040 boards only provide `console.read-line`.)

```frothy
console.info:
console.uart: 17, 16, 115200
```

As soon as `console.uart:` succeeds, its reply and every subsequent prompt line switch to those TX/RX pins at that baud rate. Reconnect your terminal (or RS-232 level shifter) there to keep talking. The baud argument is just an integer (`115200` and `$baud_115200` are identical).

| Function | Result | What it does |
| --- | --- | --- |
| [`console.read-line`](/reference/words/#console-read-line) | `Bytes` | Wait for one printable line from the console |
| [`console.info`](/reference/words/#console-info) | `nil` | Print the active console transport, pins, and baud |
| [`console.uart`](/reference/words/#console-uart) | `nil` | Move the entire REPL to `(tx, rx, baud)` |
| [`console.default`](/reference/words/#console-default) | `nil` | Switch back to the board's boot/recovery console |

`console.info:` outputs a line like:

```text
console uart tx=17 rx=16 baud=115200
```

To move back to USB from the UART route:

```frothy
console.default:
```

## Console routing vs. auxiliary UART

- Need your program to prompt a person for input? Use `console.read-line:`.
- Need to move the REPL itself onto external serial pins? Use `console.uart:` and `console.default:`.
- Need your code to talk to a GPS, modem, or sensor while you stay on USB? Use [`uart.*`](/reference/modules/uart/).

Don't open an auxiliary `uart.*` handle on the same port or pins as the active console. Double-check your wiring, voltage levels, and baud rate before running `console.uart:`, because a typo won't crash the chip and will simply leave a healthy board talking to the wrong pins. Don't put `console.uart:` inside `boot` until you've tested the link live; if you do lock yourself out, reboot into ESP32 safe boot to get back to the default USB console.
