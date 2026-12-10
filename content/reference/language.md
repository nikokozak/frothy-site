---
title: "The Frothy Language"
weight: 1
description: "Complete Frothy language manual (Frothy in Y Minutes): values, bitwise math, functions, live redefinition, control flow, records, buffers, errors, events, and saving."
aliases:
  - /reference/ten-minutes/
  - /guide/01-what-frothy-is/
  - /guide/01-what-is-froth/
  - /guide/03-values-and-expressions/
  - /guide/02-values-names-and-rebinding/
  - /guide/03-the-stack/
  - /guide/04-words-and-definitions/
  - /guide/03-code-locals-and-blocks/
  - /guide/05-locals-names-and-state/
  - /guide/05-perm-and-named/
  - /guide/06-blocks-and-control-flow/
  - /guide/04-control-flow-cells-and-records/
  - /guide/06-quotations-and-control/
tags: [language, syntax, semantics, examples]
guideTopic: true
---

Frothy is a small interactive language that runs directly on the microcontroller. When you send source over serial, the chip compiles it into its live image so you can inspect, replace, run, and save pieces of your program without rebuilding firmware or resetting the board.

This page covers the whole language from start to finish. If you want the mental model, read it through once; when you just need a signature later, use the [Function Catalog](/reference/words/).

## The thirty-second version

```frothy
counter is 0

to blink-and-count with pin, delay [
  gpio.high: pin
  wait: delay
  gpio.low: pin
  set counter to counter + 1
  counter
]

blink-and-count: $led_builtin, 75
save
```

Most of the language is right there:

- `counter is 0` binds a top-level name to a value.
- `to ... [ ... ]` defines a function (Frothy also calls named definitions "words" in the Forth tradition, which is why firmware notices and the `words` command use that term; the two names are interchangeable). You can also write `name is fn [ ... ]`; both produce the exact same definition.
- `with pin, delay` lists its parameters.
- `gpio.high: pin` calls a function using a colon.
- Line breaks separate expressions inside a block, and the last expression is the return value.
- `set` updates an existing variable, local, cell, or record field.
- `save` writes your definitions to flash.

## Comments

Two hyphens start a line comment:

```frothy
led.on: -- ignored to the end of the line
```

Block comments use `-*` and `*-`:

```frothy
-*
Can span
multiple lines.
*-
led.off:
```

Comments start after whitespace or punctuation that can precede one. Because hyphens are valid inside identifiers, this is still one name, not subtraction or a comment:

```frothy
read-next-byte
```

## Integers and math

Frothy has integers only (there are no floating-point numbers). You can write them in decimal, hex, or binary, and put underscores anywhere to break up digits:

```frothy
42
-7
0x2a
0b101010
1_000_000
```

Durations are plain integers rather than a separate type with unit suffixes. Most timing functions take milliseconds (`wait: 500`), while anything that takes another unit says so in its name (`pulse.duration-ns`, `trace.delta-ns`).

On every 32-bit board shipped today, integers are 31-bit signed values running from `-1073741824` to `1073741823` because one bit is reserved for the value tag. If a literal or calculation overflows that range, it raises an error instead of wrapping quietly, and `status` prints the board's `int_min` and `int_max`.

Arithmetic uses `+`, `-`, `*`, `/`, and `%`:

```frothy
2 * 3 + 4        -- 10
(2 + 3) * 4      -- 20
37 % 10          -- 7
```

`*`, `/`, and `%` bind tighter than `+` and `-`, and operators at the same level associate left to right. Dividing by zero raises `bad value (3)`. `%` (and the function `mod`) gives a C-style truncating remainder, meaning `-3 % 10` is `-3`. The [math module](/reference/modules/math-and-random/) adds `abs`, `min`, `max`, `clamp`, `map`, and integer `sqrt`.

Bitwise math uses `&`, `|`, `^`, `~`, `<<`, and `>>` over 31-bit signed two's-complement integers:

```frothy
0xff & 0x0f      -- 15
0xf0 | 0x05      -- 245
0xff ^ 0x0f      -- 240
~0               -- -1
1 << 4           -- 16
-3 >> 1          -- -2
0x0f & ~0x04     -- 11
```

