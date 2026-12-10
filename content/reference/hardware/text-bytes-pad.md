---
title: "Text, Bytes & PAD"
weight: 6
url: /reference/modules/text-bytes-pad/
aliases:
  - /guide/08-strings-and-io/
description: "When to use Text, Bytes, a reusable buffer, or the 64-byte scratch PAD."
tags: [text, bytes, pad, data]
---

Because Frothy runs without a garbage collector, strings and byte arrays split into four distinct tools depending on how long they need to live:

| Kind | Best for | Lifetime |
| --- | --- | --- |
| `Text` | Fixed strings and saved I/O snapshots | Lives in the object table until `save`, `clear`, or reboot; survives `save` |
| `Bytes` | Live I/O reads and temporary slices | Freed at the end of the current loop pass or prompt form |
| buffer | Values that get overwritten repeatedly | Fixed capacity reserved once at top level; survives `save` |
| `PAD` | Building one small frame a byte at a time | Single shared 64-byte scratch area until you call `pad.reset:` |

The main thing to keep in mind is that every new `Text` value stays allocated until the next `save`, `clear`, or reboot. Don't build fresh `Text` inside a long loop; use a **buffer** for changing strings, and `print:` or `print.value:` for logging numbers (neither allocates `Text`).

## Packing an HTTP read into `Text`

I/O calls like `http.get:` return temporary `Bytes`, which can't sit directly in a top-level variable. Pack them into `Text` if you want to keep a one-off copy:

```frothy
body is text.pack: (http.get: "http://example.com/")
text.length: body
```

Inside a function, a `here` local can hold `Bytes` for the duration of that call without copying anything:

```frothy
to fetch-size with url [
  here body is http.get: url
  bytes.length: body
]
```

## Keep the latest HTTP body in a buffer {#keep-the-latest-http-body-in-a-buffer}

If your program fetches a reply over and over in a timer or loop, put it in a `buffer` instead of calling `text.pack:`. `text.pack:` allocates a new `Text` entry whenever the reply changes, whereas `buffer.set:` overwrites the exact same fixed memory forever:

```frothy
reply is buffer: 512

to fetch with url [
  buffer.set: reply, (http.get: url)
]
```

If a response comes back longer than 512 bytes, `buffer.set:` fails with `capacity exceeded (4)` and leaves the previous contents of `reply` intact.

## Text

