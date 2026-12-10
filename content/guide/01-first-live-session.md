---
title: "1. First Live Session"
weight: 1
aliases:
  - /tutorials/blink-an-led/
description: "Connect to a flashed board, read error carets and notices, pace a short sequence, start a periodic heartbeat, and redefine it live without resetting."
---

Before building anything larger, it helps to feel how a Frothy prompt behaves: how you send expressions, what happens when you make a mistake, and how replacing a function updates a timer that is already running.

If your board doesn't have Frothy flashed yet, follow step 1 of [Get Started](/start/) (either the [browser flasher](https://app.frothy.dev/flash) or `frothy flash`), then come back here with the board plugged in over USB.

## Connect to the prompt

Pick whichever interface you prefer for this walkthrough:

- **Browser editor (recommended):** Open [app.frothy.dev/editor](https://app.frothy.dev/editor) in Chrome, Edge, or Opera and click **Connect**. You can run the line or block under your cursor with **Run Line** (`Cmd/Ctrl+Enter`), and break out of running code with **Interrupt**.
- **Terminal:** Run `frothy connect` (or open any serial terminal at 115200 8N1). Press Enter after each line, and press Ctrl-C to interrupt running code without closing the port.

Start with a quick calculation and two intentional mistakes so you see how the board answers back:

```repl
> 2 + 3                       -- evaluate an expression
5
ok
> led.togle:                  -- typo in a function name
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

When a line fails to parse or resolve, the board echoes the line with carets under the token that failed and returns straight to a working prompt. Notice `102` is a reminder rather than an error: leaving off `:` reads a function's value instead of calling it, so the line still completes with `ok`.

Notice that the firmware message calls `led.on` a "word." Frothy borrows that term from Forth for named definitions on the chip, which is why firmware notices and the `words` command use it. Throughout the rest of this site we call them functions, and you can read "function" and "word" interchangeably.

## Toggle an output, then pace a sequence

If your board has an onboard LED (all supported boards except the NodeMCU ESP-32S and XIAO ESP32C3), test direct control at the prompt first by sending each line by itself:

```repl
> led.on:                     -- turns the LED on right away
ok
> led.off:                    -- turns it off when you send it
ok
```

`led.on:` and `led.off:` read your board's `$led_builtin` pin and `$led_active_level` polarity automatically, so they work the same whether the onboard LED is wired active-high or active-low.

When you type those lines one by one, your own typing provides the pause between them. As soon as you ask the board to run several steps by itself, the CPU executes them back-to-back in microseconds, so an on/off transition finishes faster than your eye can see. That is what `wait:` is for. Send this `repeat` block as one form so the chip runs three visible flashes on its own:

```frothy
repeat 3 [
  led.on:
  wait: 150
  led.off:
  wait: 150
]
```

In the browser editor, place your cursor anywhere on that block and press **Run Line** (`Cmd/Ctrl+Enter`). If you are typing straight into a serial terminal, separate statements on one line with semicolons instead:

```frothy
repeat 3 [ led.on: ; wait: 150 ; led.off: ; wait: 150 ]
```

If your board has no onboard LED (`$led_builtin` is `nil`), run the same timed loop with `print.value:` to watch three uptime timestamps arrive 150 ms apart before `ok` prints (or wire an external LED and resistor to a spare pin such as pin `4` and use `gpio.output: 4`, `gpio.high: 4`, and `gpio.low: 4`):

```repl
> repeat 3 [ print.value: "ms", millis: ; wait: 150 ]
ms:14203
ms:14353
ms:14503
ok
```

Pay attention to one detail: while `repeat` ran through those `wait: 150` pauses, the prompt waited until the entire block finished before printing `ok`. You could not send another line until it completed.

## Start a periodic heartbeat

To keep blinking in the background without locking up the prompt, define small functions and let an `every` timer call them while the prompt stays open:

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

Look closely at `beat is fn [ ... ]` and `start is fn [ ... ]`. Because functions are values stored under top-level names just like `rate is 500`, zero-parameter definitions use `name is fn [ ... ]`. Always put `every` inside a setup function like `start` rather than running it bare at the prompt.

As soon as `start:` runs, the prompt returns `ok` immediately while the onboard LED begins toggling twice a second and asynchronous `! ` lines appear on the serial line every 500 ms:

```repl
! ms:14203                    -- async output from every 500
! ms:14703
! ms:15203
```

## Redefine `beat` while the timer keeps running

Now change what the heartbeat does without stopping the timer, editing a whole file, or resetting the board. First define a small helper that takes a parameter (parameterized functions use `to name with ... [ ... ]` to avoid stacking `is fn with`, though both spellings compile to the exact same thing), then replace `beat` in place:

```frothy
-- Parameterized functions use "to name with ... [ ... ]".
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

Frothy resolves top-level function names dynamically on every call, so `every 500` keeps calling `beat` and the heartbeat switches to a double pulse on the next 500 ms tick with no reset and no re-registration.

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
