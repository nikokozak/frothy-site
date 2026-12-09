---
title: "Read a Sensor and Plot"
weight: 4
description: "Sample an analog pin with adc.read, stream values to Plot with print.value, and move a threshold live."
---

Analog inputs read a 0-3.3 V signal on `$a0` as a raw integer from `0` to `4095`. Wire a potentiometer or any 3.3 V sensor breakout to `3V3`, `GND`, and `$a0`, keeping signals at or below 3.3 V because higher voltages can damage the pin.

## 1. Take one raw reading

```frothy
adc.read: $a0
```

Turn the knob (or cover the sensor) and run the read again to confirm the reading actually moves, because an unconnected ADC pin floats randomly.

## 2. Stream to Plot and tune a threshold live

Define a `threshold` variable and a periodic sampler:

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

- In the [browser editor](https://app.frothy.dev/editor), open **Plot** beside **Output** to graph `sensor` in real time.
- Click **Tune** on `threshold is 50` if you want a slider that moves the trigger point while watching both the LED and the plot react.
- In a terminal, send `set threshold to 70` to update the threshold while the timer keeps running.

When you are done, stop the sampler with `cancel every 100`.
