---
title: "Project and Build"
weight: 2
description: "Using frothy.toml, frothy init, library dependencies, and custom firmware builds."
aliases:
  - /reference/project-and-build/
  - /reference/build-options/
icon: boxes
tags: [frothy.toml, build, flash]
---

You don't need a project directory on day one — a serial prompt and a single `.fr` file go a long way. `frothy.toml` matters once you want pinned library dependencies, repeatable firmware builds, or native C extensions.

## Project layout

Create a folder and initialize it:

```sh
mkdir my-sketch
cd my-sketch
frothy init
```

That gives you:

```text
frothy.toml
main.fr
.gitignore
libs/
```

A minimal `frothy.toml`:

```toml
name = "blink"
board = "esp32_devkit_v1"
```

Supported board identifiers:

- `esp32_devkit_v1`
- `nodemcu_esp32s`
- `seeed_xiao_esp32c3`
- `seeed_xiao_esp32c6`
- `seeed_xiao_esp32s3`
- `seeed_xiao_rp2040`
- `arduino_nano_rp2040_connect`

## Building and flashing

```sh
frothy build
frothy flash esp32_devkit_v1 --port /dev/cu.usbserial-0001
```

You only need to rebuild and re-flash when you change firmware or native C libraries. For normal Frothy edits, leave the firmware alone and just send `.fr` code over serial.

## Dependencies (`[deps]`)

```toml
name = "stage-lights"
board = "esp32_devkit_v1"

[deps]
servo = { git = "https://github.com/nikokozak/frothy-servo", rev = "a2e4c5fbe31105fbb2098be974a7bf0dbe1de37a" }
blink = { path = "libs/blink" }
```

Each entry under `[deps]` is either a `git` repo (pinned to a commit SHA via `rev` or a branch via `branch`) or a local `path` relative to the project folder. `frothy build` resolves dependencies, fetches git checkouts, and compiles them into the firmware; `frothy fetch` downloads git repos without running a build.

## Native C extensions

Libraries that include C code declare `[extension]` and `[[natives]]` inside their `lib.toml`:

```toml
name = "neopixel"
version = "0.1.0"
boards = ["esp32_devkit_v1"]

[extension]
sources = ["native/neopixel.c"]

[[natives]]
name = "neopixel.show"
arity = 1
c_function = "fr_lib_neopixel_show"
```

There is no dynamic plugin loader on the microcontroller: `frothy build` compiles those `.c` files directly into the firmware image and generates a native-word table so Frothy code can call them like any built-in word.

Everything generated during a build goes under `.frothy/build/...`. Don't edit files in there by hand — they get regenerated on the next build.
