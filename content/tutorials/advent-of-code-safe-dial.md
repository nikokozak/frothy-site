---
title: "Advent of Code: Safe Dial"
weight: 10
description: "Solve a rotation puzzle with fixed Cells storage, wrap-around math, and inspectable top-level state."
advanced: true
---

This puzzle runs in the [browser editor](https://app.frothy.dev/editor) via **Run in browser**, on any connected board, or on the local host build and works through fixed-size `Cells`, wrap-around math, and inspecting top-level state while debugging.

A dial numbered `0` through `99` starts at `50`, and a list of signed turns moves it left (negative) or right (positive). The goal is to count how many turns land directly on `0`.

## Input

Store the turns in a `Cells` array:

```frothy
dial.turns is cells: 6
set dial.turns[0] to -50
set dial.turns[1] to 1
set dial.turns[2] to -1
set dial.turns[3] to 14
set dial.turns[4] to -20
set dial.turns[5] to 6

dial.count is 6
```

## Wrapping the dial

Because Frothy's `%` operator (and `wrap:`) uses C-style truncating remainder, `-1 % 100` evaluates to `-1` rather than `99`. For a circular dial that crosses below zero, shift negative remainders back into `0..99`:

```frothy
to dial.wrap with n [
  here r is n % 100
  if r < 0 [ r + 100 ] else [ r ]
]
```

These three checks return `99`, `0`, and `37`:

```frothy
dial.wrap: -1
dial.wrap: 100
dial.wrap: 137
```

## State and one step

Keep the position, hit counter, and index in top-level variables:

```frothy
dial.position is 50
dial.hits is 0
dial.index is 0

dial.step is fn [
  here turn is dial.turns[dial.index]
  set dial.position to dial.wrap: dial.position + turn
  when dial.position = 0 [
    set dial.hits to dial.hits + 1
  ]
  set dial.index to dial.index + 1
]
```

## Solve

Reset the state and walk through every turn:

```frothy
dial.solve is fn [
  set dial.position to 50
  set dial.hits to 0
  set dial.index to 0
  while dial.index < dial.count [
    dial.step:
  ]
  dial.hits
]

dial.solve:
```

On the sample input above, the answer is `3`: `-50` lands on `0`, `+1` steps to `1`, `-1` lands on `0` again, and `+14`, `-20`, `+6` wrap through `94` back to `0` on the final turn.

## Debugging in place

Because the state sits in top-level variables, you can single-step with `dial.step:` and check any variable with `see`:

```frothy
see dial.position
see dial.hits
see dial.turns
```

Splitting the program into small functions (`dial.wrap`, `dial.step`, `dial.solve`) also lets you fix one step at the prompt without rewriting the rest.