| Function | Result | What it does |
| --- | --- | --- |
| [`text.length`](/reference/words/#text-length) | `Int` | Byte count |
| [`text.equals?`](/reference/words/#text-equals) | `Bool` | Byte-for-byte comparison |
| [`text.concat`](/reference/words/#text-concat) | `Text` | Join two `Text` values into a new one |
| [`text.at`](/reference/words/#text-at) | `Int` | Raw byte (`0..255`) at index |
| [`text.from-int`](/reference/words/#text-from-int) | `Text` | Format an integer as decimal `Text` |
| [`text.pack`](/reference/words/#text-pack) | `Text` | Copy `Bytes` into `Text` (reusing an existing identical copy if one exists) |

`Text` is immutable and byte-indexed (not UTF-8 code points). Literals support `\n`, `\r`, `\t`, `\"`, `\\`, and `\xHH`. One `Text` value holds up to 4,096 bytes. All newly created `Text` since the last `save` plus the capacities of all buffers share one 4,096-byte RAM pool, and `Text` shares the object table with `Cells`, records, and buffers (128 entries on ESP32, 96 on RP2040).

```frothy
greeting is text.concat: "hello, ", "Frothy"
text.at: greeting, 0
text.equals?: greeting, "hello, Frothy"
```

## Bytes

| Function | Result | What it does |
| --- | --- | --- |
| [`bytes.from-text`](/reference/words/#bytes-from-text) | `Bytes` | Copy `Text` into temporary `Bytes` |
| [`bytes.from-byte`](/reference/words/#bytes-from-byte) | `Bytes` | Single-byte slice from `0..255` |
| [`bytes.from-int`](/reference/words/#bytes-from-int) | `Bytes` | Format an integer as ASCII `Bytes` |
| [`bytes.length`](/reference/words/#bytes-length) | `Int` | Byte count |
| [`bytes.at`](/reference/words/#bytes-at) | `Int` | Raw byte at index |
| [`bytes.equals?`](/reference/words/#bytes-equals) | `Bool` | Byte-for-byte comparison |
| [`bytes.concat`](/reference/words/#bytes-concat) | `Bytes` | Join two `Bytes` values |
| [`console.read-line`](/reference/words/#console-read-line) | `Bytes` | Read one printable line from the console |

Up to 8 `Bytes` values (4,096 bytes total) can exist at the same instant. Every iteration of `repeat`, `while`, and `forever` frees the `Bytes` made during that iteration; event bodies and failed `attempt` blocks free theirs when they finish; and the prompt clears everything after each top-level form. That is why a loop polling `i2c.read:` or `http.get:` can run forever.

Because each loop pass frees its `Bytes`, Frothy catches any attempt to store a `Bytes` value into an outer local with `set` and throws `not saved (13)`. Declare it fresh with `here` inside the loop body instead.

You also can't store `Bytes` in top-level variables, `Cells`, or record fields. Consume them immediately, hold them in a `here` local for one function call, copy them into a buffer, or pack them into `Text`:

```frothy
make-frame is fn [
  here head is bytes.from-text: "value="
  here value is bytes.from-int: 42
  here frame is bytes.concat: head, value
  text.pack: frame
]

frame-text is make-frame:
```

Output functions (`print`, `i2c.write`, `tcp.write`, `http.post`, BLE writes) accept `Text`, `Bytes`, or a buffer interchangeably. Read functions (`console.read-line`, `i2c.read`, `tcp.read`, `http.get`, BLE reads) return `Bytes`.

## Buffers

| Function | Result | What it does |
| --- | --- | --- |
| [`buffer.set`](/reference/words/#buffer-set) | `nil` | Replace contents with an `Int`, `Text`, `Bytes`, or buffer |
| [`buffer.append`](/reference/words/#buffer-append) | `nil` | Append an `Int`, `Text`, `Bytes`, or buffer |
| [`buffer.length`](/reference/words/#buffer-length) | `Int` | Current byte count |
| [`buffer.capacity`](/reference/words/#buffer-capacity) | `Int` | Fixed maximum capacity |
| [`buffer.at`](/reference/words/#buffer-at) | `Int` | Byte at index |
| [`buffer.equals?`](/reference/words/#buffer-equals) | `Bool` | Byte-for-byte comparison |

Define a buffer at top level with `name is buffer: N`. Its capacity counts against the 4,096-byte RAM Text pool (`mem objects` shows total buffer bytes under `objects.buffers.used`). See [Buffers](/reference/language/#buffers) for redefinition and `save` rules.

## PAD

`PAD` is a single global 64-byte scratch buffer for assembling bytes one at a time without allocating `Bytes` slices along the way:

```frothy
pad.reset:
pad.emit-byte: 65
pad.emit-byte: 84
pad.type:
command is pad.pack:
```

| Function | Result | What it does |
| --- | --- | --- |
| [`pad.reset`](/reference/words/#pad-reset) | `nil` | Clear the PAD |
| [`pad.emit-byte`](/reference/words/#pad-emit-byte) | `nil` | Append one byte (`0..255`) |
| [`pad.length`](/reference/words/#pad-length) | `Int` | Current length |
| [`pad.peek-byte`](/reference/words/#pad-peek-byte) | `Int` | Read byte at index |
| [`pad.type`](/reference/words/#pad-type) | `nil` | Print PAD contents to the console |
| [`pad.pack`](/reference/words/#pad-pack) | `Text` | Copy PAD contents into `Text` |

`pad.emit-byte` throws `capacity exceeded (4)` if you pass 64 bytes, and `pad.pack` leaves the PAD untouched, so call `pad.reset:` before building the next message if you don't want to append onto the previous one.
