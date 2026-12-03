---
title: "Get Started"
url: /start/
aliases:
  - /install/
  - /guide/00-installation/
  - /guide/02-getting-started/
description: "Flash Frothy onto an ESP32 or RP2040 board, connect over USB serial, and redefine a running word in five minutes."
---

You can start Frothy in two ways: from a desktop browser with no local install, or from a terminal with the `frothy` CLI. Both paths talk to the same USB serial prompt on the board.

## What You Need

- One of the seven [supported boards](/boards/) and a USB cable that carries data.
- For the browser path: desktop Chrome, Edge, or Opera on macOS, Linux, or Windows. Safari and Firefox do not support Web Serial.
- For the terminal path: macOS or Linux with Homebrew, or a local build from [Developer Setup](/reference/toolchain/development/).

## Step 1. Flash The Board

### Track A: Browser (No Local Install)

1. Plug your board into a USB port.
2. Open the [Frothy browser flasher](https://app.frothy.dev/flash).
3. Select your board and select **Flash Frothy**.
4. Choose your board in the browser serial picker and wait until the board resets.
5. Select **Check Frothy** to confirm that the board answers.

For an RP2040 board, select **Download Frothy UF2** and copy the file to the `RPI-RP2` drive. [Boards](/boards/#rp2040-boards) lists the button sequence for BOOTSEL mode.

### Track B: Terminal (CLI)

Homebrew installs the `frothy` CLI, `esptool`, and the official firmware release:

```sh
brew install nikokozak/frothy/frothy
frothy doctor
frothy flash esp32_devkit_v1
```

Replace `esp32_devkit_v1` with your board identifier from [Boards](/boards/). If more than one serial device is attached, pass `--port /dev/cu.usbserial-XXXX`.

### If No Serial Port Appears

- Check that the USB cable carries data and not only power.
- Close other browser tabs or serial monitors that hold the port.
- The ESP32 DevKit V1 and NodeMCU ESP-32S use a CP210x or CH340 USB chip, which can require a driver from its vendor.
- On an ESP32 board that refuses to connect, hold **BOOT**, press and release **RESET** (or **EN**), then release **BOOT** and flash again.

## Step 2. Connect To The Live Prompt

- **In the browser:** Open the [browser editor](https://app.frothy.dev/editor) and select **Connect**. Choose the board in the serial picker.
- **In a terminal:** Run `frothy connect` (or connect any serial terminal at `115200 8N1`).

Test the prompt with one arithmetic expression:

```frothy
2 + 3
```

The board answers `5` and `ok`.

## Step 3. Run An Event And Redefine It Live

Type or paste these four lines. In the browser editor, select **Run File**, or run each line with **Run Line** (`Cmd/Ctrl+Enter`). In a terminal, press Enter after each form.

```frothy
rate is 400
to tick [ led.toggle: ]
to blink.start [ every rate [ tick: ] ]
blink.start:
```

On a board with no built-in LED (`$led_builtin` is `nil`), replace `led.toggle:` with `print.value: "ms", millis:`.

The timer now runs cooperatively while the prompt stays open. Change `tick` while the event continues to fire:

```frothy
to tick [
  led.toggle:
  print.value: "ms", millis:
]
```

The board does not reset. Every top-level name binds through a stable slot, so the active timer calls the new `tick` body on its next pass.

## Step 4. Inspect, Tune, And Save

Ask the board what it currently runs:

```frothy
words
see tick
status
```

To tune a number live while the board runs:

- **In the browser editor:** Select **Tune** on `rate is 400` to attach a live RAM slider in **Controls**. Open **Plot** beside **Output** to chart `print.value:` lines.
- **In a terminal:** Send `set rate to 150`, or redefine `blink.start` and call it again.

When you want the board to keep your definitions after a power cycle, register startup work in `boot` and run `save`:

```frothy
to boot [ blink.start: ]
save
```

`save` writes your overlay atomically to A/B flash with no reboot. Only the prompt can run `save`, `restore`, and `dangerous.wipe`.

## Local Files And VS Code

When your program grows past a few lines, save it as `main.fr` and send it from a terminal:

```sh
frothy send main.fr
```

Install the **Frothy** extension from the VS Code Marketplace (publisher: `NikolaiKozak`) for syntax highlighting, Run Form, Run File, and live word browsing. The extension uses the installed `frothy` CLI.

## Next Pages

- [The Frothy Language](/reference/language/) explains the complete syntax and runtime model in one page.
- [Live Tuning and AI Candidate Audition](/tutorials/live-tuning-and-agent-audition/) shows Controls, Plot, and pairing a local AI agent with Try A/B in RAM.
- [Word Catalog](/reference/words/) lists every built-in and hardware word.
- [Agent and MCP Guide](/agent-guide/) connects local AI models to a running board.
