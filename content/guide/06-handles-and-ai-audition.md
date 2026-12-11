---
title: "6. Handles and AI Audition"
weight: 6
aliases:
  - /tutorials/fade-an-led/
  - /tutorials/live-tuning-and-agent-audition/
description: "Drive a PWM channel, see notice 100 when saving a live handle, and pair a local AI agent to audition Candidate B code live in RAM."
---

Two core pieces remain: working with live peripheral `Handle` values (PWM, I2C, UART, TCP, and BLE all follow the same lifecycle), and pairing a local AI agent so it can observe your running board and propose **Candidate B** edits for you to audition in RAM.

## Open a live PWM handle

PWM switches a pin rapidly at a fixed frequency so your eye sees brightness. Frothy scales duty cycle from `0` (off) to `10000` (full on) on every board.

If your board has an onboard LED (`$led_builtin`), open a 1 kHz channel on it and test two brightness levels. (On NodeMCU ESP-32S or XIAO ESP32C3, wire an external LED and resistor to a free GPIO pin such as `4` and pass that pin number instead, or skip straight to the **Plot** section below where the same waveform runs without an LED.)

```frothy
led is pwm.open: $led_builtin, 1000
pwm.write: led, 2500
pwm.write: led, 7500
```

On boards whose built-in LED is wired active-low, larger duty values look dimmer rather than brighter.

While a pin holds an open PWM handle, Frothy blocks stray digital writes so `gpio.write:` cannot silently detach the timer:

```repl
> gpio.write: $led_builtin, 1 -- blocked while PWM owns the pin
error: busy: 13 (25)
detail: gpio.write argument 1 was rejected -- pin is in use by an open peripheral handle -- close it first
```

## See what `save` does with an open handle

Unlike integers, records, and buffers, a `Handle` points to live peripheral hardware that resets when power drops. Run `save` while `led` is still open to see how Frothy handles it:

```repl
> save
notice: saved; handle values stored as nil (100)
detail: 'led' was stored as nil - recreate it in boot so a reboot brings it back
ok
```

Your live session stays untouched (`led` still works and the LED stays lit), while the flash copy stores `nil` for `led` so rebooting never hands back a stale handle. The standard pattern for any peripheral (PWM, I2C, UART, TCP, or signal handles) is to persist the setup recipe inside `boot`:

```frothy
init-hw is fn [
  set led to pwm.open: $led_builtin, 1000
]
```

Then call `init-hw:` inside `boot` before starting your timers.

## Drive the output with a tunable waveform

Now connect the PWM handle to a live bitwise envelope that streams samples to **Plot** every 100 ms. If you are working without an LED, omit the `led` variable and the `pwm.write:` line; everything in **Plot**, **Controls**, and **Agent** works identically.

```frothy
accent is 24
step is 0

to voice with s, env [
  (env >> 1) + ((s & 1) * accent)
]

tick is fn [
  here level is voice: step, (step & 15) * 8
  print.value: "level", level
  pwm.write: led, clamp: level * 100, 0, 10000
  set step to (step + 1) & 31
]

run-loop is fn [ every 100 [ tick: ] ]
run-loop:
```

Open **Plot** in the [browser editor](https://app.frothy.dev/editor) to watch `level` stream, and click **Tune** on `accent is 24` to drag the spike height while both the graph and the LED brightness respond live.

## Pair a local AI agent and audition Candidate B

An AI model can inspect your live functions and **Plot** data, but it cannot look at the LED or judge how the hardware feels on the bench. Frothy keeps the agent working in RAM so you compare changes yourself before anything touches flash:

1. In the browser editor header, click **Agent**, generate a project-scoped pairing token, and enable **Observe** and **Controls and Candidate B**.
2. Download the standalone `frothy-agent.mjs` client (from the **Agent** popover or via `curl`), click **Copy shell exports** so `FROTHY_AGENT_URL` and `FROTHY_AGENT_TOKEN` match your open session, and run it with Node.js:

```sh
curl -fsSL https://app.frothy.dev/tools/frothy-agent.mjs -o frothy-agent.mjs
# Paste the output of "Copy shell exports" from the Agent popover:
export FROTHY_AGENT_URL='https://app.frothy.dev/api/agent/call'
export FROTHY_AGENT_TOKEN='<token-from-editor>'

node frothy-agent.mjs observe
node frothy-agent.mjs propose \
  --summary "Alternating triangle-step envelope" \
  --form 'to voice with s, env [ ((s & 7) * accent) >> 1 ]'
```

3. The editor does not run the proposed code automatically. It stages it as **Candidate B** in the Audition bar with an inline diff.
4. Click between **A: Current** and **B: Candidate** while `every 100` keeps firing. Watch both **Plot** and the LED switch waveforms immediately in RAM while `step` keeps counting.
5. Click **Keep B** to write the change into your `.fr` file, or **Discard** to put Candidate A back in RAM.

Every agent request is filtered in the browser so flash and wipe commands (`save`, `restore`, `clear`, `wipe-user`, `dangerous.wipe`) are always blocked on agent calls.

## Commit from your own prompt or tear down

If you want to keep the setup across reboots, wire both `init-hw:` (for the PWM handle) and `run-loop:` into `boot`, then run `save` yourself:

```repl
> boot is fn [ init-hw:; run-loop: ]
ok
> save                        -- writes led as nil; boot reopens it
notice: saved; handle values stored as nil (100)
detail: 'led' was stored as nil - recreate it in boot so a reboot brings it back
ok
```

When you are done experimenting, stop the timer and release the PWM handle cleanly:

```frothy
cancel every 100
pwm.close: led
set led to nil
```

## Where to go from here

You have now covered the full Frothy workflow: live redefinition, events, persistence and safe-boot recovery, **Plot** and **Controls**, `.fr` files, fixed data structures and buffers, hardware handles, and Candidate B audition.

- Explore specific peripherals in [Hardware Modules](/reference/modules/) (I2C, UART, 100 ns digital signals, Wi-Fi/HTTP/TCP, BLE, and deep sleep).
- Keep the [Function Catalog](/reference/words/) and [Error and Notice Codes](/errors/) handy as lookup references.
- Practice pure-language patterns in [Exercises](/tutorials/), or add external C drivers with [Libraries and Native C Functions](/reference/ffi/).
