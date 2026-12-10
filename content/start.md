---
title: "Get Started"
url: /start/
aliases:
  - /install/
  - /guide/00-installation/
  - /guide/02-getting-started/
description: "Flash Frothy onto an ESP32 or RP2040 board, open a serial prompt, and redefine a running function in a few minutes."
---

You can get a board running Frothy either from a desktop browser with nothing installed locally or from a terminal using the `frothy` CLI. Both connect to the same USB serial prompt on the chip.

## What you need

- One of the seven [supported boards](/boards/) and a USB data cable (charge-only cables are the most common reason a board never shows up as a serial port).
- For the browser path (recommended): desktop Chrome, Edge, or Opera on macOS, Linux, or Windows, because Safari and Firefox do not support Web Serial.
- For the terminal path: macOS or Linux with Homebrew, or a source build from [Developer Setup](/reference/toolchain/development/).

## 1. Flash the board

### From a browser (recommended)

1. Plug the board into USB and open the [browser flasher](https://app.frothy.dev/flash).
2. Pick your board and click **Flash Frothy**.
3. Choose the board in the browser's serial picker and wait for it to reset.
4. Click **Check Frothy** to confirm that the prompt responds.

Because the browser cannot write RP2040 flash over Web Serial directly, RP2040 boards use a UF2 file instead: click **Download Frothy UF2** and copy it onto the `RPI-RP2` drive. If the drive does not appear on its own, [Boards](/boards/#rp2040-boards) lists the BOOTSEL button sequence.

### From a terminal

Homebrew installs the `frothy` CLI, `esptool`, and the release firmware together:

```sh
brew install nikokozak/frothy/frothy
frothy doctor
frothy flash esp32_devkit_v1
```

Replace `esp32_devkit_v1` with your board's identifier from [Boards](/boards/). If more than one serial device is attached, pass `--port /dev/cu.usbserial-XXXX`.

### If no serial port appears {#if-no-port-appears}

- Try another USB cable in case the one you have only wires power.
- Close any other browser tab or serial monitor that might be holding the port.
- The ESP32 DevKit V1 and NodeMCU ESP-32S use a CP210x or CH340 USB-to-UART chip, which on some machines requires a vendor serial driver before the port appears.
- If an ESP32 refuses to enter download mode automatically, hold **BOOT**, tap **RESET** (or **EN**), release **BOOT**, and flash again.

## 2. Open the live prompt

- **Browser editor (recommended):** Open the [browser editor](https://app.frothy.dev/editor), click **Connect**, and select the board ([Using the Browser Editor](/guide/editor/)).
- **Terminal:** Run `frothy connect`, or open any serial terminal at `115200 8N1` ([Using the Terminal & CLI](/guide/terminal/)).

Send a quick expression to confirm the connection works:

```frothy
2 + 3
```

The board should reply with `5` and `ok`.

## 3. Start something running, then change it live

Send these four lines. In the browser editor you can click **Run File** or step through with **Run Line** (`Cmd/Ctrl+Enter`); in a terminal, press Enter after each line.

```frothy
rate is 400
tick is fn [ led.toggle: ]
blink.start is fn [ every rate [ tick: ] ]
blink.start:
```

If your board has no onboard LED (`$led_builtin` is `nil` on NodeMCU ESP-32S and XIAO ESP32C3), use `print.value: "ms", millis:` in place of `led.toggle:`.

The timer now fires every 400 ms while the prompt stays open. While it is still running, send a new `tick` definition:

```frothy
tick is fn [
  led.toggle:
  print.value: "ms", millis:
]
```

Send that whole block at once: in the browser editor, place your cursor on the opening line (`tick is fn [`) or closing line (`]`) and press **Run Line** (putting your cursor on an inner line runs only that line); in a terminal, send `tick is fn [ led.toggle: ; print.value: "ms", millis: ]` on one line. Because calls look up names dynamically instead of using fixed addresses, the active timer picks up the new `tick` body on its next pass without resetting the board.

## 4. Inspect, tune, and save

You can query a running board at any time:

```frothy
words
see tick
status
```

Frothy borrows the term "word" from Forth for named definitions on the chip, which is why the listing command is `words` and firmware notices mention words. Elsewhere in this documentation we call them functions, and the two terms mean the same thing.

Notice that `see tick` prints `to tick [ ... ]` even though you typed `tick is fn [ ... ]`. Both forms produce the exact same definition: `name is fn [ ... ]` shows directly that a function is a `Code` value stored under a name (just like `rate is 400`), while `to name with a, b [ ... ]` reads more cleanly when a function takes parameters.

To adjust a value live while code is running:

- **In the browser editor:** Click **Tune** on `rate is 400` to add a slider in **Controls** that updates the variable in RAM as you move it, or open **Plot** beside **Output** to graph `print.value:` lines.
- **In a terminal:** Send `set rate to 150`. Because `every rate` reads `rate` when the timer is registered, re-run `blink.start:` (and cancel the old period with `cancel every 400`) if you want to change the active interval.

If you want the board to keep your definitions across power cycles, put startup work in a function named `boot` and run `save`:

```frothy
boot is fn [ blink.start: ]
save
```

Running `save` writes your definitions atomically to flash without rebooting the chip. Because saving replaces the running program image, `save`, `restore`, and `dangerous.wipe` only work directly at the prompt and fail inside a function or event.

## Working with `.fr` files and VS Code

Once a program grows past a few lines, put it in a `.fr` file and send it from the terminal:

```sh
frothy send main.fr
```

If you use VS Code, install the **Frothy** extension (publisher `NikolaiKozak`) for syntax highlighting, Run Form, Run File, and live function browsing. It uses the `frothy` CLI you already installed.

## Where to go next

- Work through the six-part [Guide](/guide/) for step-by-step bench projects covering live redefinition, events, flash recovery, **Plot** and **Controls**, buffers, hardware handles, and AI Candidate B audition.
- Read [The Frothy Language](/reference/language/) when you want the whole language on one page.
- Keep the [Function Catalog](/reference/words/) handy for exact signatures.
- Check the [Agent and MCP Guide](/agent-guide/) for connecting local AI models to a running board.
