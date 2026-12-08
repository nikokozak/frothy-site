---
title: "Read a Sensor and Plot"
weight: 4
description: "Sample an analog pin with adc.read, stream values to Plot with print.value, and move a threshold live."
---

Analog inputs read a 0–3.3 V signal on `$a0` as a raw integer from `0` to `4095`. Wire a potentiometer or any 3.3 V sensor breakout across `3V3`, `GND`, and `$a0`. Never feed 5 V into a pin on these boards.

## 1. Take one raw reading

```frothy
adc.read: $a0
```

Turn the knob (or cover the sensor) and run it again to make sure the number actually moves. An unconnected ADC pin just floats around randomly.

## 2. Stream to Plot and tune a threshold live

Create a top-level `threshold` slot and a periodic sampler:

```frothy
threshold is 50

sensor.percent is fn [
  (adc.read: $a0) * 100 / 4095
]

sensor.tick is fn [
  here pct is sensor.percent:
  print.value: "sensor", pct
  if pct > threshold [
    led.on:
  ] else [
    led.off:
  ]
]

sensor.start is fn [
  every 100 [ sensor.tick: ]
]

sensor.start:
```

- In the [browser editor](https://app.frothy.dev/editor), open **Plot** beside **Output** to see `sensor` draw in real time.
- Click **Tune** on `threshold is 50` to drag the trigger point while watching both the LED and the plot react immediately.
- From a terminal, send `set threshold to 70` without stopping the timer.

When you're done, stop the sampler with `cancel every 100`.
