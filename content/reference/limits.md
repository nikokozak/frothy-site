---
title: "Limits"
weight: 3
url: /limits/
aliases:
  - /reference/limits/
description: "Every fixed table size on ESP32 and RP2040 boards, and what to do when you hit one."
icon: gauge
tags: [limits, capacity, memory, errors]
guideTopic: true
---

Frothy runs out of fixed-size tables with no garbage collector. When a table fills up, the board stops the form with `capacity exceeded (4)` and usually adds a `note:` line naming the exact table and limit:

```text
error: capacity exceeded (4)
note: pending code is full (limit 4178 bytes) -- a save that succeeds frees it
```

These numbers match Frothy v0.1.24. Every ESP32 board shares the same limits except for the XIAO ESP32C3's smaller pending-code budget, and both RP2040 boards share the same limits. The browser editor's **Run in browser** runtime (`host_browser`) matches the ESP32 core-language limits (`256` user names, `4,178` bytes of pending code, `128` object entries, `32`-element `Cells`, `128` total cell elements, and `24` call depth) with session RAM only and no hardware handles or events. Run `mem` at the prompt anytime to see how full each table currently is.

| Table or limit | ESP32 boards | RP2040 boards |
| --- | --- | --- |
| User-defined names (saved or unsaved) | 256 | 192 |
| Pending compiled code and parameter names before `save` | 4,178 bytes (1,114 on XIAO ESP32C3) | 4,178 bytes |
| Input line length | 511 bytes | 511 bytes |
| Parse nodes in one form | 64 | 64 |
| Object table entries (`Text`, `Cells`, records, buffers) | 128 | 96 |
| RAM Text pool (new `Text` + total buffer capacities) | 4,096 bytes | 4,096 bytes |
| Total `Cells` elements in use | 128 | 128 |
| Elements in a single `Cells` value | 32 | 32 |
| Fields in a single record | 4 | 4 |
| Open handles | 16 | 12 |
| Event bindings | 16 | 16 |
| Concurrent `Bytes` values | 8 (4,096 bytes total) | 8 (4,096 bytes total) |
| PAD size | 64 bytes | 64 bytes |
| Parameters in one function | 8 | 8 |
| Locals in one function (including 1 per nested loop) | 16 | 16 |
| Expressions in one block | 24 | 24 |
| Nested parentheses | 15 | 15 |
| Call depth | 24 | 24 |
| Bytes in one identifier | 48 | 48 |
| Integer range | -1,073,741,824 to 1,073,741,823 | same |

A few name-lifetime details: `save` doesn't free user names you've defined (though it does clean up reserved names left behind by removed library functions once no saved code references them). `clear` drops unsaved names, and `wipe-user` clears all user names and saved user code at once. Network functions have a few separate caps (4 TCP connections on ESP32, 2 on Nano RP2040 Connect, 4,096-byte HTTP body cap), listed on [Wi-Fi, HTTP & TCP](/reference/modules/wifi/).

## Pending code before `save`

Every definition you send writes its compiled code and parameter names into a 4,178-byte RAM staging area (1,114 bytes on the XIAO ESP32C3). Redefining a function appends the new copy while leaving the old copy in staging until `save` compacts everything into flash.

Take a short 51-byte function like this:

```frothy
to pulse with pin [ gpio.write: pin, 1; gpio.write: pin, 0; gpio.write: pin, 1; gpio.write: pin, 0 ]
```

You can define or redefine it 81 times on most boards before the 82nd hits the cap (on the XIAO ESP32C3, the 22nd fails).

When pending code fills up, run `save`, then re-send from the definition that failed. If you're sending a big `.fr` file, drop a `save` line between chunks of definitions. `mem code` shows how much staging room is left.

## Long lines and large forms

The serial reader accepts at most 511 bytes per line. Because the browser editor and `frothy send` flatten each multiline form onto a single wire line (escaping newlines and backslashes as two bytes each, plus 12 bytes of framing, and counting indentation), a very long or heavily indented function can trip the limit before it even reaches the parser:

```text
error: capacity exceeded (4)
note: the line limit is 511 bytes
```

A single form also has to fit in 64 parse nodes, so a function containing 20 calls like `gpio.write: pin, 1` fits while 21 calls won't. If you hit that limit, split the function into smaller helpers and call one from the next.

## `Text` vs. `Bytes` inside loops

Every newly created `Text` value takes an entry in the object table and holds it until the next `save`, `clear`, or reboot, even if you never bind it to a name. Because of that, this loop runs out of object entries after 128 iterations on ESP32 (96 on RP2040):

```frothy
repeat 200 as i [ text.from-int: i ]
```

```text
error: capacity exceeded (4)
note: object table is full (limit 128)
```

When you print numbers inside a loop, use `print:` or `print.value:` because neither allocates a `Text` object. For strings or payloads that keep changing (such as polling an HTTP endpoint), use a [buffer](/reference/language/#buffers), which claims its space once and reuses it indefinitely.

`Bytes` values don't leak across loops. Every iteration of `repeat`, `while`, and `forever` frees the `Bytes` created during that pass, so calling `i2c.read` or `http.get` inside a `forever` loop runs indefinitely as long as no single pass exceeds 8 live `Bytes` values or 4,096 total bytes.

Finally, each nested loop uses one of a function's 16 locals. A function with 16 locals plus a loop fails with `capacity exceeded (4)` and `note: space for locals in one form is full (limit 16)`.
