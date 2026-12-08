---
aliases:
  - /what-makes-froth-different/
title: "How Frothy Is Different"
description: "What Frothy is built for, where it stops, and the design choices behind it."
---

Most microcontroller work runs through the same loop: edit a file on a laptop, wait for a cross-compiler, reset the chip, flash the whole binary, and hope the serial monitor comes back before the bug happens. That loop is fine once a program is mostly done, and miserable when you are still poking at a sensor, tuning a filter, or figuring out how a strange I2C part actually behaves on a breadboard.

Frothy puts a small parser, bytecode compiler, and symbol table on the microcontroller itself. You talk to the board over a plain USB serial line while it runs. Definitions take effect immediately, calls run immediately, and redefining a word swaps the behavior in place without rebuilding firmware or resetting the chip.

## A board that can explain itself

Running `save` writes your overlay to flash. Power the board off, plug it into a wall adapter somewhere else, and it loads your definitions back and runs `boot` if you defined one. It doesn't need the laptop that programmed it.

Months later, if you plug any serial terminal into that same board, you don't have to dig up the original source folder to figure out what is running on it. `words` lists what is installed, `status` reports the firmware and limits, `events` shows active timers and pin watchers, and `see` reconstructs the source of any word:

```text
see led.toggle
base source code
to led.toggle [ gpio.toggle: $led_builtin ]
```

## Where Frothy fits

- You are exploring a circuit, sensor, actuator, or control loop interactively and want to change behavior while hardware state stays live.
- You want live sliders, quick signal plots, or an AI agent proposing code candidates in RAM while you judge the physical output on the bench.
- You want deployed boards to keep their own program and tell you what they are running when you plug back in over serial.

## Where another tool is the better call

- You need floating-point math, SPI, UDP, MQTT, or HTTPS. Frothy doesn't have them.
- You need an existing driver library for a complex display, camera, or specialized chip.
- Your program needs dynamic allocation or large tables. An ESP32 holds 256 user names and an RP2040 holds 192; [Limits](/limits/) has the rest of the caps.
- You need a remote prompt over Wi-Fi or Bluetooth, or authentication on the prompt. The serial line is trusted local access.
- Your board isn't one of the seven [supported boards](/boards/).

If you are used to sketches with `setup()` and `loop()`, [Coming from Arduino](/coming-from-arduino/) maps those habits onto Frothy.

## Design choices

- **Stable slots for top-level names.** Every top-level name maps to a fixed slot instead of a direct address. When you redefine `tick`, an already-running timer calls the new version on its next pass without being re-registered.
- **No closures or captured locals.** A word sees its own parameters, its own locals, and top-level names. An event body can't reach into the locals of the word that registered it, so handlers stay valid long after setup returns.
- **Fixed tables everywhere.** Every table has a hard size set by the board profile. There is no garbage collector hiding pauses in the background; when a table fills up, the board stops the form with error 4 and tells you which table hit its limit.
- **Flash writes belong to the prompt.** `save`, `restore`, and `dangerous.wipe` refuse to run inside a word or event. A running program can't swap out the image it is executing from, and an agent talking to the board can't commit anything to flash behind your back.
- **Safe boot on ESP32.** For 600 ms after reset, tapping **BOOT** or pressing Ctrl-C skips the saved program so a bad `boot` loop can't lock you out. On RP2040, pressing Ctrl-C interrupts a runaway `boot`.
- **Plain serial first.** Everything — the browser editor, the CLI, the VS Code extension, and any bare terminal emulator — talks to the same `115200 8N1` prompt. There is no hidden binary protocol locked to one editor.
