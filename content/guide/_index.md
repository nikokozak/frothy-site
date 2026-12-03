---
title: "Manual"
weight: 1
aliases:
  - /manual/
  - /guide/concepts/
  - /guide/11-where-to-go-next/
  - /guide/10-where-to-go-next/
description: "The unified Frothy manual: language semantics, live image persistence, prompt recovery, hardware modules, toolchain, and extensions."
---

This manual organizes Frothy into one non-overlapping reading sequence. Start with the language chapter, then open the chapters that match your hardware or workflow.

## Core Manual

1. **[Get Started](/start/)** — Flash a board, connect over USB serial, and redefine a live event in five minutes.
2. **[The Frothy Language](/reference/language/)** — The complete syntax and value model on one page: integers, checked bitwise operators, words, stable slots, blocks, events, records, cells, buffers, and files.
3. **[Image and Persistence](/reference/device/image-and-persistence/)** — Base image versus user overlay, atomic A/B `save`, `restore`, `dangerous.wipe`, `boot`, and handling volatile hardware handles.
4. **[Prompt, Errors, and Recovery](/reference/device/interactive-profile/)** — Caret diagnostics, notices versus errors, `attempt` and `rescue`, Ctrl-C interrupts, and ESP32 600 ms safe boot.
5. **[Design and Tradeoffs](/what-makes-frothy-different/)** — When Frothy fits your project, when another tool fits better, and the core runtime laws.

## Hardware, Tooling, And Extensions

- **[Hardware Modules](/reference/modules/)** — Board constants, GPIO, ADC, timing, events, math, Text/Bytes/PAD, I2C, UART, PWM, pulse/trace signals, console routing, Wi-Fi/HTTP/TCP, BLE, and power.
- **[Toolchain and Editor](/reference/toolchain/)** — Browser editor (Run Line, Plot, Controls, Try A/B, Agent pairing), VS Code extension, `frothy` CLI, and `frothy.toml` project builds.
- **[Libraries and Native C Words](/reference/ffi/)** — Pure Frothy libraries, C extensions, and first-party libraries (`frothy-servo`, `frothy-synth`, `stepper`).
- **[Agent and MCP Guide](/agent-guide/)** — Language rules for AI models, `/llms.txt`, and live human-agent pairing over `frothy-agent.mjs`.
- **[Coming from Arduino](/coming-from-arduino/)** — Side-by-side translation of pins, loops, timing, and supported boards.
- **[Porting to New Boards](/reference/porting/)** — Adding board manifests, profiles, and target glue.
