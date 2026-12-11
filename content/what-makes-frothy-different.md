---
aliases:
  - /what-makes-froth-different/
title: "How Frothy Is Different"
description: "What Frothy is built for, where it stops, and the design choices behind it."
---

Most microcontroller work relies on an edit-compile-flash-reset loop, which works well once firmware is mostly settled but gets slow when you are still poking at a sensor or working out how a strange I2C chip behaves on a breadboard. Frothy runs a small compiler and interpreter on the microcontroller itself so you can send code over USB serial while the chip keeps running. Definitions take effect immediately, and redefining a function updates running callers in place without resetting RAM.

## A board that can explain itself

When you run `save`, the board writes your definitions to flash. If you unplug it and power it somewhere else, it reloads them on startup and runs `boot` if you defined one.

If you plug any serial terminal into that board months later, you can inspect what it is running directly instead of tracking down the original source folder. `words` lists everything installed, `status` reports the firmware and limits, `events` shows active timers and pin watchers, and `see` reconstructs the source of any function:

```repl
> see led.toggle              -- ask the board to show led.toggle
base source code              -- defined in the built-in library
to led.toggle [ gpio.toggle: $led_builtin ]  -- reconstructed body
ok                            -- command finished; prompt is open
```

## Where Frothy fits

- You are working interactively with a circuit, sensor, or control loop and want to change behavior while hardware state stays alive.
- You want live sliders, quick signal plots, or an AI agent staging candidate changes in RAM while you judge the physical behavior on the bench.
- You want deployed boards to keep their own program and report what is running when someone plugs in over serial later.

## Where another tool is the better call

- You need floating-point math, SPI, UDP, MQTT, or HTTPS.
- You need an existing C++ driver library for a complex display, camera, or specialized chip.
- Your program needs dynamic memory allocation or large symbol tables (an ESP32 holds 256 user names and an RP2040 holds 192; [Limits](/limits/) has the rest of the caps).
- You need a remote prompt over Wi-Fi or Bluetooth, or authentication on the serial prompt.
- Your board is not one of the seven [supported boards](/boards/).

If you are used to sketches built around `setup()` and `loop()`, [Coming from Arduino](/coming-from-arduino/) maps those patterns onto Frothy.

## Design choices

- **Dynamic lookup for top-level names.** Calls look up top-level names at runtime rather than baking in fixed addresses, so redefining `tick` updates an already-running timer on its next pass without re-registering it.
- **No closures or captured locals.** A function reads its own parameters, its own locals, and top-level names. Because an event body cannot hold references to locals from the function that registered it, handlers stay valid after setup returns.
- **Fixed memory tables.** Every table has a fixed size set for the board so there are no garbage-collector pauses; when a table fills up, the board stops the form with error 4 and names the table that hit its limit.
- **Flash writes belong to the prompt.** Because saving replaces the image running code executes from, `save`, `restore`, and `dangerous.wipe` refuse to run inside a function or event. That also keeps an agent talking to the board from committing anything to flash on its own.
- **Safe boot on ESP32.** For 600 ms after reset, tapping **BOOT** or pressing Ctrl-C skips the saved program so a bad `boot` loop cannot lock you out. On RP2040, pressing Ctrl-C interrupts a runaway `boot`.
- **Plain serial first.** The browser editor, the CLI, the VS Code extension, and any ordinary terminal emulator all talk to the same `115200 8N1` prompt.

## Footprint and codebase

The core runtime in [github.com/nikokozak/frothy](https://github.com/nikokozak/frothy) (`src/`) is about 32,000 lines of C across 25 `.c` files and 24 `.h` files with no external C runtime dependencies beyond standard headers and the target board SDK. If you want to read the kernel end to end, follow `src/tagged.h`, `src/slot.h`, `src/parse.c`, `src/compile.c`, `src/vm.c`, `src/repl.c`, and `src/persist.c`.

Measured prebuilt firmware sizes (which include the target SDK and radio stacks where enabled):

- `seeed_xiao_rp2040` (radio-free): 430 KB UF2
- `arduino_nano_rp2040_connect` (Wi-Fi + BLE via NINA): 591 KB UF2
- ESP32 targets with ESP-IDF Wi-Fi and BLE (`esp32_devkit_v1`, `nodemcu_esp32s`, `seeed_xiao_esp32s3`, `seeed_xiao_esp32c3`, `seeed_xiao_esp32c6`): 1.3 to 1.6 MB app binary

Because all runtime tables are statically sized at compile time, you can check exact live memory and heap headroom on any board with `mem` (see [Limits](/limits/) for per-board table sizes).