If a shift count falls outside `0` to `30`, Frothy raises `bad value (3)`, and if a left shift pushes a value past the 31-bit integer range it raises `out of range (1)`. Right shifts are arithmetic, so they sign-extend negative numbers.

## Comparisons and booleans

Integer comparisons use `<`, `>`, `<=`, `>=`, `=`, and `<>` (not `==` or `!=`):

```frothy
2 < 3            -- true
10 >= 10         -- true
4 <> 5           -- true
```

`not`, `and`, and `or` test truthiness and return a `Bool`. `and` and `or` short-circuit, so the right side only evaluates when the left side didn't already decide the answer:

```frothy
not false                       -- true
not temperature = 0             -- not (temperature = 0)
2 > 1 and 3 < 4                 -- true
ready or attempt-connect:       -- skips the call when ready is truthy
```

You can't chain comparisons (`1 < x < 3` is a syntax error; write `1 < x and x < 3`). `not` applies to the whole comparison after it, so wrap it in parentheses if you mix it into a larger expression.

Operator precedence from highest to lowest:

1. `~`
2. `*`, `/`, `%`
3. `+`, `-`
4. `<<`, `>>`
5. `&`
6. `^`
7. `|`
8. `<`, `>`, `<=`, `>=`, `=`, `<>`
9. `not`
10. `and`
11. `or`

Unlike C, bitwise operators bind tighter than comparisons, so `flags & 1 = 1` parses as `(flags & 1) = 1`.

## Values

Every shipped board exposes these value types:

| Value | Example | Survives `save`? |
| --- | --- | --- |
| `Nil` | `nil` | yes |
| `Bool` | `true`, `false` | yes |
| `Int` | `42`, `0xff` | yes |
| `Text` | `"ready"` | yes |
| `Code` | `fn [ 1 + 2 ]` | yes |
| `Cells` | `cells: 4` | yes (mutable) |
| buffer | `buffer: 64` | yes (mutable) |
| record shape / value | `record Point [ x, y ]` | yes |
| `Bytes` | `bytes.from-text: "AT"` | no (temporary) |
| `Handle` | `i2c.open: ...` | no (stored as `nil`) |

Only three values are falsy: `nil`, `false`, and integer `0`. Everything else is truthy, including an empty string `""`.

```frothy
if 5 [ "yes" ] else [ "no" ]       -- "yes"
if 0 [ "yes" ] else [ "no" ]       -- "no"
if nil [ "yes" ] else [ "no" ]     -- "no"
```

Note that `0x10` is just the integer `16`, not a `Bytes` value. `Bytes` values only come from `bytes.*` functions or I/O calls like `i2c.read:` and `http.get:`.

Square brackets `[ ... ]` belong to language forms (`to`, `fn`, `if`, `while`, and so on), so a bare `[ 1 + 2 ]` is not a standalone `Code` literal; write `fn [ 1 + 2 ]` instead.

## Text

`Text` is immutable and indexed by raw byte, not Unicode code point. Write literals in double quotes:

```frothy
greeting is "hello"
print: greeting
text.length: greeting       -- 5
text.at: greeting, 1        -- 101 (ASCII 'e')
```

Supported escapes:

| Escape | Meaning |
| --- | --- |
| `\n` | newline |
| `\r` | carriage return |
| `\t` | tab |
| `\"` | double quote |
| `\\` | backslash |
| `\xNN` | one raw byte in hex |

```frothy
print: "first\nsecond\n"
packet is "\x02\x01\x06"
```

A `Text` literal can't contain an unescaped line break; use `\n`. One `Text` value holds up to 4,096 bytes, and all new `Text` created since the last `save` shares a 4,096-byte RAM pool with your buffers.

For copying temporary `Bytes` into `Text` and avoiding pool exhaustion inside loops, see [Text, Bytes & PAD](/reference/modules/text-bytes-pad/).

## Names

Names can contain letters, digits, dots, hyphens, underscores, question marks, and exclamation marks:

