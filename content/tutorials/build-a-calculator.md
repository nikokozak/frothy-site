---
title: "Build a Calculator"
weight: 6
description: "Build a small interactive calculator with top-level state, small words, and swappable operations."
---

No breadboard needed here — this runs on any connected board or on the local host build. It's a quick way to get comfortable with Frothy's top-level slots, small words, and live rebinding without wiring getting in the way.

## State

Start with two top-level slots:

```frothy
calc.current is 0
calc.memory is 0
```

Both live in the overlay right away, so you can inspect them at any point:

```frothy
see calc.current
see calc.memory
```

## Basic operations

Write small words that update `calc.current`:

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

Try a short chain:

```frothy
calc.enter: 10
calc.add: 5
calc.mul: 3
calc.current
```

You get `45`.

## Guarding division

Dividing by zero normally throws `bad value (3)` and drops back to the prompt. Here we check for zero explicitly so `calc.current` stays untouched:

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

Test both paths:

```frothy
calc.enter: 10
calc.div: 2
calc.div: 0
```

`calc.current` stays `5`.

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

Run through them:

```frothy
calc.enter: 21
calc.mul: 2
calc.store:
calc.clear:
calc.recall:
```

That gives back `42`.

## Swapping an operation through a slot

Words in Frothy are values too, and calls resolve through top-level slots. You can bind a slot like `calc.op` to one word, call it from another word, and rebind `calc.op` later without touching the caller:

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

`calc.apply` doesn't need to be redefined when `calc.op` changes — it goes through the slot on every call. (Calls always name a top-level slot; Frothy doesn't call a `Code` value stored in a parameter or local.)

## Save a checkpoint

Once it behaves the way you want:

```frothy
save
```

Now you can poke at new words or change `calc.div`, and `restore` will bring this version right back.
