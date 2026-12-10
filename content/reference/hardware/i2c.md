---
title: "I2C"
weight: 7
url: /reference/modules/i2c/
aliases:
  - /reference/hardware/i2c/
description: "Open an I2C bus, read and write raw bytes or 8/16-bit registers, and reopen the handle cleanly in boot."
icon: cable
tags: [i2c, sensors, bytes]
---

I2C is how you end up talking to most small sensors, IMUs, DACs, and breakout boards. In Frothy, the bus stays an explicit `Handle`: open it once, hand it to each transfer, and close it when you're done.

## Reading a sensor identity register

Most I2C sensors have a `WHO_AM_I` or device-ID register you can read first to verify your wiring and pull-ups. Swap the 7-bit address and register for whatever your datasheet specifies:

```frothy
bus is i2c.open: 0, $sda, $scl, 400000
identity is i2c.read-reg: bus, 0x68, 0x75
i2c.close: bus
set bus to nil
```

Frothy accepts hex (`0x68`) and binary (`0b1101000`) literals directly, so you don't need to convert datasheet addresses into decimal (`104` / `117`).

## Function list

| Function | Result | What it does |
| --- | --- | --- |
| [`i2c.open`](/reference/words/#i2c-open) | `Handle` | Open an I2C controller on `(port, sda, scl, freq_hz)` |
| [`i2c.write`](/reference/words/#i2c-write) | `nil` | Send `Text`, `Bytes`, or a buffer to a 7-bit address |
| [`i2c.read`](/reference/words/#i2c-read) | `Bytes` | Read `count` bytes from a 7-bit address |
| [`i2c.read-reg`](/reference/words/#i2c-read-reg) | `Int` | Read one 8-bit register |
| [`i2c.write-reg`](/reference/words/#i2c-write-reg) | `nil` | Write one 8-bit register |
| [`i2c.read-reg16`](/reference/words/#i2c-read-reg16) | `Int` | Read one big-endian 16-bit register |
| [`i2c.write-reg16`](/reference/words/#i2c-write-reg16) | `nil` | Write one big-endian 16-bit register |
| [`i2c.close`](/reference/words/#i2c-close) | `nil` | Close the bus and release its handle |

## Opening and closing a bus

```frothy
bus is i2c.open: 0, $sda, $scl, 100000
-- transfers go here
i2c.close: bus
set bus to nil
```

`$sda` and `$scl` map to your board's default I2C pins; pass raw GPIO numbers if you wired the bus elsewhere. Standard clock speeds are `100000` Hz (100 kHz) and `400000` Hz (400 kHz), depending on your breakout, pull-up resistors, and wire length.

`i2c.open:` returns a `Handle`, not a port integer. Once you close it, that handle is dead and can't be reused.

## Raw byte transfers

`i2c.write:` takes `Text`, `Bytes`, or a buffer, which makes sending short command bytes easy:

```frothy
i2c.write: bus, 0x68, "\x6b\x00"

inspect-reply is fn [
  here reply is i2c.read: bus, 0x68, 2
  bytes.at: reply, 0
  bytes.at: reply, 1
]

inspect-reply:
```

`i2c.read:` returns temporary `Bytes`. Consume them in a `here` local, copy them into a buffer, or pack them into `Text` if you want to hold onto a snapshot:

```frothy
saved-reply is text.pack: (i2c.read: bus, 0x68, 2)
```

A missing pull-up, wrong address, NACK from the sensor, or bus timeout returns an error rather than hanging the chip.

## Register helpers

Most sensors follow the write-register-address, then read-value pattern:

```frothy
i2c.write-reg: bus, 0x68, 0x6b, 0
who-am-i is i2c.read-reg: bus, 0x68, 0x75

i2c.write-reg16: bus, 0x48, 0x01, 0x8000
config is i2c.read-reg16: bus, 0x48, 0x01
```

`i2c.read-reg16` and `i2c.write-reg16` assume big-endian byte order (MSB first). If your sensor uses little-endian 16-bit registers, 16-bit register addresses, or multi-byte burst reads, assemble the transfer with raw `i2c.write:` and `i2c.read:` instead.

## Reopening after reboot

Because I2C handles don't survive power loss, `save` writes open handle variables as `nil` (with notice 100) so flash never carries a dead handle. Initialize `bus` to `nil` or `false` and open the bus inside `boot`:

```frothy
bus is false

sensor.open is fn [
  set bus to i2c.open: 0, $sda, $scl, 400000
]

sensor.close is fn [
  i2c.close: bus
  set bus to false
]

boot is fn [ sensor.open: ]
```

See [Persist the recipe, not the handle](/reference/device/image-and-persistence/#persist-the-recipe-not-the-handle) for the full lifecycle, and [Text, Bytes & PAD](/reference/modules/text-bytes-pad/) for byte lifetimes.
