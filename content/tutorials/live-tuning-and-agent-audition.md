---
title: "Live Tuning and AI Candidate Audition"
weight: 1
description: "Run a live signal loop, chart it in Plot, drag integer sliders in Controls, and A/B test AI-proposed code in RAM."
---

This walkthrough ties together the pieces that actually separate Frothy from an ordinary compile-and-flash workflow: live redefinition, zero-boilerplate plotting, RAM sliders, and auditioning AI-proposed code on real hardware without touching flash. You only need a flashed ESP32 or RP2040 board and the [browser editor](https://app.frothy.dev/editor) (steps 1 through 4 also work from any serial terminal).

## 1. Start a live signal loop

Connect your board and run this program. It computes a small bitwise envelope and prints named samples with `print.value:` every 100 ms:

```frothy
accent is 24
step is 0

to voice with s, env [
  (env >> 1) + ((s & 1) * accent)
]

tick is fn [
  here level is voice: step, (step & 15) * 8
  print.value: "level", level
  set step to (step + 1) & 31
]

run-loop is fn [
  every 100 [ tick: ]
]

run-loop:
```

`level:0`, `level:24`, and the rest of the sequence start streaming over USB serial while the prompt stays open. `print.value:` formats straight to the serial port without creating a `Text` or `Bytes` value, so you can leave it running all afternoon without filling any tables.

## 2. Open Plot

In the browser editor, open **Plot** beside **Output** (or click the **Plot** helper next to the `print.value:` line). It picks up the `level` label automatically and starts drawing the trace with live min, max, mean, and sample count readouts.

## 3. Attach a live slider

Click **Tune** on `accent is 24` (or open **Controls** beside **Plot**) and drag the slider while watching the graph. Every move sends `set accent to <int>` straight into the board's RAM slot. The timer doesn't pause and `step` keeps counting where it was.

From a terminal, `set accent to 80` does the exact same thing.

## 4. Redefine the math while it runs

Change `voice` to kick harder on every fourth step and send just that word (**Run Line**, or paste it at the prompt):

```frothy
to voice with s, env [
  here boost is if (s & 3) = 0 [ accent * 2 ] else [ 0 ]
  (env >> 1) + boost
]
```

Watch **Plot** reshape itself on the very next 100 ms tick. Nothing reboots, and `step` never loses its place.

## 5. Pair an AI agent and audition Candidate B

1. Click **Agent** in the editor header to generate a project-scoped pairing token and turn on **Observe** and **Controls and Candidate B**.
2. Point a local CLI or MCP client at `tools/frothy-agent/frothy-agent.mjs`:

```sh
export FROTHY_AGENT_URL='http://localhost:4000/api/agent/call'
export FROTHY_AGENT_TOKEN='<token-from-editor>'

node tools/frothy-agent/frothy-agent.mjs observe
node tools/frothy-agent/frothy-agent.mjs propose \
  --summary "Alternating triangle-step envelope" \
  --form 'to voice with s, env [ ((s & 7) * accent) >> 1 ]'
```

3. The editor shows the proposal as an inline diff in the Audition bar without executing it. Flip between **B: Candidate** and **A: Current** to compare both waveforms live in **Plot**.
4. Click **Keep B** to write the new `voice` into your `.fr` file, or **Discard** to put Candidate A right back in RAM.

## 6. Commit to flash when you're happy with it

Agents can't write to flash; only you can. Stop the timer with `cancel every 100`, or wire `run-loop:` into `boot` and run `save` at the prompt:

```frothy
boot is fn [ run-loop: ]
save
```
