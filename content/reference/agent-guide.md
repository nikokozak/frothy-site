---
title: "Agent and MCP Guide"
weight: 9
url: /agent-guide/
aliases:
  - /agents/
description: "Pair a local CLI or MCP agent with a running board, audition Candidate B in RAM, and teach AI models valid Frothy syntax."
tags: [ai, agents, mcp, syntax, llms]
guideTopic: true
---

An AI model can inspect a running board's definitions and plot output or propose replacement functions, but it can't see the hardware or hear what a circuit is doing. Because of that, Frothy keeps the agent working in RAM while you judge the physical board and decide what gets kept or saved to flash.

This guide matches Frothy v0.1.24. For full details, see [The Frothy Language](/reference/language/) and the [Function Catalog](/reference/words/). Machine-readable indexes live at [/llms.txt](/llms.txt) and [/llms-full.txt](/llms-full.txt).

## Pairing a local agent (CLI and MCP)

A local CLI or MCP client talks to a running board through the [browser editor](https://app.frothy.dev/editor). The browser owns the Web Serial connection and enforces the safety boundary on every request.

1. Connect your board in the browser editor.
2. Click **Agent** in the editor header to generate a project-scoped pairing token.
3. Toggle the permissions you want to grant: **Observe**, **Controls and Candidate B**, and optionally **Board eval**.
4. Download the standalone zero-dependency Node.js client (`frothy-agent.mjs`) from the **Agent** popover or directly via `curl`:

```sh
curl -fsSL https://app.frothy.dev/tools/frothy-agent.mjs -o frothy-agent.mjs
```

### CLI

Click **Copy shell exports** in the **Agent** popover to paste the exact endpoint URL (`https://app.frothy.dev/api/agent/call` when hosted, or `http://localhost:4000/api/agent/call` when running locally) and one-time pairing token, then run commands directly:

```sh
export FROTHY_AGENT_URL='https://app.frothy.dev/api/agent/call'
export FROTHY_AGENT_TOKEN='<one-time-token-from-editor>'

node frothy-agent.mjs observe
node frothy-agent.mjs set-control cutoff 5200
node frothy-agent.mjs propose \
  --summary "Syncopated octave pulse" \
  --form 'to synth-voice with step, env [ (env >> 1) + ((step & 1) * accent) ]'
```

### MCP tools

Click **Copy MCP JSON** in the **Agent** popover, paste it into your MCP client config (Claude Desktop, Cursor, or another stdio MCP client), and point the script path in `args` at the absolute path of your downloaded `frothy-agent.mjs`.

| MCP tool | What it does | Persistence |
| --- | --- | --- |
| `frothy_observe` | Reads live functions, integer controls, and recent **Plot** samples. | Read-only |
| `frothy_set_control` | Sends `set <name> to <int>` into board RAM. | RAM only |
| `frothy_propose_candidate` | Stages **Candidate B** in the Audition bar with an inline diff. | Only written if you click **Keep B** |
| `frothy_eval` | Optional gated expression eval (requires **Board eval** enabled). | Flash and wipe commands blocked |

### Candidate A/B audition and flash protection

When an agent calls `frothy_propose_candidate`, the editor stages the proposed forms as **Candidate B** with a diff instead of running them immediately. You can flip between **A: Current** and **B: Candidate** in RAM while timers and **Plot** stay live, then click **Keep B** to write the edit into your `.fr` file or **Discard** to put Candidate A back.

Every agent request is filtered in the browser before anything reaches serial, blocking `save`, `restore`, `wipe-user`, `dangerous.wipe`, `clear`, `install-library`, `install-user`, `apply`, `run`, `include`, and `source-form` so flash writes stay manual.

{{< diagram-agent-loop >}}

---

## Syntax rules for AI models

Frothy is not Forth. There is no data stack and no `: name ... ;` syntax. Do not write Forth, Arduino C, or MicroPython. Valid Frothy looks like this:

```frothy
to blink-twice with pin, delay [
  repeat 2 [
    gpio.high: pin
    wait: delay
    gpio.low: pin
    wait: delay
  ]
]

blink-twice: $led_builtin, 100
```

1. **Define functions with `is fn` or `to`.** Write `name is fn [ ... ]` for zero parameters (equivalent to `to name [ ... ]`), or `to name with a, b [ ... ]` when taking parameters. The last expression in the block is the return value. There is no `return`. (Firmware messages and the `words` command call functions "words.")
2. **Call functions with a colon.** Write `name: a, b`, or `name:` with no arguments (`led.on:`). A bare name without `:` reads its value without calling it.
3. **Calls consume every argument after `:`.** Wrap a nested call in parentheses whenever another argument follows it (`max: (abs: -5), 3`). A nested call in the last argument position doesn't need parentheses (`print: abs: -42`).
4. **Compare integers with `=` and `<>`.** Other comparisons are `<`, `>`, `<=`, and `>=`. Writing `==` or `!=` fails with `invalid (8)`. Comparisons don't chain: write `1 < x and x < 3`. Compare `Text` with `text.equals?`.
5. **Comments.** `--` starts a line comment; `-* ... *-` is a block comment.
6. **Expression separation.** Inside `[ ... ]`, line breaks or `;` separate expressions. At top level, one line holds one form (`a is 1; b is 2` is an error).
7. **Integers and bitwise operators.** All numbers are 31-bit signed integers (`-1073741824` to `1073741823`). Floating-point literals like `3.14` fail with `invalid (8)`. `0x68`, `0b101`, and `1_000` are valid. Arithmetic uses `+`, `-`, `*`, `/`, `%`. Bitwise operators are `&`, `|`, `^`, `~`, `<<`, `>>`, and they bind tighter than comparisons (`flags & 1 = 1` parses as `(flags & 1) = 1`). Shift counts outside `0..30` fail with `bad value (3)`; overflowing left shifts fail with `out of range (1)`.
8. **Text and buffers.** Double-quoted literals support `\n`, `\r`, `\t`, `\"`, `\\`, and `\xHH`. Join `Text` with `text.concat:`. For strings or payloads that change in loops, allocate a `buffer:` at top level instead of creating new `Text` every pass. Print numbers with `print:` or `print.value:`.
9. **Bindings and mutation.** `count is 0` creates or rebinds a top-level variable; `set count to count + 1` mutates an existing place (`set` never creates a variable). Inside a block, `v is 1` or `here v is 1` declares a lexical local. Parameters are immutable.
10. **Control flow.** `if c [ ... ] else [ ... ]`, `when c [ ... ]`, `unless c [ ... ]`, `while c [ ... ]`, `repeat n [ ... ]`, `repeat n as i [ ... ]` (`i` starts at `0`), `forever [ ... ]`, and `attempt [ ... ] rescue [ ... ]`. No `break`, `for`, or `case`. Only `nil`, `false`, and `0` are falsy.
11. **Data structures.** `scores is cells: 3` allocates fixed indexed storage (`scores[0]`, `set scores[0] to 7`). `record Point [ x, y ]` declares a record (`p is Point: 1, 2`, `p->x`, `set p->y to 5`). `flash is fn [ led.toggle: ]` creates a `Code` value.
12. **No closures.** Functions only see their own parameters, their own locals, and top-level names. Event bodies cannot read locals from the function that registered them.
13. **Events.** Register events inside a function: `every 1000 [ ... ]`, `after 500 [ ... ]`, `on pin falling debounce 25 [ ... ]` (`rising`, `changes`), or `on wifi.disconnected [ ... ]`. One event body per function definition; 16 bindings max per board. Cancel with `cancel every 1000`, `cancel pin`, or `cancel wifi.disconnected`.
14. **Board constants begin with `$`.** Valid constants are `$led_builtin`, `$led_active_level`, `$a0`, `$boot_button`, `$sda`, `$scl`, `$baud_*`, and `$ble.*`. Do not invent constants like `$button`. `$led_builtin` is `nil` on boards with no onboard LED, and RP2040 boards have no `$boot_button`.
15. **Persistence.** `save` writes your definitions to flash. Only the prompt can run `save`, `restore`, and `dangerous.wipe` (calling them inside a function throws `prompt only (26)`). `boot` runs automatically on startup.

## Functions that don't exist

| Don't write | Write instead |
| --- | --- |
| `delay(100)`, `delay: 100`, `ms: 100` | `wait: 100` |
| `pinMode`, `digitalWrite`, `digitalRead` | `gpio.mode`, `gpio.write`, `gpio.read` |
| `analogRead`, `analogWrite` | `adc.read`, or `pwm.open` + `pwm.write` |
| `HIGH`, `LOW` | `1`, `0` |
| `OUTPUT`, `INPUT`, `INPUT_PULLUP` | `gpio.mode` modes `1`, `0`, `2` |
| `Serial.println(x)` | `print.value: "x", x`, or `print: x` followed by `print: "\n"` |
| `i2c.scan`, `spi.*` | not supported in v0.1.24 |
| `neopixel.show` | on ESP32, emit timed waveforms with `pulse.*` |
| `break`, `return`, `for`, `case` | `while`, `repeat`, `forever`, `if` |
| `: name ... ;`, `DUP`, `SWAP` | Frothy has no data stack |

## Inspect before guessing

Ask the live board what it has before writing code against it: `words` lists every active name, `see name` prints a function's source, `status` shows the release and board limits, `mem` prints table usage, and `events` lists active bindings.

## Streaming numeric samples

Use `print.value:` to log named integers without allocating `Text` or `Bytes`:

```frothy
repeat 20 [
  print.value: "a0", (adc.read: $a0)
  wait: 200
]
```

Labels are 1 to 48 bytes: start with a letter or `_`, followed by letters, digits, `_`, `.`, or `-`.

## Common errors and limits

| Error | Usual cause | Fix |
| --- | --- | --- |
| `not found (7)` | Undefined or misspelled name | Check `words` and spelling |
| `invalid (8)` | Syntax error or missing `:` | Check `=`/`<>`, colons, and one form per line |
| `wrong type (2)` | Wrong argument type | Check the signature in [Function Catalog](/reference/words/) |
| `capacity exceeded (4)` | A fixed table filled up (`note:` names it) | Check [Limits](/limits/) or run `save` |
| `busy (25)` | Pin or peripheral already open | Close the existing handle first |
| `prompt only (26)` | Function called `save`, `restore`, or wipe | Issue the command bare at the prompt |

ESP32 boards hold 256 user names (192 on RP2040), pending code caps at 4,178 bytes (1,114 on XIAO ESP32C3), and input lines cap at 511 bytes and 64 parse nodes; the full table is on [Limits](/limits/).
