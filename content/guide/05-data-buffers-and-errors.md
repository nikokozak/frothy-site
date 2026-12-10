---
title: "5. Data, Buffers, and Errors"
weight: 5
description: "Build a rolling sample recorder with cells, record, a reusable buffer, console.read-line, and attempt/rescue while inspecting table usage with mem."
---

Frothy runs out of fixed-size memory tables with no garbage collector, which keeps timing predictable but changes how you store arrays, structs, and strings that change inside loops. This chapter builds a small rolling sample recorder and command prompt that runs on every board with no external wiring.

## Allocate fixed storage: `cells`, `record`, and `buffer`

Start from a clean prompt (`clear`) and define an 8-slot circular buffer using `cells:`, a `Stats` record for tracking min, max, and count, and a 48-byte `buffer:` for formatting the latest status line:

```frothy
samples is cells: 8
idx is 0

record Stats [ low, high, count ]
stats is Stats: 100, 0, 0

line is buffer: 48
```

`cells`, `record` constructors, and `buffer` values are always allocated at top level. Each `cells` entry starts as `nil`, record fields are read and updated with `->`, and `buffer: 48` reserves its 48 bytes once from the 4,096-byte RAM Text pool so later writes never allocate again.

Now write `push-sample` to record a value, update `stats`, and rewrite `line` in place:

```frothy
to push-sample with v [
  set samples[idx] to v
  set idx to (idx + 1) % 8
  when v < stats->low [ set stats->low to v ]
  when v > stats->high [ set stats->high to v ]
  set stats->count to stats->count + 1
  buffer.set: line, "n="
  buffer.append: line, stats->count
  buffer.append: line, " last="
  buffer.append: line, v
]
```

Test it from the prompt:

```repl
> push-sample: 42
ok
> push-sample: 71
ok
> print: line                 -- print accepts a buffer directly
n=2 last=71
ok
> stats->low                  -- read a record field with ->
42
ok
```

Note that `print:` adds no trailing newline between back-to-back calls inside a function, so add `print: "\n"` whenever you want explicit line breaks inside a loop.

## Why `buffer:` matters inside loops

Every newly created `Text` value takes an entry in the fixed object table and keeps it until the next `save`, `clear`, or reboot. If you run a loop that creates fresh `Text` on every pass, the board hits the table limit cleanly instead of crashing:

```repl
> repeat 150 as i [ text.from-int: i ]
error: capacity exceeded (4)
note: object table is full (limit 128)
```

(On RP2040 boards the object table limit is `96`.)

Now check `mem objects` before and after calling `push-sample:` 200 times. Because `buffer.set:` and `buffer.append:` overwrite the same 48 bytes in place, neither `objects.entries.used` nor `objects.text.used` grows at all:

```repl
> mem objects                 -- snapshot table usage before
objects.entries.used 8
...
objects.buffers.used 48
ok
> repeat 200 as i [ push-sample: i % 100 ]
ok
> mem objects                 -- identical counts after 200 passes
objects.entries.used 8
...
objects.buffers.used 48
ok
```

## Catch runtime errors with `attempt` and `rescue`

Reading past the end of `samples` raises `out of range (1)`. Wrapping a risky operation in `attempt [ ... ] rescue [ ... ]` lets your own code recover instead of unwinding to the prompt, with `error.name` and `error.code` available inside `rescue`:

```frothy
to safe-at with i [
  attempt [ samples[i] ] rescue [
    print: error.name
    print: "\n"
    -1
  ]
]
```

```repl
> safe-at: 1                  -- valid cell index
71
ok
> safe-at: 99                 -- caught by rescue, no unwind
out of range
-1
ok
```

Parse errors happen before execution so they cannot be caught, and Ctrl-C (`interrupted (10)`) always breaks through.

## Read plain user input with `console.read-line:`

Sometimes you want a running function to read a line of data from the serial console instead of evaluating it as Frothy code. `console.read-line:` pauses until a line arrives, strips the line ending, and returns temporary `Bytes`:

```frothy
ask-cmd is fn [
  print: "cmd (show/reset): "
  here raw is console.read-line:
  if (bytes.equals?: raw, (bytes.from-text: "reset")) [
    set stats->low to 100
    set stats->high to 0
    set stats->count to 0
    print: "cleared\n"
  ] else [
    print: line
    print: "\n"
  ]
]
```

Run `ask-cmd:` and type `reset` (in the browser editor, expand **Console input** underneath **Output**, type into the `console.read-line input` field, and click **Send input** while the board is waiting; in a terminal, type at the prompt and press Enter):

```repl
> ask-cmd:
cmd (show/reset): reset       -- read as data, not Frothy code
cleared
ok
> stats->count
0
ok
```

Because `console.read-line:` returns temporary `Bytes` that are freed at the end of the form or loop pass, keep them in a `here` local, copy them into a `buffer:`, or pack them into `Text` with `text.pack:` if you need to keep a snapshot.

For the complete table caps on every board, see [Limits](/limits/), and for all `Text`, `Bytes`, buffer, and `PAD` functions, see [Text, Bytes & PAD](/reference/modules/text-bytes-pad/).
