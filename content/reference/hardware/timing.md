---
title: "Timing"
weight: 3
url: /reference/modules/timing/
aliases:
  - /reference/hardware/timing/
description: "Interruptible millisecond waits, uptime clocks, wrap-safe deltas, and when to reach for events or signal hardware instead."
icon: clock
tags: [timing, millis, micros]
---

The timing functions do two jobs: pause a short sequence (`wait`), or read how long the board has been up (`millis`, `micros`). If you want something to run periodically while the prompt stays open, use [Events](/reference/modules/events/) instead.

## Pausing with `wait`

```frothy
repeat 3 [
  led.on:
  wait: 75
  led.off:
  wait: 75
]
```

`wait:` takes a nonnegative millisecond count and returns `nil`. It sleeps in 1 ms steps and checks for Ctrl-C on every step, so a runaway `wait: 60000` is always interruptible. Registered event handlers don't run *during* `wait:`, because they stay queued until `wait:` finishes.

## Measuring elapsed time

```frothy
started is millis:
wait: 25
finished is millis:
elapsed is 0
set elapsed to finished - started
```

| Function | Result | 32-bit wrap period |
| --- | --- | --- |
| [`wait`](/reference/words/#wait) | `nil` | — |
| [`millis`](/reference/words/#millis) | `Int` | ~12.4 days |
| [`micros`](/reference/words/#micros) | `Int` | ~17.9 minutes |

Because Frothy integers are 31-bit signed values, both clocks wrap when they hit the 31-bit ceiling. Taking a short delta between two readings works fine; just don't treat `millis:` as a wall clock or expect `micros:` to stay monotonic for more than 17 minutes.

## Units and resolution

Durations are plain integers rather than a separate type, and the function dictates the unit: `wait:`, `every`, `after`, and `debounce` all take milliseconds, while anything finer puts the unit right in its name (`pulse.duration-ns`, `trace.delta-ns`).

1 millisecond is as fine as `wait:` goes. When you need sub-microsecond edge timing (for an ultrasonic pulse or an IR remote, for instance), use [Digital Signals](/reference/modules/signals/), which runs on dedicated peripheral hardware in 100-nanosecond steps.

## Picking the right timing tool

- **`wait:`** for a short, linear test sequence.
- **`every` / `after`** for periodic or delayed work while keeping the prompt live.
- **`trace.*` / `pulse.*`** when 100-nanosecond hardware timing actually matters.
