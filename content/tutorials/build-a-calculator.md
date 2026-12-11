---
title: "Build a Calculator"
weight: 6
description: "Build a small interactive calculator with top-level state, small functions, and swappable operations."
---

This exercise runs in the [browser editor](https://app.frothy.dev/editor) via **Run in browser**, on any connected board, or on the local host build without external wiring, so you can focus on top-level variables, small functions, and live redefinition.

## State

Start with two top-level variables:

```frothy
calc.current is 0
calc.memory is 0
```

Because both are live immediately, you can inspect them at any time:

```frothy
see calc.current
see calc.memory
```

## Basic operations

Define small functions that update `calc.current`:

```frothy
to calc.enter with n [
  set calc.current to n
]

to calc.add with n [
  set calc.current to calc.current + n
]

to calc.sub with n [
  set calc.current to calc.current - n
]

to calc.mul with n [
  set calc.current to calc.current * n
]
```

Run a short sequence to verify them:

```frothy
calc.enter: 10
calc.add: 5
calc.mul: 3
calc.current
```

That returns `45`.

## Guarding division

Dividing by zero normally throws `bad value (3)` and returns to the prompt, so checking for zero explicitly lets `calc.current` stay unchanged:

```frothy
to calc.div with n [
  if n = 0 [
    "division by zero"
  ] else [
    set calc.current to calc.current / n
    calc.current
  ]
]
```

If you test both cases, `calc.current` stays `5` after the zero division:

```frothy
calc.enter: 10
calc.div: 2
calc.div: 0
```

## Memory

Add store, recall, and clear:

```frothy
calc.store is fn [
  set calc.memory to calc.current
]

calc.recall is fn [
  set calc.current to calc.memory
  calc.current
]

calc.clear is fn [
  set calc.current to 0
  set calc.memory to 0
]
```

Running this sequence stores `42`, clears the display without erasing memory, and recalls `42` (calling `calc.clear:` instead zeroes both `calc.current` and `calc.memory`):

```frothy
calc.enter: 21
calc.mul: 2
calc.store:
calc.enter: 0
calc.recall:
```

## Swapping an operation live

Because functions are values and calls look up top-level names dynamically, you can bind a name like `calc.op` to one function, call it from `calc.apply`, and rebind `calc.op` later without touching `calc.apply`:

```frothy
calc.op is calc.add

to calc.apply with n [
  calc.op: n
  calc.current
]

calc.apply: 8

calc.op is calc.mul
calc.apply: 4
```

When `calc.op` changes, `calc.apply` immediately calls the new operation on the next invocation. Calls always name a top-level function, because Frothy does not dynamically invoke a `Code` value stored in a parameter or local.

## Save a checkpoint

Once the functions behave the way you want, commit them with `save`:

```frothy
save
```

After saving, if you experiment with new functions or break `calc.div`, running `restore` brings this saved version back. On a board that copy lives in flash across reboots; in **Run in browser** mode it stays in session RAM until you disconnect or reload the page.
