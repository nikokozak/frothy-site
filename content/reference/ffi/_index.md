---
title: "Libraries and Native C Words"
weight: 5
aliases:
  - /guide/12-ffi-and-c/
  - /guide/09-extending-with-ffi/
description: "Use Frothy libraries through frothy.toml, write pure Frothy libraries, and add native C words."
tags: [libraries, native, c, ffi]
guideTopic: true
---

Frothy extends through libraries. A library is a directory that contains `lib.fr` and an optional `lib.toml` manifest. A library can contain pure Frothy words or native words compiled into the firmware in C.

Add libraries under `[deps]` in `frothy.toml`:

```toml
name  = "stage-lights"
board = "esp32_devkit_v1"

[deps]
servo = { git = "https://github.com/nikokozak/frothy-servo", rev = "a2e4c5fbe31105fbb2098be974a7bf0dbe1de37a" }
blink = { path = "libs/blink" }
```

Run `frothy fetch` to fetch git dependencies and `frothy build` to compile them into the board firmware.

## First-Party Libraries

- **[frothy-servo](https://github.com/nikokozak/frothy-servo)** — Pure Frothy servo control over PWM.
- **[frothy-synth](https://github.com/nikokozak/frothy-synth)** — Native I2S audio synthesizer library for dual-core ESP32 boards (`esp32_devkit_v1`, `seeed_xiao_esp32s3`).
- **[stepper](https://github.com/nikokozak/frothy)** — Native stepper motor driver library (also available as a curated cloud build in the [browser flasher](https://app.frothy.dev/flash)).

## Handle Lifecycle Rule

Native words live in the firmware base image and resolve by name, so saved overlays never store raw C pointers. Open resources return a tagged `Handle` value. Handles cannot persist in flash; close them or reopen them inside `boot`. See [Persist the Recipe, Not the Handle](/reference/device/image-and-persistence/#persist-the-recipe-not-the-handle).

## Detailed Guides

- [Using libraries](/reference/ffi/using-libraries/) — `[deps]`, git pins, local path dependencies, `frothy fetch`, and `frothy build`.
- [Writing a pure-Frothy library](/reference/ffi/writing-a-pure-frothy-library/) — `lib.fr`, optional `lib.toml`, target gates, and publishing.
- [Native words](/reference/ffi/native-words/) — C signatures, tagged value conversion, and handle tables.
