---
title: "Read a Button"
weight: 3
description: "Read a digital input pin, invert an active-low switch cleanly, and detect individual presses."
---

Driving an LED checks output; reading a button checks input. A switch is the easiest input to start with because it only has two states.

On ESP32 boards, `$boot_button` points to the onboard BOOT button, which is wired active-low: released reads `1`, pressed reads `0`. (RP2040 boards don't have `$boot_button`; wire a tactile switch between a GPIO pin and `GND`, use mode `2` for the internal pull-up, and pass that pin number instead.)

## Read the button

```frothy
gpio.mode: $boot_button, 0
gpio.read: $boot_button
```

Hold the button down and run `gpio.read: $boot_button` again. You should see it flip from `1` to `0`.

Hiding that active-low polarity behind a predicate keeps the rest of the code readable:

```frothy
boot.pressed? is fn [
  (gpio.read: $boot_button) = 0
]
```

## Mirror the button onto the LED

```frothy
button.frame is fn [
  if boot.pressed?: [
    led.on:
  ] else [
    led.off:
  ]
]

repeat 300 [
  button.frame:
  wait: 20
]
```

Hold and release the button for six seconds — the LED tracks your finger directly.

## Catch one press at a time

If you want each press to toggle the LED once instead of flickering every 20 ms while you hold it down, compare the current reading against the previous one:

```frothy
button.prev is false
button.led is false

button.fell? is fn [
  here now is boot.pressed?:
  here hit is now and (not button.prev)
  set button.prev to now
  hit
]

button.toggle-frame is fn [
  when button.fell?: [
    set button.led to not button.led
    if button.led [ led.on: ] else [ led.off: ]
  ]
]

repeat 1000 [
  button.toggle-frame:
  wait: 20
]
```

When you're ready to drop the polling loop completely and let the prompt stay open, [Events](/reference/modules/events/) shows how to wire the same button up with `on $boot_button falling debounce 25 [ led.toggle: ]`.
