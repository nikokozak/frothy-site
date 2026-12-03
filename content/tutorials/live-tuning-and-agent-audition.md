---
title: "Live Tuning and AI Candidate Audition"
weight: 1
description: "Start a running waveform generator, chart it in Plot, tune slots with live sliders, and audition AI-proposed Candidate B code in RAM with no reset."
---

This walkthrough demonstrates the full Frothy workflow: live redefinition, zero-boilerplate plotting, live integer sliders, and safe human-AI iteration in RAM. It needs only a flashed ESP32 or RP2040 board and the [browser editor](https://app.frothy.dev/editor) (or any serial terminal for steps 1 to 3).

## 1. Start A Live Signal Loop

Connect your board and run this program. It computes a small bitwise envelope and emits named samples with `print.value:` every 100 ms:

```frothy
accent is 24
step is 0

to voice with s, env [
  (env >> 1) + ((s & 1) * accent)
]

to tick [
  here level is voice: step, (step & 15) * 8
  print.value: "level", level
  set step to (step + 1) & 31
]

to run-loop [
  every 100 [ tick: ]
]

run-loop:
```

The prompt stays free while `level:0`, `level:24`, and later samples stream over USB serial. `print.value:` writes directly to serial with no Text or Bytes allocation, so the loop runs indefinitely.

## 2. Chart The Signal In Plot

In the browser editor, select **Plot** beside **Output** (or click the **Plot** helper on the `print.value:` line). The chart immediately discovers the `level` trace and plots each incoming sample with live minimum, maximum, mean, and count readouts.

## 3. Attach A Live Control Slider

Select **Tune** on `accent is 24` (or open **Controls** beside **Plot**). Drag the slider while watching **Plot**. Each change sends `set accent to <int>` directly to the board's RAM slot. The timer never pauses and `step` never resets.

In a terminal session, run `set accent to 80` to achieve the same live change.

## 4. Redefine Logic While The Loop Runs

Change `voice` to add a sharper accent every fourth step and send only that word (**Run Line** or paste at the prompt):

```frothy
to voice with s, env [
  here boost is if (s & 3) = 0 [ accent * 2 ] else [ 0 ]
  (env >> 1) + boost
]
```

Watch the plotted waveform change shape on the next 100 ms tick. `step` keeps counting from its current position.

## 5. Pair An AI Agent And Audition Candidate B

1. Select **Agent** in the editor header to generate a pairing token and enable **Observe** and **Controls and Candidate B**.
2. Point your local CLI or MCP agent at `tools/frothy-agent/frothy-agent.mjs`:

```sh
export FROTHY_AGENT_URL='http://localhost:4000/api/agent/call'
export FROTHY_AGENT_TOKEN='<token-from-editor>'

node tools/frothy-agent/frothy-agent.mjs observe
node tools/frothy-agent/frothy-agent.mjs propose \
  --summary "Alternating triangle-step envelope" \
  --form 'to voice with s, env [ ((s & 7) * accent) >> 1 ]'
```

3. The editor displays the inline diff in the Audition bar without running it. Select **B: Candidate** and **A: Current** to compare both waveforms live in **Plot**.
4. Select **Keep B** to write the new `voice` word into your `.fr` file, or **Discard** to restore Candidate A in RAM.

## 6. Commit To Flash When Satisfied

Only a human at the prompt can persist to flash. Stop the timer with `cancel every 100`, or register `run-loop:` inside `boot` and run `save`:

```frothy
to boot [ run-loop: ]
save
```
