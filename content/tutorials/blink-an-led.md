---
title: "Blink an LED"
weight: 2
description: "Connect to a board, start a periodic blink event, redefine the blink word while it runs, inspect it with see, and save."
---

Blinking an LED verifies three things: your computer talks to the board over USB serial, the board runs Frothy forms immediately, and redefining a word updates a running event without resetting the chip.

## 1. Connect To The Board

- **Browser editor:** Open [app.frothy.dev/editor](https://app.frothy.dev/editor) and select **Connect**.
- **Terminal (CLI):** Run `frothy doctor`, then `frothy connect`.

If your board has no built-in LED (`$led_builtin` is `nil` on NodeMCU ESP-32S and XIAO ESP32C3), wire an external LED and resistor to a GPIO pin and use that pin number instead of `$led_builtin`.

## 2. Toggle The LED Directly

Send these lines one at a time (**Run Line** in the browser editor, or Enter at the prompt):

```frothy
led.on:
wait: 200
led.off:
```

If the LED does not change, check [Boards](/boards/) for your board's `$led_builtin` setting before continuing.

## 3. Start A Live Periodic Event

Define a top-level slot for the interval, a `tick` word, and a starter word that registers an `every` event:

```frothy
delay is 400

to tick [
  led.toggle:
]

to blink.start [
  every delay [ tick: ]
]

blink.start:
```

The LED blinks every 400 ms while the prompt stays open.

## 4. Redefine `tick` While It Runs

Without stopping the timer or resetting the board, send a new `tick` definition that double-pulses the LED and prints the uptime:

```frothy
to tick [
  led.toggle:
  wait: 40
  led.toggle:
  print.value: "ms", millis:
]
```

Every top-level name resolves through a stable slot. The active `every` event picks up the new `tick` definition on its next pass.

## 5. Inspect And Save

Ask the board what it currently holds:

```frothy
see tick
words
events
```

Stop the event with `cancel every 400`. To run the blink automatically after power-on, register it in `boot` and run `save`:

```frothy
to boot [ blink.start: ]
save
```

To erase the saved overlay later and return to the base image, run `dangerous.wipe` at the prompt.
