---
title: "Get Started"
url: /start/
aliases:
  - /install/
  - /guide/00-installation/
  - /guide/02-getting-started/
description: "Flash Frothy onto an ESP32 or RP2040 board, open a serial prompt, and redefine a running word in a few minutes."
---

There are two ways to get a board running Frothy: straight from a desktop browser with nothing installed locally, or from a terminal with the `frothy` CLI. Both talk to the exact same USB serial prompt on the chip.

## What you need

- One of the seven [supported boards](/boards/) and a USB cable that actually carries data (charge-only cables are the most common reason a board never shows up).
- For the browser path: desktop Chrome, Edge, or Opera on macOS, Linux, or Windows. Safari and Firefox don't support Web Serial.
- For the terminal path: macOS or Linux with Homebrew, or a local build from [Developer Setup](/reference/toolchain/development/).

## 1. Flash the board

### From a browser

1. Plug the board into USB.
2. Open the [browser flasher](https://app.frothy.dev/flash).
3. Pick your board and click **Flash Frothy**.
4. Select the board in the browser's serial picker and wait for the reset.
5. Click **Check Frothy** to make sure the prompt is answering.

On an RP2040 board, the browser can't write flash over Web Serial directly: click **Download Frothy UF2** and drag the file onto the `RPI-RP2` drive instead. [Boards](/boards/#rp2040-boards) has the BOOTSEL button sequence if the drive doesn't appear on its own.

### From a terminal

Homebrew installs the `frothy` CLI, `esptool`, and the release firmware together:

```sh
brew install nikokozak/frothy/frothy
frothy doctor
frothy flash esp32_devkit_v1
```

Swap `esp32_devkit_v1` for your board's identifier from [Boards](/boards/). If you have more than one serial device plugged in, pass `--port /dev/cu.usbserial-XXXX`.

### If no serial port appears {#if-no-port-appears}

- Try a different USB cable. Many thin cables only wire power.
- Close any other browser tab, Arduino IDE window, or serial monitor holding the port.
- The ESP32 DevKit V1 and NodeMCU ESP-32S sit behind a CP210x or CH340 USB-to-UART bridge, which on some machines needs the vendor driver installed first.
- If an ESP32 refuses to enter download mode on its own, hold **BOOT**, tap **RESET** (or **EN**), release **BOOT**, and flash again.

## 2. Open the live prompt

- **Browser:** Open the [browser editor](https://app.frothy.dev/editor), click **Connect**, and pick the board.
- **Terminal:** Run `frothy connect`, or point any serial terminal at the port at `115200 8N1`.

Try a line of math to make sure the link is alive:

```frothy
2 + 3
```

You should get back `5` and `ok`.

## 3. Start something running, then change it live

Send these four lines. In the browser editor, click **Run File**, or step through line by line with **Run Line** (`Cmd/Ctrl+Enter`). In a terminal, hit Enter after each line.

```frothy
rate is 400
tick is fn [ led.toggle: ]
blink.start is fn [ every rate [ tick: ] ]
blink.start:
```

If your board doesn't have an onboard LED (`$led_builtin` is `nil` on NodeMCU ESP-32S and XIAO ESP32C3), replace `led.toggle:` with `print.value: "ms", millis:`.

The timer is now firing every 400 ms while the prompt sits open and waiting. Without stopping anything, redefine `tick`:

```frothy
tick is fn [
  led.toggle:
  print.value: "ms", millis:
]
```

The board doesn't reset, and the timer doesn't drop a beat. Top-level names go through a stable slot table instead of baked-in addresses, so the running timer picks up the new `tick` body on its very next pass.

## 4. Inspect, tune, and save

You can ask a running board what it currently holds:

```frothy
words
see tick
status
```

Notice that `see tick` prints `to tick [ ... ]` even though you typed `tick is fn [ ... ]`. Both forms compile to the exact same slot binding and bytecode: `name is fn [ ... ]` makes it obvious that a word is just a `Code` value stored in a slot (the same `is` binding as `rate is 400`), while `to name with a, b [ ... ]` reads more cleanly once a word takes parameters.

When you want to tweak a number live:

- **In the browser editor:** Click **Tune** on `rate is 400` to put a slider in **Controls** that updates the slot in RAM as you drag it. Open **Plot** next to **Output** to graph the `print.value:` stream.
- **In a terminal:** Send `set rate to 150` (note that `every rate` reads `rate` when the timer is registered, so call `blink.start:` again after changing it, or cancel the old period first).

To keep your code across power cycles, put startup work in a word named `boot` and run `save`:

```frothy
boot is fn [ blink.start: ]
save
```

`save` writes your overlay atomically to A/B flash without rebooting the chip. Only the prompt can run `save`, `restore`, and `dangerous.wipe` — running code can't overwrite the image it is executing out of.

## Working with `.fr` files and VS Code

Once a program gets longer than a handful of lines, put it in a `.fr` file and send it from the terminal:

```sh
frothy send main.fr
```

If you work in VS Code, install the **Frothy** extension (publisher `NikolaiKozak`) for syntax highlighting, Run Form, Run File, and live word browsing. It talks to the board through the `frothy` CLI you already installed.

## Where to go next

- [The Frothy Language](/reference/language/) covers the whole language on one page.
- [Live Tuning and AI Candidate Audition](/tutorials/live-tuning-and-agent-audition/) walks through live sliders, plotting, and pairing a local AI agent with A/B audition in RAM.
- [Word Catalog](/reference/words/) lists every built-in and hardware word.
- [Agent and MCP Guide](/agent-guide/) covers connecting local AI models to a running board.