```frothy
sensor.ready?
read-next-byte
all_my.friends!
```

Whitespace and punctuation end a name. Names can't include `(`, `)`, `[`, `]`, `,`, `:`, `;`, `+`, `*`, `/`, `%`, `&`, `|`, `^`, `~`, comparison or shift operators, or `->`. Hyphens stay inside a name unless spaces or position make them subtraction or a negative number:

```frothy
x - y       -- subtraction
x-y         -- one name
```

Names are case-sensitive and up to 48 bytes long.

## Top-level bindings

Bind a top-level name with `is`:

```frothy
count is 10
message is "ready"
```

Running `is` on the same name again replaces its value in place:

```frothy
count is 20
```

When you are updating a value inside running code rather than redefining it at top level, use `set`:

```frothy
set count to count + 1
```

`set` only writes to a name or place that already exists, so it fails if the variable hasn't been bound yet.

At top level, the right side of `is` can be a literal, an existing name, `fn`, `cells`, `buffer`, a record constructor, or a function call. If you want to initialize a variable from an arithmetic or conditional expression, bind it first and then `set` it:

```frothy
total is 0
set total to 20 + 22
```

You can bind a function-call result as long as that value type can live at top level. Temporary `Bytes` can't; wrap them with `text.pack:` or copy them into a buffer.

## Functions and calls

Frothy also calls functions "words" in the Forth tradition (which is why firmware notices and the `words` command use that term). You will see two ways to define one:

```frothy
add-three is fn [ 1 + 2 ]
to add with a, b [ a + b ]
```

Both produce the same top-level definition with identical behavior and persistence: `add-three is fn [ 1 + 2 ]` and `to add-three [ 1 + 2 ]` compile to the same thing, as do `add is fn with a, b [ a + b ]` and `to add with a, b [ a + b ]`.

Frothy keeps both because each makes a different part of the language clearer:

- **`name is fn [ ... ]`** uses the same `is` binding as `count is 10`, so it is obvious that a function is just a value stored under a top-level name (and why redefining a function works the same way as rebinding any other variable). It reads cleanly for zero-parameter functions like `boot is fn [ ... ]`.
- **`to name with a, b [ ... ]`** avoids stacking `is fn with` when a function takes parameters, and is the single uniform form `see` prints back when you inspect a board.

Call any function with a trailing colon `:`:

```frothy
add-three:                       -- 3
add: 5, 9                        -- 14
```

Leaving off the colon reads the value itself instead of calling it:

```frothy
add          -- prints the Code value, does not run it
add: 5, 9    -- calls it
```

If you type a bare zero-argument function like `led.on` at the prompt by mistake, Frothy prints `notice: word not called (102)` to flag the missing colon.

The last expression inside a function body is what it returns:

```frothy
to describe with n [
  print: "value: "
  n
]
```

Arguments are separated by commas. A call grabs every argument after its colon up to the enclosing boundary, so wrap a nested call in parentheses whenever another argument follows it:

```frothy
print: (abs: -42)
total is add: 1, (add: 2, 3)
gpio.write: pin, (1 - gpio.read: pin)
```

Without parentheses, a call ends at operator boundaries too, which keeps expressions like recursive calls readable:

```frothy
to fib with n [
  if n < 2 [ n ] else [ fib: n - 1 + fib: n - 2 ]
]
```

Arity is checked when a function compiles or runs: too few or too many arguments raise an error. Functions can call themselves recursively up to the call-depth limit (24 nested calls on shipped boards).

## Code values

Because `fn` produces a `Code` value directly, you can bind the same code to another top-level name and call either one:

```frothy
double is fn with n [ n * 2 ]
also-double is double
also-double: 21                 -- 42
```

Functions don't capture enclosing locals (there are no closures), so a function can only read its own parameters, its own locals, and top-level names:

```frothy
delay is 50

-- Reads the top-level delay variable directly.
to blink-once with pin [
  gpio.high: pin
  wait: delay
  gpio.low: pin
]
```

