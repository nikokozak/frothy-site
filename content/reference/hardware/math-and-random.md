---
title: "Math & Random"
weight: 5
url: /reference/modules/math-and-random/
description: "Integer scaling, clamping, floor square roots, wrapping, and deterministic pseudo-random numbers."
icon: calculator
tags: [math, random, integers]
---

Because Frothy doesn't have floating-point numbers, you end up scaling raw ADC counts, clamping ranges, and taking integer roots constantly. These base-image words cover the common cases cleanly.

## Scaling a sensor reading

```frothy
raw is adc.read: $a0
percent is map: raw, 0, 4095, 0, 100
limited is clamp: percent, 10, 90
```

## Word list

| Word | Result | What it does |
| --- | --- | --- |
| [`abs`](/reference/words/#abs) | `Int` | Absolute value |
| [`min`](/reference/words/#min) | `Int` | Smaller of two integers |
| [`max`](/reference/words/#max) | `Int` | Larger of two integers |
| [`clamp`](/reference/words/#clamp) | `Int` | Clamp `x` into `[lo, hi]` |
| [`map`](/reference/words/#map) | `Int` | Linear remap between two ranges (truncating integer division) |
| [`mod`](/reference/words/#mod) | `Int` | C-style truncating remainder |
| [`sqrt`](/reference/words/#sqrt) | `Int` | Floor integer square root (`x >= 0`) |
| [`wrap`](/reference/words/#wrap) | `Int` | Remainder, or `0` if size `<= 0` |
| [`sign`](/reference/words/#sign) | `Int` | Returns `-1`, `0`, or `1` |
| [`random.next`](/reference/words/#random-next) | `Int` | Next nonnegative pseudo-random integer |
| [`random.below`](/reference/words/#random-below) | `Int` | Random integer in `[0, limit)` |
| [`random.seed`](/reference/words/#random-seed) | `nil` | Seed the PRNG |
| [`random.chance?`](/reference/words/#random-chance) | `Bool` | True with probability `num / den` |
| [`random.percent?`](/reference/words/#random-percent) | `Bool` | True `p` percent of the time |

## Bounds and remapping

```frothy
min: 4, 9
max: 4, 9
clamp: 120, 0, 100
map: 2048, 0, 4095, 0, 100
```

`clamp` throws an error if `lo > hi`. `map` handles both ascending and descending output ranges, rejects a zero-width input range (`in_lo = in_hi`), truncates toward zero (plain integer division), and throws `out of range (1)` if the result overflows 31-bit signed integers.

One edge case on `abs`: taking `abs:` of the single most-negative integer (`-1073741824`) raises `out of range (1)` because `+1073741824` doesn't fit in 31-bit signed two's complement.

## Remainders, wrapping, and roots

```frothy
mod: 37, 10        -- 7
mod: -3, 10        -- -3
wrap: 37, 10       -- 7
sign: -20          -- -1
sqrt: 80           -- 8
```

`mod` matches `%`: C-style truncating remainder, and `0` as a divisor throws `bad value (3)`. `wrap` is just a small Frothy helper (`if size <= 0 [ 0 ] else [ value % size ]`), so watch out — it does *not* turn negative numbers into positive circular indexes (if you need true Euclidean wrap-around for negative inputs, add `size` when the remainder is below zero). `sqrt` returns the floor root and rejects negative numbers.

## Deterministic pseudo-random numbers

```frothy
random.seed: 12345
first is random.next:
1 + random.below: 6
coin? is random.percent?: 50
```

This is a small deterministic PRNG — fine for generative patterns, jitter, or repeatable tests, and definitely not cryptographic. Setting the same seed reproduces the exact same sequence.

`random.below` requires a positive limit. For quick probability checks:

```frothy
random.chance?: 1, 4
random.percent?: 25
```

`random.chance?` returns `false` if the denominator isn't positive. `random.percent?` is ordinary Frothy code and doesn't clamp inputs outside `0..100`.
