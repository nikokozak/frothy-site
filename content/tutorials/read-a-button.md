---
title: "Read a Button"
weight: 3
description: "Read a digital input pin, invert an active-low switch cleanly, and detect individual presses."
---

A switch is a straightforward first input because it only has two states. On ESP32 boards, `$boot_button` points to the onboard BOOT button, which is wired active-low so released reads `1` and pressed reads `0`. Because RP2040 boards do not have `$boot_button`, wire a tactile switch between a GPIO pin and `GND`, configure that pin with mode `2` for its internal pull-up, and pass that pin number in place of `$boot_button`.

## Read the button

```frothy
gpio.mode: $boot_button, 0
gpio.read: $boot_button
```

If you hold the button down and run `gpio.read: $boot_button` again, the reading changes from `1` to `0`.

Wrapping that active-low polarity in a small helper keeps the rest of the code easier to read:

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

While the loop runs for six seconds, the LED follows the button state directly.

## Catch one press at a time

If you want each press to toggle the LED once instead of repeating every 20 ms while the button stays down, compare the current reading against the previous one:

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

When you want to replace the polling loop so the prompt stays open, [Events](/reference/modules/events/) shows how to attach the same button with `on $boot_button falling debounce 25 [ led.toggle: ]`.
