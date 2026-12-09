---
title: "1. First Live Session"
weight: 1
aliases:
  - /tutorials/blink-an-led/
description: "Connect to a flashed board, read error carets and notices, start a periodic heartbeat, and redefine it live without resetting."
---

Before building anything larger, it helps to feel how a Frothy prompt behaves: how you send expressions, what happens when you make a mistake, and how replacing a word updates a timer that is already running.

If your board doesn't have Frothy flashed yet, follow step 1 of [Get Started](/start/) (either the [browser flasher](https://app.frothy.dev/flash) or `frothy flash`), then come back here with the board plugged in over USB.

## Connect to the prompt

Pick whichever interface you prefer for this walkthrough:

- **Browser editor:** Open [app.frothy.dev/editor](https://app.frothy.dev/editor) in Chrome, Edge, or Opera and click **Connect**. You can run the line or form under your cursor with **Run Line** (`Cmd/Ctrl+Enter`), and break out of running code with **Interrupt**.
- **Terminal:** Run `frothy connect` (or open any serial terminal at 115200 8N1). Press Enter after each line, and press Ctrl-C to interrupt running code without closing the port.

Start with a quick calculation and two intentional mistakes so you see how the board answers back:

```repl
> 2 + 3                       -- evaluate an expression
5
ok
> led.togle:                  -- typo in a word name
error: not found (7)
name: led.togle
source: led.togle:
        ^^^^^^^^^
> led.on                      -- forgot the trailing colon
notice: word not called (102)
detail: led.on is a word -- write led.on: to call it
code 5
ok
```

When a line fails to parse or resolve, the board echoes the line with carets under the token that failed and returns straight to a working prompt. Notice `102` is a reminder rather than an error: leaving off `:` reads a word's value instead of calling it, so the line still completes with `ok`.

## Toggle an output by hand

If your board has an onboard LED (all supported boards except the NodeMCU ESP-32S and XIAO ESP32C3), send these three lines one at a time:

```frothy
led.on:
wait: 200
led.off:
```

`led.on:` and `led.off:` read your board's `$led_builtin` pin and `$led_active_level` polarity automatically, so they work the same whether the onboard LED is wired active-high or active-low.

If your board has no onboard LED (`$led_builtin` is `nil`), you have two easy paths for the rest of this chapter: wire an external LED and resistor to a spare GPIO pin (for example pin `4`, using `gpio.output: 4`, `gpio.high: 4`, and `gpio.low: 4`), or leave out the `led.*` lines in the timer below and watch the live `print.value:` serial ticks instead.

## Start a periodic heartbeat

Rather than trapping the board inside a blocking `forever` loop, define small words and let an `every` timer call them in the background while the prompt stays open:

```frothy
rate is 500

beat is fn [
  led.toggle:                 -- omit if no onboard LED
  print.value: "ms", millis:  -- stream uptime to serial and Plot
]

start is fn [
  every rate [ beat: ]
]

start:
```

Look closely at `beat is fn [ ... ]` and `start is fn [ ... ]`. Because words are values stored under top-level names just like `rate is 500`, zero-parameter definitions use `name is fn [ ... ]`. Always put `every` inside a setup word like `start` rather than running it bare at the prompt.

As soon as `start:` runs, the onboard LED begins toggling twice a second and asynchronous `! ` lines appear on the serial line every 500 ms:

```repl
! ms:14203                    -- async output from every 500
! ms:14703
! ms:15203
```

## Redefine `beat` while the timer keeps running

Now change what the heartbeat does without stopping the timer, editing a whole file, or resetting the board. First define a small helper that takes a parameter (parameterized words use `to name with ... [ ... ]` to avoid stacking `is fn with`, though both spellings compile to the exact same thing), then replace `beat` in place:

```frothy
-- Parameterized words use "to name with ... [ ... ]".
to pulse with ms [
  led.on:                     -- omit if no onboard LED
  wait: ms
  led.off:
  print.value: "ms", millis:
]

-- Replaces beat in RAM while every 500 keeps running.
beat is fn [
  pulse: 40
  wait: 60
  pulse: 40
]
```

Because `pulse` logs uptime on every call, boards without an onboard LED see the same double-pulse rhythm directly on serial (two `! ms:` lines 100 ms apart, then a pause) even with the `led.*` lines removed.

Frothy resolves top-level word names dynamically on every call, so `every 500` keeps calling `beat` and the heartbeat switches to a double pulse on the next 500 ms tick with no reset and no re-registration.

## Inspect the live board and stop the timer

Ask the board what it currently holds:

```repl
> see beat                    -- print reconstructed source
overlay code                  -- your live user definition
to beat [ pulse: 40 ; wait: 60 ; pulse: 40 ]
ok
> events                      -- list active timers and handlers
every 500
ok
> cancel every 500            -- stop the timer
ok
```

Notice that `see beat` prints `to beat [ ... ]` even though you defined it with `beat is fn [ ... ]`, because `to` is the single uniform format `see` renders back. You can also run `words` anytime to see every built-in and user-defined name on the chip.

For the full rules on prompt behavior, error carets, and interrupts, see [Prompt, Errors, and Recovery](/reference/device/interactive-profile/). Next, we will add state and a button handler so the board responds to input while timers keep running.