If a function needs a value that isn't at top level, pass it as an argument. `fn` values are only created at top level, and calls always name a top-level function: Frothy won't dynamically invoke a `Code` value stored in a parameter, local, `Cells` entry, or record field, and there is no dynamic `call` function.

## Parameters and locals

Parameters are read-only. Inside a block, `is` (or `here name is`, which means the exact same thing and makes local scope obvious at a glance) declares a lexical local that you can update with `set`:

```frothy
to countdown with start [
  n is start
  while n > 0 [
    set n to n - 1
  ]
  n
]
```

Lookup walks outward: nearest block local, outer local, parameter, then top-level name:

```frothy
speed is 100

demo is fn [
  speed is 20
  if true [
    here speed is 5
    speed                 -- 5
  ]
  speed                   -- 20
]
```

A local declared inside an `if` or loop body disappears at the closing `]`. Each definition can have up to 8 parameters and 16 locals, and each nested loop counts as one of those 16 locals.

One quirk worth knowing early: `set` refuses to store a `Bytes` value into a local (it throws `not saved (13)`). Loops free all `Bytes` at the end of each pass, so letting a local outside the loop hang onto one would leave a dangling reference. Declare a fresh `here` local inside the loop body instead.

## Blocks and expression separation

Bodies sit inside `[ ... ]` and must contain at least one expression. Line breaks separate expressions automatically:

```frothy
pulse is fn [
  led.on:
  wait: 50
  led.off:
]
```

When you want a one-liner at the prompt, use `;` between expressions:

```frothy
pulse is fn [ led.on:; wait: 50; led.off: ]
```

Trailing semicolons are ignored. At top level, though, one input line holds one form: `a is 1; b is 2` is a syntax error.

## Conditionals

`if` evaluates one branch and returns its value:

```frothy
if temperature > 30 [ "hot" ] else [ "comfortable" ]
```

Chain as many `else if` branches as you need:

```frothy
if percent > 80 [
  "high"
] else if percent > 50 [
  "medium"
] else [
  "low"
]
```

An `if` without `else` returns `nil` when the condition is false. For one-sided guards, `when` runs on truthy conditions and `unless` runs on falsy ones:

```frothy
when wifi.ready?: [ print: "online\n" ]
unless wifi.ready?: [ print: "offline\n" ]
```

## Loops

`while` checks its condition before every iteration:

```frothy
while count > 0 [
  set count to count - 1
]
```

`repeat` evaluates a count once and runs its body that many times (a negative count raises an error). Add `as name` to get a zero-based loop index scoped to the body:

```frothy
repeat 3 [ print: "tick\n" ]

repeat 3 as i [
  print: i
  print: "\n"
]
```

`forever` loops until the body hits an error or you press Ctrl-C:

```frothy
forever [
  led.toggle:
  wait: 100
]
```

`while`, `repeat`, and `forever` all return `nil` when they finish normally. There is no `break` or `continue`.

## Cells

`Cells` are fixed-size mutable arrays. Allocate them at top level with a positive literal length:

```frothy
readings is cells: 3
```

Every entry starts as `nil`, and indexes are zero-based:

```frothy
set readings[0] to 11
set readings[1] to 22
readings[0] + readings[1]       -- 33
```

Reading or writing past the end raises `out of range (1)`. On shipped boards, one `Cells` value holds up to 32 elements, with 128 total cell elements across the whole board.

`save` keeps `Cells` and whatever durable values sit inside them. You can't put temporary `Bytes`, live `Handle` values, or buffers inside `Cells`.

## Buffers {#buffers}

A `buffer` is a fixed-capacity byte store meant for strings or payloads that keep changing, such as the latest HTTP body or a serial reply. You allocate it at top level with a positive literal capacity:

```frothy
reply is buffer: 64
buffer.set: reply, "status: ok"
buffer.append: reply, "!"
print: reply                    -- status: ok!
buffer.length: reply            -- 11
```

Because a buffer claims its full capacity from the 4,096-byte RAM Text pool once when you define it, a loop or timer can overwrite it indefinitely without filling up the object table.

