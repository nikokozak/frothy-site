---
title: "3. Persistence and Recovery"
weight: 3
description: "Make a live program survive power loss with boot and save, compare clear vs. restore, and practice safe-boot recovery."
---

Everything you ran in Chapters 1 and 2 lived in RAM. If you unplug the board right now, all of those definitions vanish and the board comes back up with only its built-in functions. This chapter makes your program standalone and walks through every recovery command so a bad edit never leaves you stuck.

## Wire `boot` and save to flash

If your tap controller from Chapter 2 is still running, you can wire it straight into `boot`. If you are starting from a clean prompt, send this compact heartbeat first:

```frothy
count is 0
tick is fn [
  set count to count + 1
  led.toggle:                 -- omit if no onboard LED
  print.value: "count", count
]
watch-timer is fn [ every 500 [ tick: ] ]
watch-timer:
```

When a top-level function named `boot` exists at power-on (or after `restore`), Frothy runs it automatically before opening the prompt. Define `boot` to re-arm your events, then run `save` at the prompt:

```repl
> boot is fn [ watch-timer: ] -- add watch-button: too if armed
ok
> save                        -- commit definitions atomically
ok
```

`save` snapshots your top-level functions, variables, `Text`, `Cells`, records, buffers, and active event registrations to A/B flash storage. Because it writes to the inactive flash bank first and flips banks at the end, losing power mid-save leaves the previous saved copy intact.

Unplug the board from USB, plug it back in, and reconnect your serial terminal or browser editor. Your timer starts on its own before you type anything, and `words`, `see boot`, and `events` show the exact program stored on the chip.

## Why `save` only runs at the prompt

Try wrapping `save:` inside a function and calling it:

```repl
> bad is fn [ save: ]
ok
> bad:
error: prompt only (26)
```

Because saving replaces the image that running code executes out of, `save`, `restore`, and `dangerous.wipe` refuse to run inside any function, event body, or `boot` routine. Always issue them directly at the prompt.

## `clear` vs. `restore` vs. `dangerous.wipe`

Once you have a saved program in flash, it is worth knowing what each reset command actually touches. Try editing a top-level variable in RAM without saving, then reverting it:

```repl
> set count to 999            -- edit in RAM only
ok
> count
999
ok
> clear                       -- drop unsaved edits; cancel events
ok
> count                       -- back to the last saved value
0
ok
> restore                     -- reload flash and re-run boot
ok
```

The difference between the three commands:

- **`clear`** drops unsaved RAM changes back to your last `save` (or back to built-in functions if nothing is saved), closes open handles, and cancels active events without touching flash or running `boot`.
- **`restore`** reloads your last saved copy from flash, re-arms saved events, and runs `boot` if defined.
- **`dangerous.wipe`** erases both RAM and flash, returning the board to a clean built-in state.

Notice why `clear` is useful when an event is spamming the console: it stops everything immediately while leaving your saved flash image intact so `restore` can bring it back.

## Breaking out of a bad `boot`

Sooner or later you will save a `boot` function that enters a tight `forever` loop or calls a long `wait:` before the prompt prints. Recovery works without re-flashing firmware:

- **On ESP32 boards:** Right after reset, the board prints `boot: Ctrl-C or BOOT skips saved code` and pauses for 600 ms. Tap the **BOOT** button or press Ctrl-C during that window to skip loading your saved program and land at a clean base prompt.
- **On RP2040 boards:** There is no 600 ms startup pause; press Ctrl-C while `boot` is running to interrupt it back to the prompt.

Watch out for one trap after using ESP32 safe boot: because the board skipped loading flash, your RAM overlay is empty. If you run `save` immediately, you will overwrite your saved program with an empty one. Run `restore` first (interrupting `boot` if needed), inspect `see boot`, redefine `boot`, and then run `save`, or run `dangerous.wipe` if you actually want to start over.

Before moving on to Chapter 4, run `clear` (or `dangerous.wipe` if you want a blank board) so old timers don't mix into the next project's serial output. For the full flash lifecycle and firmware-upgrade rules, see [Image and Persistence](/reference/device/image-and-persistence/).
