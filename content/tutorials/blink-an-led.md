---
title: "Blink an LED"
weight: 2
description: "Connect to a board, start a periodic blink timer, redefine it while it runs, inspect it with see, and save to flash."
---

Blinking an LED is the fastest way to verify the whole loop: your computer is talking to the board over USB serial, the chip runs forms as soon as they arrive, and redefining a word changes a live timer without rebooting anything.

## 1. Connect to the board

- **Browser editor:** Open [app.frothy.dev/editor](https://app.frothy.dev/editor) and click **Connect**.
- **Terminal:** Run `frothy doctor`, then `frothy connect`.

A couple of supported boards don't have an onboard LED (`$led_builtin` is `nil` on NodeMCU ESP-32S and XIAO ESP32C3). On those, wire an LED and current-limiting resistor to a spare GPIO pin and pass that pin number to `gpio.write:` instead of calling `led.*`.

## 2. Toggle the LED by hand

Run these three lines one at a time (**Run Line** in the browser editor, or Enter at the prompt):

```frothy
led.on:
wait: 200
led.off:
```

If nothing lights up, check [Boards](/boards/) to see how `$led_builtin` is wired on your board before going further.

## 3. Start a periodic timer

Create a top-level `delay` slot, a `tick` word, and a starter word that registers an `every` event:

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

The LED starts blinking every 400 ms, and the prompt comes right back.

## 4. Redefine `tick` while it's running

Don't stop the timer or reset the board. Just send a new `tick` that double-pulses the LED and prints uptime:

```frothy
tick is fn [
  led.toggle:
  wait: 40
  led.toggle:
  print.value: "ms", millis:
]
```

Because every top-level name routes through a stable slot, the running `every` timer picks up the new `tick` body on its next pass.

## 5. Inspect and save

Ask the board what it currently has loaded:

```frothy
see tick
words
events
```

Stop the timer with `cancel every 400`. If you want the blink to start automatically every time the board gets power, put it in `boot` and run `save`:

```frothy
boot is fn [ blink.start: ]
save
```

Whenever you want to wipe the saved overlay and go back to a clean base image, run `dangerous.wipe` at the prompt.