`buffer.set` and `buffer.append` accept an integer, `Text`, `Bytes`, or another buffer. If the new data won't fit, Frothy leaves the old contents untouched and raises `capacity exceeded (4)` with `note: buffer is full (limit 64 bytes)`. Read buffers with `buffer.length`, `buffer.capacity`, `buffer.at`, and `buffer.equals?`, or pass them straight to `print`, `i2c.write`, `tcp.write`, `http.post`, and BLE write functions anywhere those expect `Text` or `Bytes`.

Redefining a buffer with the exact same capacity reuses its memory and clears its contents (so re-running a `.fr` file doesn't eat extra pool space). You can't store a buffer inside `Cells` or a record field, and `buffer` is a reserved keyword (so don't name a parameter, local, or `repeat ... as` variable `buffer`). `save` preserves buffer contents; see [Buffers and `save`](/reference/device/image-and-persistence/#buffers-and-save).

## Records

Records give names to small fixed structs. Declare the shape at top level:

```frothy
record Point [ x, y ]
```

That creates a constructor function with the same name. Instantiate records at top level:

```frothy
point is Point: 3, 9
```

Read and mutate fields with `->`:

```frothy
point -> x                       -- 3
set point -> y to 12
```

Field names can't contain dots, and shipped boards allow up to 4 fields per record. Because records can't be constructed inside a function body yet, allocate them at top level and pass them in.

`save` preserves both record shapes and their field values. Like `Cells`, record fields reject temporary `Bytes`, `Handle` values, and buffers.

## Errors and rescue {#errors-and-rescue}

When a runtime error happens, the board unwinds back to the prompt, names the error, and prints its numeric code instead of wedging or resetting. Reader and parser errors echo the line with a caret underneath the token that failed.

```text
error: bad value: 0 (3)
```

Type, domain, and range errors print the exact value that was rejected, and often add a detail line showing the expected type, argument position, or bound (secret arguments like Wi-Fi passwords are redacted). See [Error and Notice Codes](/errors/) for the whole list.

To handle a runtime error inside your own code, wrap it in `attempt [ ... ] rescue [ ... ]`:

```frothy
attempt [ 10 / divisor ] rescue [ 0 ]
```

If the `attempt` body finishes without failing, `attempt` returns its value and skips the `rescue` block. If it fails, Frothy unwinds the stack back to the start of the `attempt`, runs the `rescue` block, and returns the rescue value instead. Inside `rescue`, `error.code` and `error.name` tell you what went wrong:

```frothy
to safe-divide with a, b [
  attempt [ a / b ] rescue [
    print: error.name
    error.code
  ]
]
```

`attempt` catches errors thrown deeper inside called functions too. Syntax/compile errors happen before execution so they can't be caught, and Ctrl-C interrupts (`error: interrupted (10)`) are never catchable.

## Events

Events let timers, GPIO edges, and Wi-Fi state changes run Frothy code cooperatively while the prompt stays open. Always put event registrations inside a function rather than running them bare at the prompt.

Repeating and one-shot timers:

```frothy
start-ticking is fn [
  every 1000 [ print: "tick\n" ]
]

stop-later is fn [
  after 5000 [ led.off: ]
]
```

GPIO edges (`rising`, `falling`, or `changes`, with optional `debounce <ms>`):

```frothy
watch-button is fn [
  on $boot_button falling debounce 25 [
    led.toggle:
  ]
]
```

Wi-Fi drop and recovery:

```frothy
watch-network-down is fn [
  on wifi.disconnected [ led.off: ]
]

watch-network-up is fn [
  on wifi.reconnected [ led.on: ]
]
```

Each function definition can hold only one event body, so give each event its own small starter function and call them during setup.

Cancel an event using the same identity you registered it with:

```frothy
cancel every 1000
cancel after 5000
cancel $boot_button
cancel wifi.disconnected
```

For GPIO, `cancel` matches the pin regardless of edge or debounce. For timers, `every` and `after` are separate and the millisecond number has to match. Output printed by an event arrives asynchronously prefixed with `! `.

See [Events](/reference/modules/events/) for safe-point dispatch, queue overflow, and the 16-binding limit.

## Bytes and handles

`Bytes` and `Handle` are short-lived values that can't be saved to flash.

`Bytes` holds raw byte slices returned by I/O functions (`i2c.read`, `tcp.read`, `http.get`, BLE reads, `console.read-line`):

```frothy
bytes.length: (http.get: "http://example.com/")
```

You can't put `Bytes` in a top-level variable, `Cells`, or a record field. Use them right away, keep them in a `here` local during one function call, copy them into a [buffer](#buffers) if the value changes over time, or pack them into `Text` if you want a fixed copy that survives `save`:

```frothy
reply-text is text.pack: (http.get: "http://example.com/")
```

`text.pack:` deduplicates against existing `Text` values and only allocates when no equal copy already exists.

A `Handle` points to an open peripheral or connection (I2C, UART, PWM, TCP, trace, pulse, or BLE):

```frothy
bus is i2c.open: 0, $sda, $scl, 400000
i2c.close: bus
set bus to nil
```

Handles don't survive a reboot because the hardware resets anyway. Either close them and clear those variables before `save`, or reopen them in `boot` (a bare `save` stores open peripheral handles as `nil` with notice 100 so it doesn't get in your way while you're iterating).

## Saving and `boot` {#the-image-save-and-boot}

Every board boots with its built-in functions (the base image), and everything you define lives on top of it:

```frothy
threshold is 500
alarm is fn [ when adc.read: $a0 > threshold [ led.on: ] ]
```

- `save` writes your definitions to flash.
- `restore` reloads your saved definitions from flash (and re-runs `boot` if defined).
- `clear` drops unsaved edits since the last `save` (or returns to the built-in functions if nothing is saved), closes open handles, and cancels events while leaving flash untouched.
- `dangerous.wipe` erases both RAM and flash.

```frothy
save
clear
restore
```

If a top-level function named `boot` is defined when the board starts or runs `restore`, Frothy executes it before opening the prompt:

```frothy
boot is fn [
  led.off:
  wifi.connect:
]
save
```

On ESP32, a 600 ms safe-boot window at reset lets you tap **BOOT** or Ctrl-C to skip a broken saved `boot`. On RP2040, press Ctrl-C to break out of a runaway `boot`. See [Image and Persistence](/reference/device/image-and-persistence/) for the full lifecycle.

## Prompt commands

The prompt evaluates expressions and definitions, and also exposes a handful of built-in inspection commands (no colons needed):

```frothy
words
see blink
status
events
mem
```

- `words` lists every defined name.
- `see name` reconstructs a function's source or describes a variable's value.
- `status` prints the firmware release, compatibility hash, line size, and integer bounds.
- `events` lists active event bindings.
- `mem` prints usage across every fixed table (or filter one group with `mem heap`, `mem slots`, `mem code`, `mem objects`, `mem events`).
- `clear` drops unsaved changes since the last `save`, closes open handles, and cancels events.

Host tools also speak a few installation and wire commands (`apply HEX`, `run HEX`, `install-library`, `install-user`, `wipe-user`). They aren't part of the source language; their details are in the [Function Catalog](/reference/words/#apply).

Pressing Ctrl-C cancels a half-typed form or interrupts running code and drops you straight back to a working prompt.

## Source files and `include`

A `.fr` file is just the same top-level definitions and expressions you type at the prompt:

```frothy
main is fn [
  led.blink: 3, 75
]

main:
```

`include "helper.fr"` is handled on your computer by the `frothy` CLI and browser editor before sending anything over serial. The board itself never sees `include`.

## Where to go next

- [Function Catalog](/reference/words/): exact signature and example for every form, command, constant, and module function.
- [Hardware Modules](/reference/modules/): GPIO, ADC, Wi-Fi, I2C, UART, PWM, signals, BLE, console routing, and power.
- [Device & Sessions](/reference/device/): prompt behavior, persistence, diagnostics, recovery, and tool sessions.
- [Toolchain](/reference/toolchain/): `frothy` CLI, `frothy.toml` projects, browser editor, and VS Code.
