---
title: "Advent of Code: Safe Dial"
weight: 10
description: "Solve a rotation puzzle with fixed Cells storage, wrap-around math, and inspectable top-level state."
advanced: true
---

This is a small pure-language puzzle you can run on a connected board or the local host build. It exercises fixed-size `Cells`, wrap-around math, and keeping state visible while you debug.

You have a dial numbered `0` through `99` starting at `50`, and a list of signed turns (negative turns left, positive turns right). Count how many turns land dead on `0`.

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

Frothy's `%` operator (and `wrap:`) uses C-style truncating remainder, so `-1 % 100` evaluates to `-1` rather than `99`. For a circular dial that goes negative, normalize negative remainders back into `0..99`:

```frothy
to dial.wrap with n [
  here r is n % 100
  if r < 0 [ r + 100 ] else [ r ]
]
```

Check a few edge cases at the prompt:

```frothy
dial.wrap: -1
dial.wrap: 100
dial.wrap: 137
```

Those return `99`, `0`, and `37`.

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

On the sample input, the result is `2`: `-50` lands on `0`, `+1` steps to `1`, and `-1` lands on `0` again.

## Debugging in place

Because the moving parts live in top-level variables, you can single-step with `dial.step:` and inspect any piece along the way:

```frothy
see dial.position
see dial.hits
see dial.turns
```

Keeping each helper focused on one thing — wrap a number, apply one turn, loop over the array — makes it easy to redefine a single piece without rewriting the rest.
