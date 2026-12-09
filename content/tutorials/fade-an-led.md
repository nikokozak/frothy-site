---
title: "Fade an LED with PWM"
weight: 5
description: "Open a PWM handle, drive duty cycles from 0 to 10000, and wire up a live brightness slider."
---

PWM switches a pin rapidly so your eye averages it into brightness. Frothy's duty scale runs from `0` (off) to `10000` (full on).

## 1. Open a PWM channel

Open a 1 kHz channel on `$led_builtin` (or on an external LED pin if your board has no onboard LED):

```frothy
led is pwm.open: $led_builtin, 1000
pwm.write: led, 2500
pwm.write: led, 7500
```

On boards whose built-in LED is wired active-low, larger duty values look dimmer instead of brighter.

## 2. Wire up a live brightness slider

Bind a `level` variable and a periodic updater so you can sweep the brightness from **Controls** or from the prompt:

```frothy
level is 2000

apply-level is fn [
  pwm.write: led, clamp: level, 0, 10000
]

pwm.watch is fn [
  every 50 [ apply-level: ]
]

pwm.watch:
```

In the [browser editor](https://app.frothy.dev/editor), click **Tune** on `level is 2000` to drag the brightness with a slider; in a terminal, send `set level to 8000`.

## 3. Fade smoothly and close the handle

```frothy
cancel every 50

to fade.up with handle, step, delay [
  here duty is 0
  while duty <= 10000 [
    pwm.write: handle, duty
    wait: delay
    set duty to duty + step
  ]
]

fade.up: led, 200, 8
pwm.close: led
set led to nil
```

Because `led` holds a live hardware `Handle`, flash cannot carry it across a reboot. If you run `save` while it is still open, Frothy writes `nil` for `led` in flash and prints notice 100, so either close and clear `led` first or reopen the channel in `boot`.
