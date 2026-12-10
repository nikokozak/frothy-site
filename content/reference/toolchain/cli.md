---
title: "CLI"
weight: 1
description: "Every frothy CLI command: bootstrap, doctor, flash, connect, session, send, init, build, fetch, install, and recovery."
aliases:
  - /reference/cli/
icon: terminal
tags: [frothy, flash, connect]
---

The host command-line tool is `frothy`. It is still early, but the day-to-day commands for flashing, talking to a board, sending `.fr` files, and building library projects all work.

## Getting a board running

**`frothy bootstrap`** installs Espressif's ESP-IDF toolchain under `~/.froth/` (only needed if you are building firmware or native C libraries from source).

```sh
frothy bootstrap
frothy bootstrap --force
```

**`frothy doctor`** checks your local serial, flash, and build setup without touching any connected board.

```sh
frothy doctor
```

**`frothy flash`** writes the packaged release firmware for a board identifier. If you run it inside a Frothy source checkout, it builds and flashes your local tree instead.

```sh
frothy flash esp32_devkit_v1 --port /dev/cu.usbserial-0001
```

Official board identifiers:

- `esp32_devkit_v1`
- `nodemcu_esp32s`
- `seeed_xiao_esp32c3`
- `seeed_xiao_esp32c6`
- `seeed_xiao_esp32s3`
- `seeed_xiao_rp2040`
- `arduino_nano_rp2040_connect`

**`frothy connect`** opens a plain interactive serial terminal to the board. Press Ctrl-C inside `frothy connect` to interrupt running code on the chip without closing the serial connection.

```sh
frothy connect
```

One hardware caveat to watch out for: `frothy connect` pushes pasted text straight onto the wire without waiting for the prompt between lines. The USB Serial/JTAG boards (`seeed_xiao_esp32c3`, `seeed_xiao_esp32c6`, `seeed_xiao_esp32s3`) have no hardware flow control, so pasting a big block into `frothy connect` can quietly drop bytes or whole lines. Use `frothy send` for files because it waits for the board's prompt after every form.

**`frothy session`** opens the session transport. Pass `--records` to get the NDJSON stream that editor integrations (like the VS Code extension) use:

```sh
frothy session --records
```

In `--records` mode, device notices stay distinct from errors: a notice still reports `status: "ok"` and `ok: true`, includes the full raw transcript in `text`, and puts the notice headline in an optional `notice` field. Editor tooling should show that as a warning and keep going, treating a step as failed only when `ok` is `false`.

If `frothy` rejects a form on the host side before sending it (for instance, a line longer than the board's `line_bytes` limit from `status`), it emits a `compile_error` record with no `ok` field and leaves the session open. See [Error and Notice Codes](/errors/) for every status and notice code.

**`frothy send`** parses a `.fr` file and sends each complete form in order, waiting for the prompt after every form and checking every line length before the first byte goes out. One ordering convenience: any `boot is` form automatically moves after the definitions around it so `boot` can call functions defined lower in the file (it never moves past a `save`, so `save` still captures it).

```sh
frothy send main.fr
frothy send main.fr --dry-run
```

## Project and library commands

**`frothy init`** creates a minimal project inside the current directory (create and `cd` into the folder first):

```sh
mkdir my-sketch
cd my-sketch
frothy init
```

**`frothy build`** fetches dependencies and builds firmware artifacts for the board named in `frothy.toml`:

```sh
frothy build
```

**`frothy fetch`** downloads git dependencies ahead of time without running a firmware build:

```sh
frothy fetch
```

**`frothy install`** sends your project's library `.fr` source into the board's library area, then switches back with `install-user` when finished so later definitions stay in your normal user space:

```sh
frothy install --port /dev/cu.usbserial-0001
```

If a form produces a notice (like `notice: not saved (13)`), `frothy install` prints the notice and its detail lines to stderr without an `error:` prefix and keeps installing, still exiting `0` unless a real device or transport error occurs.

Updating an installed library while user code already sits on the board keeps existing library names wired up, so already-saved user functions keep pointing at the updated library definitions. If the new library dropped a function that user code still calls, that call raises `wrong type (2)`, and the board keeps the old name reserved until no saved code references it. After changing a library, re-send your program and run `save`. (If you ever enter library mode by hand with `install-library`, every definition saves immediately, so send `install-user` when you're done.)

## Recovery commands

**`frothy wipe`** erases persisted flash state on a wedged ESP32 over the bootloader (requires `--force`):

```sh
frothy wipe esp32_devkit_v1 --port /dev/cu.usbserial-0001 --force
```

**`frothy wipe-user`** wipes user-tier definitions while leaving installed library code intact:

```sh
frothy wipe-user
```

**`frothy stop`** kills any stray `frothy` session processes still holding onto serial ports:

```sh
frothy stop
```
