---
title: "PWM"
weight: 9
url: /reference/modules/pwm/
aliases:
  - /reference/hardware/pwm/
description: "Open a hardware PWM channel, set duty from 0 to 10000, and avoid input-only or flash pins."
icon: waves
tags: [pwm, led, duty]
---

PWM switches a pin rapidly at a fixed frequency so you can dim LEDs, drive buzzers, or control RC servos and DC motor drivers.

## Fading the built-in LED

```frothy
channel is pwm.open: $led_builtin, 1000

repeat 21 as i [
  pwm.write: channel, i * 500
  wait: 30
]

pwm.write: channel, 0
pwm.close: channel
set channel to nil
```

On boards whose built-in LED is wired active-low, higher duty numbers look dimmer rather than brighter.

## Function list

| Function | Result | What it does |
| --- | --- | --- |
| [`pwm.open`](/reference/words/#pwm-open) | `Handle` | Open a PWM channel on `(pin, freq_hz)` |
| [`pwm.write`](/reference/words/#pwm-write) | `nil` | Set duty cycle (`0` through `10000`) |
| [`pwm.close`](/reference/words/#pwm-close) | `nil` | Stop PWM output and release the handle |

## Frequency and duty scale

```frothy
channel is pwm.open: 4, 5000
pwm.write: channel, 2500  -- 25% duty
pwm.write: channel, 7500  -- 75% duty
```

Duty always runs from `0` (0%) to `10000` (100.00%), regardless of the underlying chip's hardware resolution. Values outside `0..10000` raise an error rather than silently clamping. Frequency is in Hz; unsupported pins, out-of-range frequencies, or running out of hardware channels return an error.

## Which pins can run PWM

Any output-capable GPIO can carry PWM because the chip routes its PWM peripheral through the GPIO matrix rather than limiting you to a fixed set of pins. Still, two hardware rules apply everywhere:

- **Input-only pins won't work.** Pins without an output driver reject `pwm.open:`. On a classic ESP32 DevKit V1, that means GPIO 34, 35, 36, and 39.
- **Never drive the module's SPI flash pins.** On classic ESP32 modules, GPIO 6–11 are wired straight to the onboard flash chip. They look output-capable to the peripheral, so `pwm.open:` accepts them, and driving them immediately clobbers the firmware's own flash bus and crashes the board. Check your board pinout before picking a pin.

Once a pin holds an open PWM channel, calling `pwm.open:` on it with a *different* frequency fails with `busy (25)`, and calling `gpio.write:` or `gpio.mode:` on it also fails with `busy (25)` so a stray digital write can't silently detach the PWM timer. Calling `pwm.open:` with the exact same pin and frequency returns the existing handle. Current boards allow up to 4 open PWM channels at once; close one before opening a fifth.

## Handle lifetime

`pwm.open:` returns a live `Handle` that resets on power loss. Close it when you're done, or keep the variable initialized to `false`/`nil` and open the channel in `boot`:

```frothy
channel is false

dimmer.open is fn [
  set channel to pwm.open: 4, 1000
]

dimmer.close is fn [
  pwm.close: channel
  set channel to false
]

boot is fn [ dimmer.open: ]
```

If you need a finite, precisely timed sequence of microsecond pulses rather than a continuous duty cycle, see [Digital Signals](/reference/modules/signals/). For a live PWM walkthrough with `notice 100` and **Plot**, see [Handles and AI Audition](/guide/06-handles-and-ai-audition/).
