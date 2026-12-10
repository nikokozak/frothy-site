---
title: "Digital Signals"
weight: 12
url: /reference/modules/signals/
description: "Capture digital edges with trace.* and play back finite pulse trains with pulse.* at 100-nanosecond steps."
icon: activity
tags: [trace, pulse, timing, gpio]
---

When millisecond timers and cooperative events are too coarse (such as decoding an IR remote, timing an ultrasonic echo, or sending a strict one-wire waveform), use `trace.*` and `pulse.*`. Both run on dedicated ESP32 hardware with 100-nanosecond timing steps and live handles.

(Availability: `pulse.*` runs on ESP32 boards; `trace.*` runs on ESP32 boards except the XIAO ESP32C3. Neither is available on RP2040 yet.)

## Capturing edges (`trace.*`)

```frothy
capture is trace.open:
sda-channel is trace.watch: capture, $sda
scl-channel is trace.watch: capture, $scl

trace.arm: capture
trace.wait: capture, 1000
trace.dump: capture

trace.close: capture
set capture to nil
```

Only one trace capture can be open at a time. Attach 1 to 3 pins before arming, then call `trace.arm:`. Capture stops automatically when you call `trace.stop:`, when the 256-edge buffer fills up, or when the 1-second capture ceiling runs out.

### Trace functions

| Function | Result | What it does |
| --- | --- | --- |
| [`trace.open`](/reference/words/#trace-open) | `Handle` | Open the capture engine |
| [`trace.watch`](/reference/words/#trace-watch) | `Int` | Add a pin and return its channel index (`0..2`) |
| [`trace.arm`](/reference/words/#trace-arm) | `nil` | Clear previous edges and start capturing |
| [`trace.wait`](/reference/words/#trace-wait) | `Bool` | Wait interruptibly (up to 60,000 ms) for completion |
| [`trace.stop`](/reference/words/#trace-stop) | `nil` | Finish an armed capture early |
| [`trace.complete?`](/reference/words/#trace-complete) | `Bool` | True once the capture has finished |
| [`trace.count`](/reference/words/#trace-count) | `Int` | Number of edges recorded |
| [`trace.channel`](/reference/words/#trace-channel) | `Int` | Channel index (`0..2`) of edge `i` |
| [`trace.level`](/reference/words/#trace-level) | `Int` | Logic level (`0` or `1`) right after edge `i` |
| [`trace.delta-ns`](/reference/words/#trace-delta-ns) | `Int` | Nanoseconds since the previous edge |
| [`trace.dump`](/reference/words/#trace-dump) | `nil` | Print channels and captured edges to the console |
| [`trace.close`](/reference/words/#trace-close) | `nil` | Release the capture handle |

Wait until the capture is complete before reading edge arrays in code:

```frothy
when trace.complete?: capture [
  repeat (trace.count: capture) as i [
    print: (trace.channel: capture, i)
    print: ":"
    print: (trace.delta-ns: capture, i)
    print: "\n"
  ]
]
```

Edge `0`'s delta is measured from `trace.arm:`; every later delta is measured from the previous edge. If `trace.wait:` times out, it returns `false` without throwing away whatever edges already arrived, so you can call `trace.stop:` to finalize the capture and read those partial results.

## Playing a waveform (`pulse.*`)

```frothy
wave is pulse.open: 4, 0
pulse.add: wave, 1, 800
pulse.add: wave, 0, 450
pulse.add: wave, 1, 800

pulse.dump: wave
pulse.play: wave

pulse.close: wave
set wave to nil
```

Only one pulse output can be open at a time. Both the idle level and each segment level must be `0` or `1`. Durations are rounded to 100-nanosecond ticks, and `pulse.add:` returns the actual quantized duration in nanoseconds so you can see exactly what the hardware will emit.

### Pulse functions

| Function | Result | What it does |
| --- | --- | --- |
| [`pulse.open`](/reference/words/#pulse-open) | `Handle` | Open a pin with idle level `0` or `1` |
| [`pulse.add`](/reference/words/#pulse-add) | `Int` | Append a `(level, duration_ns)` span; returns quantized ns |
| [`pulse.clear`](/reference/words/#pulse-clear) | `nil` | Drop all spans while keeping the handle open |
| [`pulse.count`](/reference/words/#pulse-count) | `Int` | Number of spans queued |
| [`pulse.level`](/reference/words/#pulse-level) | `Int` | Level of span `i` |
| [`pulse.duration-ns`](/reference/words/#pulse-duration-ns) | `Int` | Quantized duration of span `i` |
| [`pulse.dump`](/reference/words/#pulse-dump) | `nil` | Print the waveform table |
| [`pulse.play`](/reference/words/#pulse-play) | `nil` | Transmit the waveform once and wait until finished |
| [`pulse.close`](/reference/words/#pulse-close) | `nil` | Return pin to idle and release the handle |

A waveform holds up to 256 spans and up to 1 second total. `pulse.play:` transmits once and is interruptible with Ctrl-C; wrap it in a loop if you want to repeat it. For continuous periodic square waves, use [PWM](/reference/modules/pwm/); for buttons and slow switches, use [Events](/reference/modules/events/).

Because `trace` and `pulse` handles are live hardware resources, close them or reopen them in `boot` before calling `save`.
