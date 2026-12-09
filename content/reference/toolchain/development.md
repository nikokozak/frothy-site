---
title: "Developer Setup"
weight: 4
description: "Clone Frothy from source, build the CLI, install ESP-IDF, and build firmware or VS Code packages locally."
icon: code-2
tags: [development, build, esp-idf]
---

You only need this page if you're hacking on the Frothy runtime, adding a native C library, or building firmware yourself. If you just want to run Frothy on a board, use the [browser flasher](https://app.frothy.dev/flash) or Homebrew instead of building from source.

## Requirements

- macOS or Linux (Windows isn't a supported local CLI build target yet)
- Go 1.22 or newer
- `git`, `make`, and a C compiler
- A supported ESP32 or RP2040 board over USB

## Build the CLI

```sh
git clone https://github.com/nikokozak/frothy
cd frothy
make cli
frothy --help
```

`make cli` prints the directory where it put `frothy` if that folder isn't already on your `PATH`.

## Install ESP-IDF

ESP32 firmware builds use Espressif's ESP-IDF, installed once under `~/.froth/`:

```sh
frothy bootstrap
frothy doctor
```

Only pass `--force` to `frothy bootstrap` if you want to wipe and reinstall the local ESP-IDF checkout.

## Build and flash from your checkout

With one supported board plugged in:

```sh
frothy flash esp32_devkit_v1
frothy connect
```

If multiple serial ports are attached, specify the port explicitly:

```sh
frothy flash esp32_devkit_v1 --port /dev/cu.usbserial-0001
```

To rebuild the full multi-board release bundle consumed by the browser flasher (reading each board manifest and its ESP-IDF partition offsets):

```sh
tools/build-flasher-bundle.sh ../app/priv/static/firmware
```

## Quick project test

```sh
mkdir my-sketch
cd my-sketch
frothy init
frothy send main.fr
```

## Building the VS Code extension locally

Normal users should install **Frothy** straight from the VS Code Marketplace. To test local changes to the extension instead (swapping `VERSION` for whatever filename `make vsix` prints):

```sh
make vsix
code --install-extension editors/vscode/frothy-VERSION.vsix
```

Point `frothy.binaryPath` in VS Code settings at your locally built `frothy` binary if it isn't first on `PATH`. See [Editor](/reference/toolchain/editor/) for shortcuts and commands.
