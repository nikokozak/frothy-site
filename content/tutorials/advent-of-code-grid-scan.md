---
title: "Advent of Code: Grid Scan"
weight: 11
description: "Walk a 2D grid stored in flattened Cells with bounds checks and nested repeat loops."
advanced: true
---

This picks up from the safe-dial puzzle. Frothy doesn't have nested arrays, so a 2D grid lives in a single flat `Cells` block with a small `(x, y)` indexing helper.

Each cell holds `1` if it is occupied and `0` if it is empty. The goal is to count every occupied cell that has fewer than four occupied neighbors.

## Input

Set up a 4×4 sample grid:

```frothy
grid.w is 4
grid.h is 4
scan.grid is cells: 16

set scan.grid[0] to 0
set scan.grid[1] to 1
set scan.grid[2] to 0
set scan.grid[3] to 0

set scan.grid[4] to 1
set scan.grid[5] to 1
set scan.grid[6] to 0
set scan.grid[7] to 0

set scan.grid[8] to 0
set scan.grid[9] to 0
set scan.grid[10] to 0
set scan.grid[11] to 0

set scan.grid[12] to 0
set scan.grid[13] to 0
set scan.grid[14] to 0
set scan.grid[15] to 1
```

## Addressing and bounds

Map `(x, y)` into the flat index, and guard reads so checking off the edge of the board returns `0` instead of throwing an out-of-range error:

```frothy
to scan.index with x, y [
  y * grid.w + x
]

to scan.inBounds? with x, y [
  (x >= 0) and (x < grid.w) and (y >= 0) and (y < grid.h)
]

to scan.at with x, y [
  if scan.inBounds?: x, y [
    here i is scan.index: x, y
    scan.grid[i]
  ] else [
    0
  ]
]
```

## Counting neighbors

A cell only has eight neighbors. Writing out the eight calls directly is shorter and easier to read than nested `-1..1` offset loops:

```frothy
to scan.neighbors with x, y [
  (scan.at: x - 1, y - 1) +
  (scan.at: x, y - 1) +
  (scan.at: x + 1, y - 1) +
  (scan.at: x - 1, y) +
  (scan.at: x + 1, y) +
  (scan.at: x - 1, y + 1) +
  (scan.at: x, y + 1) +
  (scan.at: x + 1, y + 1)
]

to scan.accessible? with x, y [
  ((scan.at: x, y) = 1) and ((scan.neighbors: x, y) < 4)
]
```

## Scan the whole grid

```frothy
scan.total is 0

scan.solve is fn [
  set scan.total to 0
  repeat grid.h as y [
    repeat grid.w as x [
      when scan.accessible?: x, y [
        set scan.total to scan.total + 1
      ]
    ]
  ]
  scan.total
]

scan.solve:
```

On the sample grid above, all four occupied cells qualify, so `scan.solve:` returns `4`. You can test individual pieces like `scan.neighbors: 1, 1` right at the prompt without running the whole scan.
