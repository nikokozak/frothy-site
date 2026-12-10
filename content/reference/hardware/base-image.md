---
title: "Board Constants & Helpers"
weight: 1
url: /reference/modules/board/
aliases:
  - /reference/hardware/base-image/
description: "Named board pins, LED helpers, GPIO wrappers, and the small Frothy source library loaded at boot."
icon: circuit-board
tags: [board, pins, led]
---

Every board boots with the core language, its target-native C functions, a small set of named pin constants, and a handful of Frothy source helpers already installed in the base image.

## Quick look

```frothy
gpio.output: $led_builtin
led.blink: 3, 75
adc.percent: $a0
```

Using the `$` constants instead of raw GPIO numbers lets the same sketch move across boards without rewriting pin numbers every time. The helper functions are ordinary Frothy code sitting on top of the native primitives.

## Board constants

| Name | Meaning |
| --- | --- |
| [`$led_builtin`](/reference/words/#led-builtin) | Built-in LED pin (`nil` if the board doesn't have one) |
| [`$led_active_level`](/reference/words/#led-active-level) | Level (`0` or `1`) that turns the built-in LED on |
| [`$boot_button`](/reference/words/#boot-button) | Boot button pin (ESP32 boards only) |
| [`$a0`](/reference/words/#a0) | Default analog input pin |
| [`$sda`](/reference/words/#sda) | Default I2C data pin |
| [`$scl`](/reference/words/#scl) | Default I2C clock pin |

All seven supported boards bind these names to their own physical pins and LED polarity (with `$led_builtin` set to `nil` on NodeMCU ESP-32S and XIAO ESP32C3, and no `$boot_button` on RP2040). Reach for the constants first unless your circuit is wired to a specific header pin.

## GPIO helpers

The underlying primitives are `gpio.mode`, `gpio.write`, and `gpio.read`. The base library wraps them in shorter, clearer names:

```frothy
gpio.output: 4
gpio.high: 4
gpio.toggle: 4
gpio.low: 4
gpio.input: 4
```

## Built-in LED helpers

The `led.*` functions automatically respect `$led_active_level`, so `led.on:` actually turns the LED on whether the board wires it active-high or active-low:

```frothy
led.on:
led.toggle:
led.off:
led.blink: 3, 75
```

To blink any other pin the same way, use `blink: pin, count, wait_ms`.

## Math, ADC, and random helpers

The base source library also defines:

- [`adc.percent`](/reference/words/#adc-percent): scales a raw `0..4095` ADC read to `0..100`
- [`wrap`](/reference/words/#wrap): cyclic remainder (returns `0` if size is nonpositive)
- [`sign`](/reference/words/#sign): returns `-1`, `0`, or `1`
- [`random.chance?`](/reference/words/#random-chance) and [`random.percent?`](/reference/words/#random-percent): boolean probability helpers

Because these are regular Frothy functions in the base image, you can read their exact source straight off the chip:

```frothy
see led.blink
see adc.percent
```

Next up: [GPIO & ADC](/reference/modules/gpio/) for pin modes and analog caveats, or the [Function Catalog](/reference/words/) for every signature.
