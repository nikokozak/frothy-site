---
title: "Read a Sensor and Plot"
weight: 4
description: "Sample an analog pin with adc.read, stream values to Plot with print.value, and tune a threshold live."
---

Analog input reads a voltage on `$a0` as an integer from `0` to `4095`. Wire a potentiometer or 3.3 V sensor breakout to `$a0`, `3V3`, and `GND`. Do not connect a 5 V signal to any pin.

## 1. Read One Raw Sample

```frothy
adc.read: $a0
```

Turn the potentiometer and run the line again to confirm that the reading moves.

## 2. Stream Samples To Plot And Tune A Threshold

Define a top-level `threshold` slot and a periodic sampler word:

```frothy
threshold is 50

to sensor.percent [
  (adc.read: $a0) * 100 / 4095
]

to sensor.tick [
  here pct is sensor.percent:
  print.value: "sensor", pct
  if pct > threshold [
    led.on:
  ] else [
    led.off:
  ]
]

to sensor.start [
  every 100 [ sensor.tick: ]
]

sensor.start:
```

- In the [browser editor](https://app.frothy.dev/editor), open **Plot** beside **Output** to chart `sensor` in real time.
- Select **Tune** on `threshold is 50` to drag the trigger point while watching the LED and the plot react immediately.
- In a terminal, send `set threshold to 70` while `sensor.tick` continues to run.

Stop the sampler with `cancel every 100`.
