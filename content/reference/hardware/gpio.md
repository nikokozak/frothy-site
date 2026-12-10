---
title: "GPIO & ADC"
weight: 2
url: /reference/modules/gpio/
aliases:
  - /reference/hardware/gpio/
description: "Set pin modes, read and write digital levels, watch edges, and sample analog inputs."
icon: toggle-right
tags: [gpio, adc, pins]
---

Toggling a pin or reading a switch is usually the first thing you want to test on a fresh board. Start with `$led_builtin` and `$boot_button` before wiring up a breadboard.

## Reading a button to drive an LED

```frothy
gpio.output: $led_builtin
gpio.input: $boot_button

show-button is fn [
  if (gpio.read: $boot_button) = 0 [
    led.on:
  ] else [
    led.off:
  ]
]

show-button:
```

On ESP32 boards, `$boot_button` is active-low (released reads `1`, held down reads `0`). Because RP2040 boards don't have `$boot_button` and a couple of ESP32 boards have no onboard LED, check [Boards](/boards/) for your target.

## Internal pull-ups

Passing mode `2` to `gpio.mode:` sets a pin as an input with its internal pull-up resistor enabled. That's all you need for a tactile switch wired straight between the pin and `GND` with no external resistor: it reads `1` when open and `0` when pressed.

```frothy
to button.pressed? with pin [
  gpio.mode: pin, 2
  (gpio.read: pin) = 0
]
```

Modes `0` (input), `1` (output), and `2` (input with pull-up) work on both ESP32 and RP2040. Any other mode number fails with `bad value (3)`.

## Digital functions

| Function | Result | What it does |
| --- | --- | --- |
| [`gpio.mode`](/reference/words/#gpio-mode) | `nil` | Set mode `0` (input), `1` (output), or `2` (input with pull-up) |
| [`gpio.write`](/reference/words/#gpio-write) | `nil` | Drive level `0` or `1` |
| [`gpio.read`](/reference/words/#gpio-read) | `Int` | Read digital level (`0` or `1`) |
| [`gpio.input`](/reference/words/#gpio-input) | `nil` | Shorthand for input mode (`0`) |
| [`gpio.output`](/reference/words/#gpio-output) | `nil` | Shorthand for output mode (`1`) |
| [`gpio.high`](/reference/words/#gpio-high) | `nil` | Write `1` |
| [`gpio.low`](/reference/words/#gpio-low) | `nil` | Write `0` |
| [`gpio.toggle`](/reference/words/#gpio-toggle) | `nil` | Read the pin and write the opposite level |

The `gpio.*` functions always speak raw `0`/`1` electrical levels. The `led.*` helpers flip polarity automatically using `$led_active_level`, so `led.on:` works the same on active-high and active-low LEDs.

## Watching edges

Instead of polling a pin in a loop, register an edge watcher inside a function and call that function once:

```frothy
arm-button is fn [
  on $boot_button falling debounce 25 [
    led.toggle:
  ]
]

arm-button:
```

Edges can be `rising`, `falling`, or `changes`, with an optional `debounce <ms>` window. Clear the watcher with `cancel $boot_button`. See [Events](/reference/modules/events/) for safe-point dispatch and capacity limits.

## Analog input (ADC)

```frothy
raw is adc.read: $a0
percent is adc.percent: $a0
above-half? is adc.above?: $a0, 2047
```

| Function | Result | What it does |
| --- | --- | --- |
| [`adc.read`](/reference/words/#adc-read) | `Int` | Raw 12-bit converter count (`0..4095`) |
| [`adc.above?`](/reference/words/#adc-above) | `Bool` | True when one sample is strictly above the threshold |
| [`adc.percent`](/reference/words/#adc-percent) | `Int` | Scales `0..4095` to `0..100` |

`adc.read:` only accepts pins wired to the chip's first ADC unit; passing anything else throws `bad value (3)`. On ESP32 chips that have an ADC2 unit, Frothy doesn't expose it because ADC2 shares internal hardware with the Wi-Fi radio and either fails or returns junk as soon as Wi-Fi turns on. Which pins sit on ADC1 depends on the chip (GPIO 32–39 on a classic ESP32 DevKit V1, for example); `$a0` always points to a valid analog pin on your board.

Keep in mind that an unconnected analog pin floats all over the place, and raw microcontroller ADCs are noisy. If your readings jitter, wire a proper voltage divider or capacitor at the pin and average a few reads in software.
