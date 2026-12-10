---
title: "Libraries and Native C Functions"
weight: 5
aliases:
  - /guide/12-ffi-and-c/
  - /guide/09-extending-with-ffi/
description: "Add libraries in frothy.toml, write pure-Frothy libraries, or expose C code as native Frothy functions."
tags: [libraries, native, c, ffi]
guideTopic: true
---

A Frothy library is just a folder containing `lib.fr` and an optional `lib.toml` manifest. It can be pure Frothy functions, or it can bring in C files that compile straight into the firmware as native functions.

Pull libraries into a project via `[deps]` in `frothy.toml`:

```toml
name  = "stage-lights"
board = "esp32_devkit_v1"

[deps]
servo = { git = "https://github.com/nikokozak/frothy-servo", rev = "a2e4c5fbe31105fbb2098be974a7bf0dbe1de37a" }
blink = { path = "libs/blink" }
```

Run `frothy fetch` to pull git dependencies and `frothy build` to compile them into the firmware.

## First-party libraries

- **[frothy-servo](https://github.com/nikokozak/frothy-servo):** Pure-Frothy RC servo helpers over PWM.
- **[frothy-synth](https://github.com/nikokozak/frothy-synth):** Native I2S audio synthesizer for dual-core ESP32 boards (`esp32_devkit_v1`, `seeed_xiao_esp32s3`).
- **[stepper](https://github.com/nikokozak/frothy):** Native stepper-motor driver (also available as a prebuilt firmware option inside the [browser flasher](https://app.frothy.dev/flash)).

## Handles and persistence

Native functions are built into the firmware and resolved by name, so saved programs never store raw C pointers. If a library hands back an open hardware `Handle`, flash can't preserve it across reboots, so close it cleanly or reopen it in `boot`. See [Persist the recipe, not the handle](/reference/device/image-and-persistence/#persist-the-recipe-not-the-handle).

## Guides

- [Using libraries](/reference/ffi/using-libraries/): `[deps]`, git pins, local paths, `frothy fetch`, and `frothy build`.
- [Writing a pure-Frothy library](/reference/ffi/writing-a-pure-frothy-library/): `lib.fr`, `lib.toml`, board filters, and publishing.
- [Native functions](/reference/ffi/native-words/): the C ABI, tagged value helpers, generated build files, and handle rules.
