---
title: "2. State and Events"
weight: 2
aliases:
  - /tutorials/read-a-button/
description: "Build a three-mode tap controller using top-level state, here locals, GPIO inputs, and debounced button events."
---

In Chapter 1, `beat` had no memory from one tick to the next. This chapter builds a three-mode tap controller: each button press cycles between off (`0`), slow blink (`1`), and fast blink (`2`) while a counter tracks total presses and the prompt stays open.

## Reading a button on ESP32 vs. RP2040

On all five ESP32 boards, `$boot_button` names the onboard **BOOT** button, which is wired active-low (released reads `1`, held down reads `0`):

```repl
> gpio.mode: $boot_button, 0  -- configure as digital input
ok
> gpio.read: $boot_button     -- 1 when released, 0 when held down
1
ok
```

Because RP2040 boards do not have `$boot_button`, you have two options there: wire a tactile switch between any free GPIO pin and `GND` using internal pull-up mode `2` (`gpio.mode: pin, 2`, which reads `1` when open and `0` when pressed with no external resistor), or skip the `watch-button` function below and call `next-mode:` straight from the prompt to cycle modes with zero extra hardware.

## Hold state at top level

Define three top-level variables for the current mode, total press count, and timer tick count, plus a function that advances the mode:

```frothy
mode is 0
presses is 0
ticks is 0

next-mode is fn [
  set presses to presses + 1
  set mode to (mode + 1) % 3
  print.value: "mode", mode
]
```

Notice the split between `is` and `set`: `is` binds a top-level name (or replaces a definition), while `set` mutates a variable that already exists. Calling `next-mode:` from the prompt right now advances `mode` from `0` to `1` and prints `mode:1`.

## Use `here` for temporary locals

Now write `step`, which runs on every timer tick and decides whether to toggle the LED (or print a beat marker on LED-less boards):

```frothy
step is fn [
  set ticks to ticks + 1
  here slow? is mode = 1 and (ticks % 5) = 0
  if slow? or mode = 2 [
    led.toggle:               -- or print.value: "beat", mode
  ] else if mode = 0 [
    led.off:                  -- omit if you have no onboard LED
  ]
]
```

`here slow? is ...` declares a lexical local that only lives until the closing `]` of `step`. Inside a block, `slow? is ...` means the same thing, though writing `here` makes it obvious at a glance that you are creating a local rather than modifying a top-level variable.

## Register two events in two functions

Frothy allows one event body per function definition, so give the timer and the button each their own small setup function:

```frothy
watch-timer is fn [
  every 120 [ step: ]
]

-- On RP2040 without an external switch, omit watch-button and call
-- next-mode: at the prompt instead.
watch-button is fn [
  on $boot_button falling debounce 25 [
    next-mode:
  ]
]

watch-timer:
watch-button:
```

`on $boot_button falling debounce 25` watches for the high-to-low transition when you press the button and ignores mechanical contact bounce for 25 ms.

Tap the **BOOT** button a few times (or send `next-mode:` at the prompt) and check `events`:

```repl
! mode:1                      -- press 1: slow blink
! mode:2                      -- press 2: fast blink
! mode:0                      -- press 3: off
> presses                     -- read the top-level counter live
3
ok
> events                      -- both event bindings are active
every 120
on falling 0 debounce 25
ok
```

## Change behavior while keeping state

Because event bodies cannot capture locals from the function that registered them, routing both events through separate top-level functions (`step:` and `next-mode:`) gives you a useful property: you can redefine `step` while the controller is running without losing `presses` or re-registering either event.

Try adding a fourth "double-tap" mode by sending these two updated blocks live while `every 120` keeps firing (in the browser editor, run each whole block from its opening line with **Run Line** rather than **Run File** on `main.fr`, because running `main.fr` sends `clear` first and resets your counters):

```frothy
next-mode is fn [
  set presses to presses + 1
  set mode to (mode + 1) % 4
  print.value: "mode", mode
]

step is fn [
  set ticks to ticks + 1
  here phase is ticks % 6
  if mode = 1 and (ticks % 5) = 0 [
    led.toggle:               -- or print.value: "beat", mode
  ] else if mode = 2 [
    led.toggle:
  ] else if mode = 3 and phase < 2 [
    led.toggle:
  ] else if mode = 0 [
    led.off:                  -- omit if you have no onboard LED
  ]
]
```

Check `presses` afterward: it kept counting right where you left off.

For full details on cooperative event dispatch, queue overflow, and the 16-binding limit, see [Events](/reference/modules/events/) and [GPIO & ADC](/reference/modules/gpio/). Keep this controller loaded (or clean it up later), because Chapter 3 makes it survive unplugging and walks through safe-boot recovery.
