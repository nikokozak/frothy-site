---
title: "Blink an LED"
weight: 2
description: "Connect to a board, start a periodic blink timer, redefine it while it runs, inspect it with see, and save to flash."
---

Blinking an LED is a quick way to confirm that serial communication works and that redefining a word updates a running timer without resetting the chip.

## 1. Connect to the board

- **Browser editor:** Open [app.frothy.dev/editor](https://app.frothy.dev/editor) and click **Connect**.
- **Terminal:** Run `frothy doctor`, then `frothy connect`.

NodeMCU ESP-32S and XIAO ESP32C3 have no onboard LED (`$led_builtin` is `nil`), so on those boards wire an LED and current-limiting resistor to a spare GPIO pin and pass that pin number to `gpio.write:` instead of calling `led.*`.

## 2. Toggle the LED by hand

Run these lines one at a time (**Run Line** in the browser editor, or Enter at the prompt):

```frothy
led.on:
wait: 200
led.off:
```

If nothing lights up, check [Boards](/boards/) to confirm how `$led_builtin` is wired on your board before continuing.

## 3. Start a periodic timer

Create a `delay` variable, a `tick` word, and a starter word that registers an `every` event:

```frothy
delay is 400

tick is fn [
  led.toggle:
]

blink.start is fn [
  every delay [ tick: ]
]

blink.start:
```

The LED blinks every 400 ms while the prompt stays open.

## 4. Redefine `tick` while it runs

While the timer is still firing, send a new `tick` that double-pulses the LED and prints uptime:

```frothy
tick is fn [
  led.toggle:
  wait: 40
  led.toggle:
  print.value: "ms", millis:
]
```

Because calls look up names live, the running `every` timer picks up the new `tick` body on its next pass.

## 5. Inspect and save

Check what the board currently holds:

```frothy
see tick
words
events
```

You can stop the timer with `cancel every 400`. If you want the blink to start automatically when the board powers on, put it in `boot` and run `save`:

```frothy
boot is fn [ blink.start: ]
save
```

If you want to erase your saved program later and start fresh, run `dangerous.wipe` at the prompt.
