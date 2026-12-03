---
title: "Agent and MCP Guide"
weight: 9
url: /agent-guide/
aliases:
  - /agents/
description: "Live human-agent pairing over MCP and CLI, Candidate A/B audition in RAM, and syntax rules for AI models writing Frothy."
tags: [ai, agents, mcp, syntax, llms]
guideTopic: true
---

Frothy separates code generation from hardware judgment. An AI agent reads live board state, adjusts integer slots, and proposes candidate words. A person tests those candidates on real hardware and decides what to keep or save to flash.

This guide matches Frothy v0.1.24. The [language manual](/reference/language/) and [Word Catalog](/reference/words/) cover the rest. Machine-readable files live at [/llms.txt](/llms.txt) and [/llms-full.txt](/llms-full.txt).

## Live Agent Pairing (CLI And MCP)

Connect a local CLI or Model Context Protocol (MCP) client to a running board through the [browser editor](https://app.frothy.dev/editor). The browser holds the Web Serial port and acts as a safety relay.

1. Connect your board in the browser editor.
2. Select **Agent** in the editor header to generate a project-scoped pairing token.
3. Choose the allowed permissions: **Observe**, **Controls and Candidate B**, and optional **Board eval**.
4. Use `tools/frothy-agent/frothy-agent.mjs` from the `app` repository as a CLI or as an MCP stdio server.

### CLI Usage

```sh
export FROTHY_AGENT_URL='http://localhost:4000/api/agent/call'
export FROTHY_AGENT_TOKEN='<one-time-token-from-editor>'

node tools/frothy-agent/frothy-agent.mjs observe
node tools/frothy-agent/frothy-agent.mjs set-control cutoff 5200
node tools/frothy-agent/frothy-agent.mjs propose \
  --summary "Syncopated octave pulse" \
  --form 'to synth-voice with step, env [ (env >> 1) + ((step & 1) * accent) ]'
```

### MCP Tools

Copy the **MCP JSON** block from the **Agent** popover into your MCP client configuration and replace `tools/frothy-agent/frothy-agent.mjs` with the absolute path to your local `app` checkout.

| MCP Tool | Purpose | Persistence |
| --- | --- | --- |
| `frothy_observe` | Reads live words, integer controls, and recent Plot output. | Read-only |
| `frothy_set_control` | Sends `set <name> to <int>` in board RAM. | RAM only |
| `frothy_propose_candidate` | Stages **Candidate B** in the Audition bar with an inline code diff. | Human selects **Keep B** |
| `frothy_eval` | Optional gated expression evaluation when **Board eval** is enabled. | Blocked for flash commands |

### Candidate A/B Audition And Safety Boundary

When an agent calls `frothy_propose_candidate`, the editor stages **Candidate B** without running it immediately. Select **B: Candidate** and **A: Current** to swap definitions in RAM while timers and **Plot** continue running. Select **Keep B** to write the forms into your `.fr` file, or **Discard** to restore Candidate A in RAM.

The editor blocks persistence and session-control commands on all agent requests: `save`, `restore`, `wipe-user`, `dangerous.wipe`, `clear`, `install-library`, `install-user`, `apply`, `run`, `include`, and `source-form`. Only a human at the prompt writes to flash.

---

## Syntax Rules For AI Models

Frothy is not Forth. It has no data stack and no `: name ... ;` definitions. Do not write Forth, Arduino C, or MicroPython. This is valid Frothy code:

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

1. **Define a word with `to`.** Write `to name with a, b [ ... ]`, or `to name [ ... ]` for no parameters. The last expression of the body is the result. There is no `return`.
2. **Call a word with a colon.** Write `name: a, b`, and `name:` for no arguments, for example `led.on:`. A name with no colon reads its value without calling it.
3. **A call takes every argument after its colon.** Put a nested call in parentheses when more arguments follow it: `max: (abs: -5), 3`. A call that is the last argument needs no parentheses: `print: abs: -42`.
4. **Compare integers with `=` and `<>`.** Other comparisons are `<`, `>`, `<=`, and `>=`. `==` and `!=` give `invalid (8)`. Comparisons do not chain: write `1 < x and x < 3`. Compare Text with `text.equals?`.
5. **Comments.** `--` starts a line comment. `-*` and `*-` enclose a block comment.
6. **Line breaks.** Inside `[ ... ]`, a line break or `;` ends an expression. At top level, one line holds one form: `a is 1; b is 2` is an error.
7. **Integers and bitwise operators.** Integers are 31-bit signed whole numbers (`-1073741824` to `1073741823`). `3.14` gives `invalid (8)`. `0x68`, `0b101`, and `1_000` work. Math operators are `+`, `-`, `*`, `/`, and `%`. Bitwise operators are `&`, `|`, `^`, `~`, `<<`, and `>>`. Bitwise operators have higher precedence than comparisons, so `flags & 1 = 1` groups as `(flags & 1) = 1`. Shift counts outside `0` to `30` give `bad value (3)`. A left shift outside the integer range gives `out of range (1)`.
8. **Text and buffers.** Write Text in double quotes (`\n`, `\r`, `\t`, `\"`, `\\`, `\xHH`). Join Text with `text.concat:`. Keep changing values in a `buffer:`. Print numbers with `print:` or `print.value:`.
9. **Names and mutation.** `count is 0` binds a top-level slot; `set count to count + 1` changes it. `set` does not create a slot. Inside a block, `v is 1` or `here v is 1` declares a lexical local. Parameters cannot change.
10. **Control flow.** Forms are `if c [ ... ] else [ ... ]`, `when c [ ... ]`, `unless c [ ... ]`, `while c [ ... ]`, `repeat n [ ... ]`, `repeat n as i [ ... ]` (`i` starts at `0`), `forever [ ... ]`, and `attempt [ ... ] rescue [ ... ]`. There is no `break`, `for`, or `case`. Only `nil`, `false`, and `0` are false.
11. **Data values.** `scores is cells: 3` creates a Cells value (`scores[0]`, `set scores[0] to 7`). `record Point [ x, y ]` defines a record (`p is Point: 1, 2`, `p->x`, `set p->y to 5`). `flash is fn [ led.toggle: ]` holds Code.
12. **No captured locals.** Code reads its own parameters, its own locals, and top-level names. An event body cannot read locals from the word that registered it.
13. **Events.** Register an event inside a word: `every 1000 [ ... ]`, `after 500 [ ... ]`, `on pin falling debounce 25 [ ... ]` (`rising`, `changes`), or `on wifi.disconnected [ ... ]`. One word holds one event body. A board holds 16 event bindings. Cancel with `cancel every 1000`, `cancel pin`, or `cancel wifi.disconnected`.
14. **Board constants start with `$`.** Valid names are `$led_builtin`, `$led_active_level`, `$a0`, `$boot_button`, `$sda`, `$scl`, `$baud_*`, and `$ble.*`. Do not invent others such as `$button`. `$led_builtin` is `nil` on boards with no LED; RP2040 boards have no `$boot_button`.
15. **Save and boot.** `save` commits the overlay to flash. Only the prompt runs `save`, `restore`, and `dangerous.wipe`; calling them in a word gives `prompt only (26)`. `boot` runs on startup.

## Words That Do Not Exist

| Do not write | Write |
| --- | --- |
| `delay(100)`, `delay: 100`, `ms: 100` | `wait: 100` |
| `pinMode`, `digitalWrite`, `digitalRead` | `gpio.mode`, `gpio.write`, `gpio.read` |
| `analogRead`, `analogWrite` | `adc.read`, then `pwm.open` and `pwm.write` |
| `HIGH`, `LOW` | `1`, `0` |
| `OUTPUT`, `INPUT`, `INPUT_PULLUP` | modes `1`, `0`, and `2` of `gpio.mode` |
| `Serial.println(x)` | `print.value: "x", x`, or `print: x` and `print: "\n"` |
| `i2c.scan`, `spi.*` | not supported in v0.1.24 |
| `neopixel.show` | on ESP32 boards, build waveforms with `pulse.*` |
| `break`, `return`, `for`, `case` | `while`, `repeat`, `forever`, `if` |
| `: name ... ;`, `DUP`, `SWAP` | Frothy has no data stack |

## Look Before You Write

Ask the board directly. `words` lists every active word. `see name` prints a word's source. `status` reports the release and profile. `mem` prints table usage. `events` lists active event bindings.

## Print Numeric Samples

Use `print.value:` to emit one named integer line without creating a Text or Bytes object:

```frothy
repeat 20 [
  print.value: "a0", (adc.read: $a0)
  wait: 200
]
```

A label has 1 to 48 bytes: a letter or `_` first, then letters, digits, `_`, `.`, or `-`.

## Common Errors And Limits

| Answer | Cause | Fix |
| --- | --- | --- |
| `not found (7)` | Name does not exist | Check `words` and spelling |
| `invalid (8)` | Syntax error or missing `:` | Check `=`/`<>`, colons, and one form per line |
| `wrong type (2)` | Wrong value kind | Match argument type in [Word Catalog](/reference/words/) |
| `capacity exceeded (4)` | Fixed table is full; `note:` names it | Check [Limits](/limits/) or run `save` |
| `busy (25)` | Pin or port is open | Close its handle first |
| `prompt only (26)` | Word called `save`, `restore`, or wipe | Run directly at the prompt |

An ESP32 board holds 256 user names (192 on RP2040). Pending code holds 4,178 bytes (1,114 on XIAO ESP32C3). One input line holds at most 511 bytes and 64 parse nodes. [Limits](/limits/) lists every table size.
