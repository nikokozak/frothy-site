---
title: "Image and Persistence"
weight: 2
description: "Built-in functions vs. your saved program, live redefinition, atomic save, restore, dangerous.wipe, boot, and why live handles don't persist."
aliases:
  - /reference/image-and-persistence/
  - /reference/snapshot-format/
  - /guide/10-snapshots-and-persistence/
  - /guide/06-persistence-boot-and-recovery/
tags: [save, restore, boot]
---

Frothy splits everything on the board into two halves: the built-in functions baked into firmware (the **base image**, rebuilt fresh on every boot) and the definitions you add on top (which `see` labels as your **overlay**). Only your definitions get written to flash.

## Built-in functions and your definitions

The base image holds all built-ins, native C functions, board constants (`$led_builtin`, `$a0`, and so on), and the small standard source library (`led.on`, `adc.percent`, etc.). Everything you define after boot lives on top of it:

```frothy
pulse is fn [ led.on: ]
message is "draft"
```

Here `pulse` and `message` are your definitions, while `led.on` stays built-in even though your code calls it.

Because calls look up names dynamically, redefining a name updates its value in place. You can even shadow a built-in function if you want to (Frothy warns you with `notice: base word replaced (103)` so you don't do it by accident), and `clear` or `dangerous.wipe` brings the original built-in function right back:

```frothy
see blink
blink is fn [ "temporary custom version" ]
see blink
dangerous.wipe
see blink
```

The first and third `see blink` show the built-in definition; the middle one shows your temporary replacement.

## Saving to flash (`save`)

`save` snapshots only your definitions (top-level functions, variables, `Text`, `Cells`, records, buffers, and active event registrations) and writes atomically to A/B flash storage, so if power drops halfway through, the previous saved copy stays intact. In the editor's **Run in browser** mode, `save` and `restore` use the same snapshot mechanism inside worker RAM (`storage=volatile`), which compacts pending code memory and lets you checkpoint within a session, but clears when you disconnect or reload the page.

```frothy
record Cursor [ x, y ]
cursor is Cursor: 2, 3
save
```

At the prompt, a non-error `save` produces one of three responses:

- `ok` with no notice: everything saved cleanly.
- `notice: saved; handle values stored as nil (100)` followed by detail lines and `ok`: your program saved, with any variables holding open hardware handles written as `nil` in flash.
- `notice: not saved (13)` followed by detail lines and `ok`: the command finished without crashing, but nothing was written to flash.

If the snapshot exceeds flash capacity or storage I/O fails, `save` prints an `error:` line instead and does not end in `ok`.

### Live handles and `save`

A `Handle` represents a live peripheral connection, such as an open PWM channel, I2C bus, UART, or TCP socket. Because the hardware resets on reboot and an old handle would point at nothing, flash can't carry handles across a power cycle. Rather than blocking `save` while you're experimenting with an open channel, Frothy writes those variables as `nil` in flash and prints which ones changed:

```text
> save
notice: saved; handle values stored as nil (100)
detail: 'led' was stored as nil - recreate it in boot so a reboot brings it back
ok
>
```

Your running session stays untouched (`led` still holds its open PWM handle and the LED stays lit) because only the copy written to flash has `nil`. If you want power-cycling to bring the channel back, reopen it in `boot`:

```frothy
led is pwm.open: $led_builtin, 1000

boot is fn [
  set led to pwm.open: $led_builtin, 1000
]

save
```

A few situations still refuse to save rather than silently turning variables into `nil`, because doing so would drop something you probably didn't expect: a live Bluetooth connection, a binding installed in library mode, or more open handle variables than the device can track at once. Those answer with `notice: not saved (13)`:

```text
> save
notice: not saved (13)
detail: cannot save slot 'link' - bound to a live handle or a Bytes value
ok
>
```

Your live session and your previous saved program both stay intact. Close the resource, set the variable to `nil` (or another durable value), and run `save` again.

All of this only applies to a bare `save` (or `save:`) typed at the prompt. Calling `save:` inside another function, event body, or expression refuses immediately with `error: prompt only (26)`. Because saving replaces the image that running code executes out of, it isn't allowed mid-execution, and the same applies to `restore` and `dangerous.wipe` (the error is catchable with `attempt`/`rescue`; see [code 26](/errors/#code-26)).

### Buffers and `save` {#buffers-and-save}

`save` stores the current bytes inside every [buffer](/reference/language/#buffers) so they come back intact after a reboot. A buffer defined in library mode resets back to its library-image contents on every `save`, `restore`, or `wipe-user` (same for a library `Cells` value or any buffer shared between a library and user code).

An empty buffer still keeps its full capacity reserved out of the 4,096-byte RAM Text pool. If you rebind the variable so nothing points to the buffer anymore, the next `save`, `clear`, `restore`, or reboot reclaims that space. Only top-level definitions create buffers; running code can't allocate, resize, or free them.

Because flash alternates between A and B banks, an older saved copy stays in the inactive bank until a later `save` overwrites it. If you want old data completely erased from flash, run `dangerous.wipe`.

## `restore`, `clear`, and `dangerous.wipe`

- **`restore`** discards unsaved RAM changes and reloads your last saved program from flash (re-arming saved events and running `boot` if defined). If loading fails, the runtime stays in a clean built-in state so you always keep a working prompt.
- **`clear`** drops every unsaved change since the last `save` (returning to the saved definitions, or the built-in functions if nothing is saved), closes open handles, and cancels active events without modifying flash.
- **`dangerous.wipe`** erases both RAM and flash, putting the board back to a factory built-in state.

```frothy
record Cursor [ x, y ]
cursor is Cursor: 2, 3
save
set cursor->x to 9
restore
cursor->x       -- back to 2
```

```frothy
record Session [ count ]
session is Session: 4
save
dangerous.wipe
session         -- error: not found (7)
```

## `boot` and safe-boot recovery

If a top-level function named `boot` is defined after a power-on or `restore`, Frothy runs it automatically before printing the prompt:

```frothy
record State [ ready ]
state is State: false

boot is fn [
  set state->ready to true
  led.on:
]

save
```

Sooner or later you will save a `boot` function that enters an infinite loop or locks up the board before the prompt ever prints. Recovery depends on the chip:

- **ESP32 boards:** Right after reset, the board prints `boot: Ctrl-C or BOOT skips saved code` and waits 600 ms. Tap the **BOOT** button or press Ctrl-C during that window to skip `restore` and `boot` completely and land at a clean base prompt.
- **RP2040 boards:** There is no 600 ms safe-boot window. Press Ctrl-C while `boot` is running to interrupt it back to the prompt.

The normal recovery sequence once you break in:

```text
1. Connect over serial and reset the board.
2. Hit Ctrl-C or BOOT during the 600 ms window (on RP2040, hit Ctrl-C while boot runs).
3. Run restore, then see boot to inspect what went wrong.
4. Redefine boot and run save, or run dangerous.wipe to start fresh.
```

Watch out for one trap in safe boot: because the board skipped loading your saved program, your live definitions are empty, so if you run `save` right away you will overwrite flash with an empty program. Run `restore` first if you want to keep the rest of your saved functions.

## An image from another release {#an-image-from-another-release}

Every saved image stamps its binary format version and the firmware's `profile_hash` (visible in `status`). A board only loads a saved image when both match exactly. If either changed across a firmware update, the board refuses the old image and reports `other release (27)` at boot and on `restore`.

The `profile_hash` covers the profile's table sizes and features, the slot, type, value, arity, and signature of every base function, the base Frothy library source, and the names and arities of built-in library natives. It doesn't hash the C implementation inside a native or base-function renames. If a firmware update keeps both the format and hash unchanged, your old saves keep working; when either changes, the changelog calls it out.

When a board rejects an image with `other release (27)`, it leaves the old bytes untouched in flash until you explicitly run `save` or wipe. Re-send your source files first, then run `save`. Running `save` *before* re-sending your source writes an empty overlay over the old one.

Note that the browser flasher performs a full chip erase on ESP32 boards (starting empty), while `frothy flash` and RP2040 UF2 copies preserve the flash region holding the old image.

### Upgrading from v0.1.23 (or earlier) to v0.1.24

Frothy v0.1.24 updates the bytecode format to version 3 (for checked bitwise operators) and changes every board's `profile_hash`. There is no automatic migration, so upgrade in this order:

1. Back up your editor project or local `.fr` files first (`see` reconstructs individual functions, not full state or project files).
2. Flash v0.1.24.
3. Reinstall any libraries (`frothy install`).
4. Send your `.fr` source again.
5. Re-initialize any saved state your program relies on (cell contents, record values, and `wifi.save` credentials if you used the browser flasher).
6. Run `save`.

If you flashed v0.1.24 via `frothy flash` or UF2 and forgot to back up your source first, **do not run `save` or wipe**, because the old image is still sitting in flash and flashing the previous firmware version back will read it again.

## Why saved images stay pointer-safe

The binary layout of snapshots is an internal detail and can change between pre-release versions, but the model underneath stays fixed:

- The base image is never copied into flash.
- Overlay bindings restore by symbol identity, not raw addresses.
- Code, `Text`, records, `Cells`, and buffers serialize as values, never C pointers.
- Native handles and live execution stacks never serialize; handle slots become `nil`.
- Incompatible snapshots are rejected outright instead of half-loaded.

That is why saved code can call `gpio.write` after a reboot without storing a C function pointer: when your saved definitions load, they resolve `gpio.write` against the fresh base image built at boot.

## Persist the recipe, not the handle {#persist-the-recipe-not-the-handle}

Open peripheral handles (PWM, UART, I2C, TCP, trace, pulse) don't survive power loss. Keep the variable initialized to `nil` (or `false`) and put the code that opens the peripheral in a setup function called by `boot`:

```frothy
bus is nil

init-hw is fn [
  set bus to i2c.open: 0, $sda, $scl, 100000
]

boot is fn [
  init-hw:
]
```

You can run `init-hw:` interactively to test your wiring and then run `save` at the prompt. Don't put `save`, `restore`, or `dangerous.wipe` inside a function, because they fail with `error: prompt only (26)`.
