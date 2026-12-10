---
title: "Using the Terminal & CLI"
url: /guide/terminal/
weight: 11
companion: true
description: "A quick tour of using Frothy from a terminal with frothy connect, frothy send, inline semicolon blocks, and Ctrl-C recovery."
---

Every Frothy board speaks ordinary `115200 8N1` USB serial, so you can work through the entire Guide from a terminal using the `frothy` CLI (or any serial monitor like `screen`, `tio`, or `minicom`).

## Install and connect

On macOS or Linux with Homebrew, install the CLI and check your local setup:

```sh
brew install nikokozak/frothy/frothy
frothy doctor
```

If you have not flashed your board yet, flash it with its board identifier from [Boards](/boards/):

```sh
frothy flash esp32_devkit_v1
```

Then open an interactive serial session to the live prompt:

```sh
frothy connect
```

If more than one serial device is plugged in, pass `--port /dev/cu.usbserial-XXXX` (or `/dev/ttyACM0` on Linux). Send a simple expression to verify the prompt responds:

```repl
> 2 + 3
5
ok
```

## Sending single lines vs. multi-line blocks

A plain serial terminal evaluates each line as soon as you press Enter. That makes one-line expressions fast, but if you type a multi-line `[ ... ]` block across several Enter presses directly at the `>` prompt, the board tries to compile the first line on its own and stops with `error: invalid (8)` because the closing `]` has not arrived yet.

When the Guide shows a multi-line block like `repeat 3 [ ... ]` or a multi-line function, you have two ways to send the whole block from a terminal:

### 1. Write it on one line with semicolons

At the interactive `>` prompt, separate statements inside `[ ... ]` with `;` so the entire block goes over the wire in one Enter press:

```repl
> repeat 3 [ led.on: ; wait: 150 ; led.off: ; wait: 150 ]
ok
> beat is fn [ led.toggle: ; print.value: "ms", millis: ]
ok
```

### 2. Put multi-line blocks in a `.fr` file and use `frothy send`

Once a block is longer than a single comfortable line, write normal multi-line Frothy in a `.fr` file with any text editor and send it with `frothy send`:

```sh
frothy send main.fr
```

`frothy send` reads each complete multi-line form (balancing `[ ... ]` across lines), flattens it onto one wire line, checks every form against the board's 511-byte line limit before sending anything, and waits for `ok` between forms.

Avoid pasting big multi-line blocks directly into `frothy connect`. USB Serial/JTAG boards (`XIAO ESP32C3`, `ESP32C6`, and `ESP32S3`) have no hardware flow control, so raw terminal pastes can drop bytes silently; `frothy send` paces each form cleanly.

## Interrupting, inspecting, and exiting

- **Ctrl-C** clears the line you are typing, or on an empty line interrupts a running loop or long `wait:` on the board and brings back the `>` prompt without closing the serial port.
- **Up and Down arrows** step through previous commands in your session history.
- **`words`**, **`see <name>`**, **`events`**, **`status`**, **`mem`**, and **`clear`** work bare at the prompt anytime (no trailing colon needed).
- **Ctrl-D** on an empty line (or pressing **Ctrl-C** twice within a second) exits `frothy connect`. If a stray session process still holds a serial port open, run `frothy stop` or reconnect with `frothy connect --takeover`.

If you prefer editing `.fr` files inside VS Code, install the **Frothy** extension (publisher `NikolaiKozak`), which wraps the `frothy` CLI with **Run Form** (`Cmd/Ctrl+Enter`), **Run File** (`Cmd/Ctrl+Shift+Enter`), and **Interrupt** (`Cmd/Ctrl+Alt+.`).

You are ready to start [1. First Live Session](/guide/01-first-live-session/). For every subcommand, project build option, and recovery flag, see the [CLI Reference](/reference/toolchain/cli/).
