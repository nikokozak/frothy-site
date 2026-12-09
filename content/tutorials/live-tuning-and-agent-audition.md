---
title: "Live Tuning and AI Candidate Audition"
weight: 1
description: "Run a live signal loop, chart it in Plot, drag integer sliders in Controls, and A/B test AI-proposed code in RAM."
---

This walkthrough puts a running board together with live redefinition, the browser editor's **Plot** and **Controls** panels, and local AI agent pairing. You need a flashed ESP32 or RP2040 board and the [browser editor](https://app.frothy.dev/editor) (steps 1 through 4 also work from any serial terminal).

## 1. Start a live signal loop

Connect your board and run this program, which computes a small bitwise envelope and prints named samples with `print.value:` every 100 ms:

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

`level:0`, `level:24`, and the rest of the sequence start streaming over USB serial while the prompt stays open. Because `print.value:` writes directly to serial without creating `Text` or `Bytes` objects, the loop can run indefinitely without filling any memory tables.

## 2. Open Plot

In the browser editor, open **Plot** beside **Output** (or click the **Plot** button next to the `print.value:` line). It detects the `level` label automatically and draws the trace with live min, max, mean, and sample count readouts.

## 3. Attach a live slider

Click **Tune** on `accent is 24` (or open **Controls** beside **Plot**) and drag the slider while watching the graph. Each move sends `set accent to <int>` into RAM while the timer keeps running and `step` keeps counting from where it was.

From a terminal, sending `set accent to 80` updates the same variable directly.

## 4. Redefine the math while it runs

Change `voice` to add a stronger accent on every fourth step and send only that word (**Run Line**, or paste it at the prompt):

```frothy
to voice with s, env [
  here boost is if (s & 3) = 0 [ accent * 2 ] else [ 0 ]
  (env >> 1) + boost
]
```

**Plot** changes shape on the next 100 ms tick while the board stays running and `step` keeps its current value.

## 5. Pair an AI agent and audition Candidate B

1. Click **Agent** in the editor header to generate a project-scoped pairing token and enable **Observe** and **Controls and Candidate B**.
2. Point a local CLI or MCP client at `tools/frothy-agent/frothy-agent.mjs`:

```sh
export FROTHY_AGENT_URL='http://localhost:4000/api/agent/call'
export FROTHY_AGENT_TOKEN='<token-from-editor>'

node tools/frothy-agent/frothy-agent.mjs observe
node tools/frothy-agent/frothy-agent.mjs propose \
  --summary "Alternating triangle-step envelope" \
  --form 'to voice with s, env [ ((s & 7) * accent) >> 1 ]'
```

3. The editor shows the proposal as an inline diff in the Audition bar without executing it yet, so you can switch between **B: Candidate** and **A: Current** to compare both waveforms live in **Plot**.
4. Click **Keep B** to write the new `voice` into your `.fr` file, or **Discard** to put Candidate A back in RAM.

## 6. Commit to flash

Because agent requests cannot write to flash, saving happens from your own prompt. You can stop the timer with `cancel every 100`, or put `run-loop:` in `boot` and run `save`:

```frothy
boot is fn [ run-loop: ]
save
```
