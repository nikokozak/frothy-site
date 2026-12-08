---
title: "Prompt, Errors, and Recovery"
weight: 1
description: "How the serial prompt works: single-line forms, error carets, notices vs. errors, Ctrl-C interrupts, safe boot, and NDJSON tool sessions."
aliases:
  - /reference/interactive-profile/
  - /guide/07-error-handling/
  - /guide/05-inspection-and-live-workflow/
tags: [repl, multiline, interrupts, errors, recovery]
---

Syntax mistakes, missing names, wrong types, out-of-bounds indexes, division by zero, and refused saves are all recoverable in Frothy. Instead of crashing or rebooting the chip, the board prints what went wrong and drops right back to a live prompt.

## One form per line

The prompt reads one top-level form per line (up to 511 bytes), evaluates it, prints the result, and waits for the next one.

```frothy
1 + 1
```

When you write a multiline definition in the browser editor, `frothy send`, or `frothy connect`, the tool packs the form onto one wire line for you. If you are typing directly into a bare serial terminal like `screen` or `minicom`, write the whole definition on a single line and separate expressions inside `[ ... ]` with `;`:

```frothy
to pulse with pin [ gpio.high: pin; wait: 75; gpio.low: pin ]
```

## Errors vs. notices

When the reader, parser, or compiler rejects a line, it echoes your input and puts carets under the exact token that failed:

```text
> gpio.hihg: 5
error: not found (7)
name: gpio.hihg
source: gpio.hihg: 5
        ^^^^^^^^^
>
```

Type, domain, and range errors at runtime include the rejected value, the numeric error code, and usually a detail line spelling out what was expected:

```text
> "string" + 5
error: wrong type: "string" (2)
expected an int, got text
>
> set scores[9] to 10
error: out of range: 9 (1)
cell index 9 is past the end (length 2)
>
```

A **notice** is different from an error: the form actually finished (it ends with `ok`), but the board has something worth flagging — for instance, `save` writing an open hardware handle as `nil` (`notice: saved; handle values stored as nil (100)`), or typing `led.on` without its colon (`notice: word not called (102)`). See [Error and Notice Codes](/errors/) for every status code (`0`–`27`) and notice (`100`+).

Inside your own words, wrap risky calls in `attempt [ ... ] rescue [ ... ]` to catch runtime errors. Ctrl-C interrupts (`error: interrupted (10)`) always break through and can't be caught.

## Inspecting a live board

Before changing or wiping anything, ask the board what it currently holds:

```frothy
words     -- every visible name
see boot  -- source of one word (or value description of a slot)
status    -- firmware release, profile hash, line size, integer bounds
mem       -- usage across every fixed table
events    -- active timers, GPIO edge watchers, and Wi-Fi handlers
```

## Recovery ladder

When a board misbehaves, work down this list before reaching for a wipe:

1. **Press Ctrl-C** (or click **Interrupt** in the browser editor) to break out of a runaway loop or a long `wait:`.
2. **Inspect state** with `words`, `see`, `status`, `mem`, and `events`.
3. **Drop unsaved edits** with `clear` (drops changes since the last `save`, closes handles, cancels events) or `restore` (reloads flash and re-arms saved events).
4. **Use safe boot on ESP32** if a saved `boot` word locks out the prompt: reset the board and hit Ctrl-C or tap **BOOT** during the 600 ms startup window. Then run `restore`, inspect `see boot`, fix it, and `save`. (On RP2040, hit Ctrl-C while `boot` runs.)
5. **Wipe flash** with `dangerous.wipe` only when you actually want a blank slate.

## Tool sessions

Editor tooling talks to the exact same serial prompt as a person — there is no hidden binary control channel. `frothy session --records` wraps the prompt and writes one NDJSON record per send, reply, notice, refused form, or interrupt. The VS Code extension simply spawns one `frothy session --records` process and lets it own the serial port.
