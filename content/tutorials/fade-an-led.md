---
title: "Fade an LED with PWM"
weight: 5
description: "Open an ESP32 PWM handle, drive duty cycles from 0 to 10000, and tune brightness live."
---

PWM switches a pin rapidly so the eye sees average brightness. Duty ranges from `0` (off) to `10000` (fully on).

## 1. Open A PWM Handle

Open a 1 kHz PWM channel on `$led_builtin` (or an external LED GPIO pin):

```frothy
led is pwm.open: $led_builtin, 1000
pwm.write: led, 2500
pwm.write: led, 7500
```

## 2. Tune Brightness With A Live Control

Bind a `level` slot and a periodic updater so you can adjust brightness with a slider in **Controls** or with `set` at the prompt:

```frothy
level is 2000

to apply-level [
  pwm.write: led, clamp: level, 0, 10000
]

to pwm.watch [
  every 50 [ apply-level: ]
]

pwm.watch:
```

In the [browser editor](https://app.frothy.dev/editor), select **Tune** on `level is 2000` and drag the slider. In a terminal, run `set level to 8000`.

## 3. Fade Smoothly And Close The Handle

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

Because `led` holds a live `Handle`, close it and set the slot to `nil` before `save`, or reopen the handle inside `boot`.
