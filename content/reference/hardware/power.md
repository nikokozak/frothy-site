---
title: "Power"
weight: 11
url: /reference/modules/power/
description: "Reset wedged loops with the hardware watchdog, or drop into deep sleep with timed or GPIO wake."
icon: battery-charging
tags: [power, watchdog, sleep]
---

These functions handle two separate jobs on ESP32 boards: resetting a board automatically if your loop hangs (`watchdog.*`), and shutting down almost everything to save battery between readings (`sleep.*`).

(Neither module is available on RP2040 yet.)

## Hardware watchdog

```frothy
watchdog.arm: 5000

forever [
  -- do one bounded chunk of real work
  watchdog.feed:
  wait: 1000
]
```

| Function | Result | What it does |
| --- | --- | --- |
| [`watchdog.arm`](/reference/words/#watchdog-arm) | `nil` | Arm or re-arm the watchdog (`1000..60000` ms) |
| [`watchdog.feed`](/reference/words/#watchdog-feed) | `nil` | Reset the watchdog countdown |
| [`sleep.wake-on-gpio`](/reference/words/#sleep-wake-on-gpio) | `nil` | Arm an ext0 wake pin and level (`0` or `1`) for the next sleep |
| [`sleep.deep`](/reference/words/#sleep-deep) | `nil` | Enter deep sleep for `ms`; cold-boots on wake |

Calling `watchdog.feed:` before `watchdog.arm:` raises an error. Re-arming replaces the timeout and immediately resets the countdown. Only feed the watchdog *after* real work finishes, because feeding it blindly inside a timer while your main sensor or network task is wedged defeats the point.

## Deep sleep

```frothy
sleep.deep: 60000
```

`sleep.deep:` takes a nonnegative millisecond count and cuts power to the CPU and RAM so the board draws microamps instead of tens of milliamps. On real hardware, the call doesn't return: when the timer runs out, the chip cold-boots, restores your saved program from flash, and runs `boot`. Save anything worth keeping before calling `sleep.deep:`.

## Waking from a GPIO pin

Configure a wake pin right before sleeping:

```frothy
sleep.wake-on-gpio: $boot_button, 0
sleep.deep: 3600000
```

The pin has to support the chip's ext0 deep-sleep wake path, and `level` is `0` or `1`. This setting only applies to the next `sleep.deep:` call rather than saving as an event binding, so if you want pin wake on every cycle, call `sleep.wake-on-gpio:` inside `boot` before sleeping again. When both a wake pin and a duration are set, whichever triggers first wakes the board.

Remember that deep sleep wipes RAM and tears down every open handle. Reopen I2C, PWM, or Wi-Fi in `boot`, and make sure a button or sensor stuck at the wake level doesn't trap the board in an instant sleep/wake loop.
