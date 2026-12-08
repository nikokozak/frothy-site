---
title: "Events"
weight: 4
url: /reference/modules/events/
description: "Cooperative timer, GPIO-edge, and Wi-Fi lifecycle handlers that run while the prompt stays open."
icon: bell-ring
tags: [events, timers, gpio, wifi]
---

Events are how you keep hardware doing things without locking up the serial prompt inside a `forever` loop. Hardware timers and pin interrupts push lightweight candidates into a queue, and Frothy runs your handler code cooperatively at safe points on the main loop.

## Registering timers and buttons

Put event registrations inside a word rather than running them bare at the prompt, then call that word to arm them:

```frothy
start-ticks is fn [
  every 1000 [ print: "tick\n" ]
]

stop-later is fn [
  after 10000 [ led.off: ]
]

watch-button is fn [
  on $boot_button falling debounce 25 [
    led.toggle:
  ]
]

start-ticks:
stop-later:
watch-button:
```

`every` fires repeatedly until cancelled. `after` removes itself right before its body runs. GPIO handlers accept `rising`, `falling`, or `changes`, with an optional `debounce <ms>` filter. The runtime allows one event body per definition, so give each source its own small setup word.

## Event forms

| Form | Identity | Behavior |
| --- | --- | --- |
| [`every ms [body]`](/reference/words/#every) | kind + period | Repeats until cancelled or cleared |
| [`after ms [body]`](/reference/words/#after) | kind + delay | Fires once, then clears itself |
| [`on pin edge [body]`](/reference/words/#on) | GPIO pin | Runs on the selected edge |
| [`on pin edge debounce ms [body]`](/reference/words/#on) | GPIO pin | Ignores edges inside the debounce window |
| [`on wifi.disconnected [body]`](/reference/words/#on) | Wi-Fi state | Fires after a working connection drops |
| [`on wifi.reconnected [body]`](/reference/words/#on) | Wi-Fi state | Fires when that dropped connection comes back |
| [`cancel ...`](/reference/words/#cancel) | source identity | Removes the matching registration |

## Cancelling and replacing

Cancel an event using the same identity you used to register it:

```frothy
cancel every 1000
cancel after 10000
cancel $boot_button
cancel wifi.disconnected
cancel wifi.reconnected
```

For timers, both the kind and the millisecond number are part of the identity (`every 1000` and `after 1000` are two separate bindings). For GPIO, the pin alone is the identity: registering a new edge handler on the same pin replaces the old one, and `cancel pin` removes it regardless of edge or debounce. Each Wi-Fi event kind holds one binding.

A board holds up to 16 event bindings at once. Re-registering an existing identity replaces it in place without using another slot. Check `events` to list active bindings and `mem events` to see how many slots are left.

## Scope rules

Event bodies don't capture parameters or `here` locals from the word that registered them. Keep state in top-level slots and call top-level words from the handler:

```frothy
presses is 0

count-press is fn [
  set presses to presses + 1
]

arm-button is fn [
  on $boot_button falling debounce 25 [ count-press: ]
]
```

Calling a separate top-level word like `count-press:` inside the event body also means you can redefine `count-press` live later without re-registering the event.

## Safe-point dispatch and `! ` output

Interrupts and hardware timers only enqueue a small candidate record — they never run Frothy bytecode inside an ISR. Frothy drains that queue and runs handlers at safe points: between statements, at loop back-edges, and on word returns. Handlers never preempt one another recursively. That also means a long blocking operation (like a big `wait:` or a slow network call) delays queued events until it finishes.

Anything an event prints shows up asynchronously prefixed with `! ` so you (and host tools) can tell it apart from foreground prompt output:

```text
! tick
```

If events arrive faster than the main loop drains them and the hardware queue overflows, Frothy prints `! events dropped: N`. Keep event bodies short and quick.

## Wi-Fi drop and reconnect events

Register Wi-Fi handlers before calling `wifi.connect:`:

```frothy
watch-wifi-down is fn [
  on wifi.disconnected [ print: "wifi down\n" ]
]

watch-wifi-up is fn [
  on wifi.reconnected [ print: "wifi back\n" ]
]

watch-wifi-down:
watch-wifi-up:
wifi.connect:
```

The very first successful connection does not fire `wifi.reconnected` — these two events track drops and recoveries *after* the board already got an IP address. See [Wi-Fi, HTTP & TCP](/reference/modules/wifi/) for reconnection behavior.

## RP2040 caveats

Both the Nano RP2040 Connect and XIAO RP2040 support timer and GPIO events, and the Nano also supports Wi-Fi events over its NINA radio (the XIAO RP2040 has no radio).

One RP2040 hardware quirk: writing flash during `save` disables interrupts while each flash sector erases and programs. Timers can fire slightly late during `save`, and fast GPIO edges can be missed while flash is writing. Don't call `save` in the middle of catching critical pulses.

## Persistence

`save` stores active event registrations as part of your overlay, `restore` re-arms them automatically, and `clear` or `dangerous.wipe` tears them down. Run `events` after a reboot or restore to confirm what's live.

Events are meant for human-scale timing (tens of milliseconds and up). If you need sub-microsecond capture or pulse generation, use [Digital Signals](/reference/modules/signals/).
