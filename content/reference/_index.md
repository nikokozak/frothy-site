---
title: "Reference"
weight: 2
description: "Function catalog, error codes, hardware module references, supported boards, table limits, and CLI/editor references."
---

Jump straight here when you already know what you're doing and just need an exact signature, error number, pin constant, or table limit.

## Catalogs

- [Function Catalog](/reference/words/): searchable list of all 200+ language forms, commands, constants, and module functions (also available as JSON at [/reference/words/index.json](/reference/words/index.json)).
- [Error and Notice Codes](/errors/): every status code (`0`–`27`) and notice code (`100`+), with stable anchors and what to do when you hit one.

## Hardware and limits

- [Hardware Modules](/reference/modules/): per-peripheral guides for GPIO, ADC, timing, events, math, Text/Bytes/PAD, I2C, UART, PWM, signals, console routing, Wi-Fi, BLE, and power.
- [Boards](/boards/): the seven official ESP32 and RP2040 targets, USB chips, radio support, and what isn't supported.
- [Limits](/limits/): fixed table sizes, pending code budget, the 511-byte line cap, and Bytes/Text lifetimes.

## Host tools and AI endpoints

- [CLI](/reference/toolchain/cli/): every `frothy` command and NDJSON session record format.
- [Editor](/reference/toolchain/editor/): browser editor features (Plot, Controls, Try A/B, Agent pairing) and VS Code shortcuts.
- [Project and Build](/reference/toolchain/project-and-build/): `frothy.toml`, `include`, and `[deps]`.
- [Agent and MCP Guide](/agent-guide/): language contract for AI models, MCP tools, and [/llms.txt](/llms.txt) / [/llms-full.txt](/llms-full.txt).
