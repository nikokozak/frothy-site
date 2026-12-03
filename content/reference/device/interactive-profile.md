---
title: "Prompt, Errors, and Recovery"
weight: 1
description: "Prompt behavior, caret diagnostics, notices versus errors, Ctrl-C interrupts, safe boot, and structured tool sessions."
aliases:
  - /reference/interactive-profile/
  - /guide/07-error-handling/
  - /guide/05-inspection-and-live-workflow/
tags: [repl, multiline, interrupts, errors, recovery]
---

Frothy treats reader errors, parser errors, type errors, arity errors, bounds errors, division by zero, and persistence rejection as recoverable. The device reports the error and returns to a usable prompt.

## Prompt And Evaluation

**`REPL`** *(interactive profile)*

The prompt reads one top-level form per line, evaluates complete input, prints the expression result, and stays alive after recoverable errors.

```frothy
1 + 1
```

**`multiline forms`** *(interactive profile)*

The board reads one line at a time, and one line holds one form (up to 511 bytes). The browser editor, `frothy send`, and `frothy connect` encode a multiline form onto one line. In another serial terminal, write the whole form on one line and separate expressions with `;`:

```frothy
to pulse with pin [ gpio.high: pin; wait: 75; gpio.low: pin ]
```

## Error And Notice Format

A syntax or lookup error echoes the offending source line and places a caret under the token:

```text
> gpio.hihg: 5
error: not found (7)
name: gpio.hihg
source: gpio.hihg: 5
        ^^^^^^^^^
>
```

Type, domain, and range errors name the rejected value and numeric code:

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

A notice reports status on a completed form and ends with `ok`. For example, `save` writes open handles as `nil` with `notice: saved; handle values stored as nil (100)`. See [Error and notice codes](/errors/) for every numeric code (`0` to `27` and `100`+).

Use `attempt [ ... ] rescue [ ... ]` to catch runtime errors inside a word. `Ctrl-C` interrupts (`error: interrupted (10)`) are not catchable.

## Inspection Commands

Use prompt built-ins to read live device state before changing or wiping flash:

```frothy
words     -- list all defined names
see boot  -- print source of one word
status    -- print release, profile hash, and integer bounds
mem       -- print usage of each fixed table
events    -- print registered event bindings
```

## Interrupts And Recovery Ladder

1. **Press Ctrl-C** (or select **Interrupt** in the editor) to stop a running loop or `wait:`.
2. **Inspect the board** with `words`, `see`, `status`, `mem`, and `events`.
3. **Revert unsaved edits** with `clear` or `restore`.
4. **Use safe boot on ESP32** when saved `boot` code blocks the prompt: reset the board and press Ctrl-C or tap **BOOT** during the 600 ms safe-boot window. Then run `restore`, `see boot`, fix `boot`, and run `save`. On RP2040, press Ctrl-C while `boot` runs.
5. **Reset to the base image** only when needed with `dangerous.wipe`.

## Structured Tooling Sessions

Tools use the same prompt as a person; the device has no hidden control mode. `frothy session --records` sends source to the prompt and writes one NDJSON record per send, response, notice, refused form, or interrupt. The VS Code extension starts one `frothy session --records` child process that owns the serial port.
