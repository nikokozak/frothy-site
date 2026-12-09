---
title: "Manual"
weight: 1
aliases:
  - /manual/
  - /guide/concepts/
  - /guide/11-where-to-go-next/
  - /guide/10-where-to-go-next/
description: "The Frothy manual: language rules, image persistence, prompt recovery, hardware modules, toolchain, and libraries."
---

The manual is laid out in one pass without repeating the same material across tutorials and guides. Read the language page once to get the whole model in your head, then jump to whichever hardware module or tool you need.

## Core manual

1. [Get Started](/start/): flash a board, open a serial prompt, and redefine a running timer in a few minutes.
2. [The Frothy Language](/reference/language/): the complete syntax and runtime model on one page (integers, bitwise operators, words, live redefinition, control flow, events, records, cells, buffers, and files).
3. [Image and Persistence](/reference/device/image-and-persistence/): built-in words vs. your saved program, atomic A/B `save`, `restore`, `dangerous.wipe`, `boot`, and why handles don't persist.
4. [Prompt, Errors, and Recovery](/reference/device/interactive-profile/): error carets, notices vs. errors, `attempt`/`rescue`, Ctrl-C interrupts, and ESP32 safe boot.
5. [How Frothy Is Different](/what-makes-frothy-different/): where Frothy makes sense, where it doesn't, and why the runtime works the way it does.

## Hardware, tools, and extensions

- [Hardware Modules](/reference/modules/): board constants, GPIO, ADC, timing, events, math, Text/Bytes/PAD, I2C, UART, PWM, pulse/trace signals, console routing, Wi-Fi/HTTP/TCP, BLE, and power.
- [Toolchain](/reference/toolchain/): the browser editor (Run Line, Plot, Controls, Try A/B, Agent pairing), VS Code extension, `frothy` CLI, and `frothy.toml` builds.
- [Libraries and Native C Words](/reference/ffi/): pure-Frothy libraries, C extensions, and first-party libraries (`frothy-servo`, `frothy-synth`, `stepper`).
- [Agent and MCP Guide](/agent-guide/): syntax rules for AI models, `/llms.txt`, and live human-agent pairing via `frothy-agent.mjs`.
- [Coming from Arduino](/coming-from-arduino/): side-by-side mapping from sketches to Frothy words.
- [Porting to a New Target](/reference/porting/): implementing `src/platform.h`, board definitions, and profiles for a new chip.
