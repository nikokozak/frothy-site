---
title: "4. Bench Tools and Files"
weight: 4
aliases:
  - /tutorials/read-a-sensor/
description: "Stream live signals to Plot, drag integer sliders in Controls, swap in a real sensor on $a0, and move into .fr files with frothy send."
---

Once a program grows past a few lines, typing one expression at a time into a terminal stops being convenient. This chapter covers the browser editor's live bench tools (**Plot**, **Controls**, **Pin**, and **Browse Words**) and how to organize code into `.fr` files sent from the editor or `frothy send`.

## Start a live signal loop

The example below works on every supported board with zero extra wiring, because `source` generates a stepped sawtooth-and-accent wave in software. If you have a potentiometer or 3.3 V analog sensor wired to `$a0` (never feed 5 V into any pin), you will swap it in one step below.

```frothy
gain is 24
threshold is 50
step is 0

source is fn [
  (step & 15) * 6 + ((step & 1) * gain)
]

sample is fn [
  here v is clamp: (source:), 0, 100
  print.value: "signal", v
  if v > threshold [ led.on: ] else [ led.off: ]
  set step to (step + 1) & 31
]

watch is fn [ every 100 [ sample: ] ]
watch:
```

Send the full snippet with **Run File** (`Cmd/Ctrl+Shift+Enter`) or `frothy send` (or run each definition block from its opening line with **Run Line**). If your board has no onboard LED (`NodeMCU ESP-32S` or `XIAO ESP32C3`), omit the `if v > threshold ...` line or print a second trace (`print.value: "high", if v > threshold [ 100 ] else [ 0 ]`) so **Plot** draws both the signal and the threshold state together.

Because `print.value:` writes `signal:<int>\n` directly to serial without creating `Text` or `Bytes` objects, the timer can run indefinitely without filling memory.

## Graph it in Plot and tune it in Controls

In the [browser editor](https://app.frothy.dev/editor):

1. Open **Plot** beside **Output** (or click the **Plot** button next to the `print.value:` line). It picks up the `signal` label automatically and charts live samples with min, max, mean, and **Hold** / **Resume**.
2. Click **Tune** on `gain is 24` and on `threshold is 50` (or open **Controls** beside **Plot**). Dragging either slider sends `set gain to <int>` or `set threshold to <int>` quietly into RAM while the timer stays running and `step` keeps counting.
3. Click **Write to code** on a control card once you like a value to bake that integer back into your `.fr` source.
4. Click **Browse Words** in the editor toolbar whenever you want to inspect what currently lives on the board (it queries `words` and `see` directly off the chip).

From a terminal, you get the same live tuning by sending `set` lines directly at the prompt:

```repl
! signal:30                   -- async stream from every 100
! signal:12
> set gain to 48              -- doubles the odd-step spikes live
ok
! signal:66                   -- next tick reflects the new gain
```

## Swap in a real analog sensor live

If you have a potentiometer or 3.3 V sensor breakout connected to `3V3`, `GND`, and `$a0`, you do not need to change `sample` or stop `watch`. Send a one-line replacement for `source` using the built-in `adc.percent:` helper (which scales raw 12-bit `adc.read:` counts from `0..4095` into `0..100`):

```frothy
source is fn [ adc.percent: $a0 ]
```

Turn the knob or cover the sensor and **Plot** immediately graphs the live hardware pin while your `threshold` slider moves the LED trigger point in real time. (An unconnected analog pin floats randomly, so only switch to `$a0` when a sensor or voltage divider is actually wired.)

## Move from the prompt into `.fr` files

A `.fr` file holds the exact same top-level definitions and expressions you type at the prompt. Split reusable helpers into their own file and pull them in with `include`:

`signal.fr`:

```frothy
gain is 24
threshold is 50
step is 0

source is fn [
  (step & 15) * 6 + ((step & 1) * gain)
]
```

`main.fr`:

```frothy
include "signal.fr"

sample is fn [
  here v is clamp: (source:), 0, 100
  print.value: "signal", v
  if v > threshold [ led.on: ] else [ led.off: ]
  set step to (step + 1) & 31
]

watch is fn [ every 100 [ sample: ] ]
watch:
```

`include` runs on your computer inside the browser editor (**Run File**) or the `frothy` CLI before anything reaches the chip. To send `main.fr` from a terminal:

```sh
frothy send main.fr --dry-run
frothy send main.fr
```

`frothy send` packs each multiline definition onto one wire line, checks every line against the 511-byte limit before sending the first byte, and waits for the board's prompt after every form. That matters especially on USB Serial/JTAG boards (`XIAO ESP32C3`, `ESP32C6`, and `ESP32S3`), which have no hardware flow control and can drop characters if you paste a large file straight into `frothy connect`.

Stop the timer with `cancel every 100` before starting Chapter 5. For full editor shortcuts, VS Code setup, and `frothy.toml` projects, see [Editor](/reference/toolchain/editor/) and [CLI](/reference/toolchain/cli/).
