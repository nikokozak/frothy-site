---
title: "The Frothy Language"
weight: 1
description: "Complete Frothy language manual (Frothy in Y Minutes): values, bitwise arithmetic, words, stable slots, state, control flow, records, buffers, errors, events, and persistence."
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

Frothy is a small live language for programmable devices. You send it source,
the device installs that source into its current image, and you can inspect,
replace, save, and run the result without rebuilding firmware.

This is the whole language, from the first expression to the edges of the
profile your board runs. Read it top to bottom once, then use the [word
catalog](/reference/words/) when you only need a signature.

## The Thirty-Second Version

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

That sample contains most of the model:

- `counter is 0` binds a top-level name to a value.
- `to ... [ ... ]` defines a word. Other languages usually say “function.”
- `with pin, delay` declares parameters.
- `gpio.high: pin` calls a word with `:`.
- Newlines separate expressions inside a block.
- The last expression is the block's result.
- `set` changes an existing place.
- `save` persists the user image.

## Comments

A line comment begins with two hyphens and ends at the newline.

```frothy
led.on: -- the rest of this line is ignored
```

A block comment begins with `-*` and ends with `*-`.

```frothy
-*
This can span
several lines.
*-
led.off:
```

Comments are recognized after whitespace or punctuation that can precede a
comment. Hyphens may also be part of names, so this remains one name:

```frothy
read-next-byte
```

## Integers And Arithmetic

Frothy has integers, not floating-point numbers. Decimal, hexadecimal, and
binary literals are accepted.

```frothy
42
-7
0x2a
0b101010
1_000_000
```

Underscores may group digits in any base. There is no duration type and no
unit suffix on literals: a duration is a plain integer in the unit the word
documents. Most timing words take milliseconds (`wait: 500`); words with a
different unit carry it in their name, such as `pulse.duration-ns`.

Integers are whole numbers with a range set by the profile. On a 32-bit
profile — which every shipped board uses today — that range is `-1073741824`
through `1073741823`. An out-of-range literal or arithmetic result is an error;
values do not silently wrap. `status` reports the running board's `int_min` and
`int_max`.

The arithmetic operators are `+`, `-`, `*`, `/`, and `%`.

```frothy
2 * 3 + 4        -- 10
(2 + 3) * 4      -- 20
37 % 10          -- 7
```

`*`, `/`, and `%` have higher precedence than `+` and `-`. Arithmetic and
bitwise operators at the same precedence level group from left to right.
Division by zero gives `bad value (3)`.

`%` and the word `mod` compute a C-style truncating remainder. The
[math module](/reference/modules/math-and-random/) also provides `abs`, `min`,
`max`, `clamp`, `map`, and integer `sqrt`.

The bitwise operators are `&`, `|`, `^`, `~`, `<<`, and `>>`. They operate on
31-bit signed two's-complement integers.

```frothy
0xff & 0x0f      -- 15
0xf0 | 0x05      -- 245
0xff ^ 0x0f      -- 240
~0               -- -1
1 << 4           -- 16
-3 >> 1          -- -2
0x0f & ~0x04     -- 11
```

A shift count outside `0` to `30` gives `bad value (3)`. A left shift outside
the integer range gives `out of range (1)`. A right shift extends the sign bit.

## Comparisons And Boolean Logic

Integer comparisons use `<`, `>`, `<=`, `>=`, `=`, and `<>`.

```frothy
2 < 3            -- true
10 >= 10         -- true
4 <> 5           -- true
```

`not`, `and`, and `or` use Frothy truthiness and produce `Bool` results.
`and` and `or` short-circuit, so the right side only runs when needed.

```frothy
not false                       -- true
not temperature = 0             -- not (temperature = 0)
2 > 1 and 3 < 4                 -- true
ready or attempt-connect:       -- skips the call when ready is truthy
```

A comparison cannot be chained. Write `1 < x and x < 3`, not `1 < x < 3`.
`not` negates a complete comparison; parenthesize it when using its result
inside arithmetic.

Operator precedence from highest to lowest is:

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

Because `&` has higher precedence than `=`, `flags & 1 = 1` groups as
`(flags & 1) = 1`. Add parentheses when the grouping is not clear.

## Values

A profile chooses which value families it can afford. The profile every
shipped board runs exposes all of these:

| Value | Example | Lifetime |
| --- | --- | --- |
| `Nil` | `nil` | persistable |
| `Bool` | `true`, `false` | persistable |
| `Int` | `42`, `0xff` | persistable |
| `Text` | `"ready"` | persistable |
| `Code` | `fn [ 1 + 2 ]` | persistable |
| `Cells` | `cells: 4` | persistable mutable storage |
| buffer | `buffer: 64` | persistable mutable storage |
| record shape/value | `record Point [ x, y ]` | persistable |
| `Bytes` | `bytes.from-text: "AT"` | transient |
| `Handle` | `i2c.open: ...` | transient |

Only `nil`, `false`, and integer `0` are falsy. Every other value is truthy,
including empty text.

```frothy
if 5 [ "yes" ] else [ "no" ]       -- "yes"
if 0 [ "yes" ] else [ "no" ]       -- "no"
if nil [ "yes" ] else [ "no" ]     -- "no"
```

`0x10` is the integer `16`; it is not a Bytes value. Create `Bytes` explicitly
with a `bytes.*` word or an I/O operation that returns bytes.

Square brackets delimit bodies used by language forms. A standalone `[ 1 + 2
]` is not a `Code` literal; use `fn [ 1 + 2 ]`.

## Text

Text is immutable and byte-oriented. A literal is enclosed in double quotes.

```frothy
greeting is "hello"
print: greeting
text.length: greeting       -- 5
text.at: greeting, 1        -- 101, the byte for e
```

The supported escapes are:

| Escape | Meaning |
| --- | --- |
| `\n` | newline |
| `\r` | carriage return |
| `\t` | tab |
| `\"` | double quote |
| `\\` | backslash |
| `\xNN` | one byte written as two hexadecimal digits |

```frothy
print: "first\nsecond\n"
packet is "\x02\x01\x06"
```

Text cannot contain a literal source newline. Use `\n`. One Text value holds
at most 4,096 bytes. The Text values made since the last `save` and the
capacities of all buffers share a RAM pool of 4,096 bytes.

Use [Text, Bytes & PAD](/reference/modules/text-bytes-pad/) for conversion and
the lifetime of Bytes.

## Names

Names are intentionally permissive. Dots, hyphens, question marks, underscores,
and exclamation marks are ordinary name characters.

```frothy
sensor.ready?
read-next-byte
all_my.friends!
```

Whitespace and syntax punctuation end a name. A name cannot contain `(`, `)`,
`[`, `]`, `,`, `:`, `;`, `+`, `*`, `/`, `%`, `&`, `|`, `^`, `~`, comparison or
shift operators, or `->`.
A hyphen stays inside a name unless it is clearly subtraction or the start of a
negative integer.

```frothy
x - y       -- subtraction; spaces make the intent clear
x-y         -- one name
```

Names are case-sensitive. The current profile permits up to 48 bytes per name.
Language keywords cannot be used in positions where they would be ambiguous.

## Top-Level Bindings

Bind a top-level name with `is`.

```frothy
count is 10
message is "ready"
```

Running another `is` definition for the same name rebinds its stable slot.

```frothy
count is 20
```

Use `set` when the intent is mutation rather than replacement of a definition.

```frothy
set count to count + 1
```

`set` only changes an existing name or place. It does not create one.

A top-level `is` definition accepts literals, an existing name, `fn`, `cells`,
a record value, or the result of a word call. An operator or control-flow
expression is evaluated with `set` after the place exists:

```frothy
total is 0
set total to 20 + 22
```

This boundary keeps image installation explicit. A call result may be bound
when its value kind is slot-safe; `Bytes` is the exception and must be packed
to Text first.

## Words And Calls

Frothy calls functions “words.” Define a word with `to` and call it with a
colon.

```frothy
to add-three [ 1 + 2 ]
add-three:                       -- 3

to add with a, b [ a + b ]
add: 5, 9                        -- 14
```

A bare name reads its value. It does not call it.

```frothy
add          -- displays a Code value at the prompt
add: 5, 9    -- runs it
```

The last expression in a word body is its result.

```frothy
to describe with n [
  print: "value: "
  n
]
```

Arguments are comma-separated. Parenthesize a nested call when it makes the
argument boundary explicit.

```frothy
print: (abs: -42)
total is add: 1, (add: 2, 3)
```

Without parentheses, a following call begins a new expression at every
operator boundary. This makes recursive code read naturally:

```frothy
fib: n - 1 - fib: n - 2
gpio.write: pin, (1 - gpio.read: pin)
```

The parentheses in the second line deliberately keep the inner call inside
`gpio.write`'s second argument.

Calls are checked against the word's arity. Too few or too many arguments are
errors.

Words may call themselves recursively. The call-depth limit is a profile
setting; it is 24 nested calls on the shipped profile.

```frothy
to fib with n [
  if n < 2 [ n ] else [ fib: n - 1 + fib: n - 2 ]
]
```

## Code Values

`fn` creates a `Code` value. `to name ...` is the convenient top-level spelling
for binding that code to a name.

```frothy
double is fn with n [ n * 2 ]

to double with n [ n * 2 ]
```

Code can be rebound to another top-level name, and either name can call the
same code object.

```frothy
double is fn with n [ n * 2 ]
also-double is double
also-double: 21                 -- 42
```

Code is non-capturing. It can read its own parameters, locals declared in its
own body, and top-level names. It cannot capture a local from another word.

```frothy
delay is 50

-- This word can read the top-level delay.
to blink-once with pin [
  gpio.high: pin
  wait: delay
  gpio.low: pin
]
```

When a word needs a value that is not top-level, pass that value as an
argument. `fn` values themselves are currently installed from top-level
definitions; Frothy does not build closures inside a running word. Calls also
resolve a top-level word name: a Code value held only in a parameter, local,
Cell, or record field is not dynamically callable, and there is no separate
`call` word.

## Parameters And Locals

Parameters are immutable. Inside a block, `is` declares a lexical local; `here`
is the explicit spelling of the same declaration. Mutate that local with
`set`.

```frothy
to countdown with start [
  n is start
  while n > 0 [
    set n to n - 1
  ]
  n
]
```

Locals use lexical block scope. Lookup chooses the nearest local, then an outer
local, then a parameter, then a top-level name.

```frothy
speed is 100

to demo [
  speed is 20
  if true [
    here speed is 5
    speed                 -- 5
  ]
  speed                   -- 20
]
```

The local declared inside the `if` block stops existing at its closing `]`.
The current profile allows 8 parameters and 16 locals in one parsed definition.
Each loop level uses one of the 16 locals. `set` of a local refuses a Bytes
value with `not saved (13)`. Make the value with `here` in the loop body.

## Blocks And Expression Separation

A body is enclosed in `[ ... ]`. It must contain at least one expression.
Newlines separate expressions naturally.

```frothy
to pulse [
  led.on:
  wait: 50
  led.off:
]
```

A semicolon separates expressions on the same line.

```frothy
to pulse [ led.on:; wait: 50; led.off: ]
```

A trailing semicolon is allowed. In normal source, prefer newlines and use
semicolons only when a compact one-line form is clearer.

## Conditional Expressions

`if` chooses a block and returns that block's value.

```frothy
if temperature > 30 [ "hot" ] else [ "comfortable" ]
```

`else if` can be repeated.

```frothy
if percent > 80 [
  "high"
] else if percent > 50 [
  "medium"
] else [
  "low"
]
```

Without `else`, a false `if` yields `nil`. `when` is the one-sided positive
form; `unless` is the one-sided negative form.

```frothy
when wifi.ready?: [ print: "online\n" ]
unless wifi.ready?: [ print: "offline\n" ]
```

## Loops

`while` checks its condition before each pass.

```frothy
while count > 0 [
  set count to count - 1
]
```

`repeat` evaluates a count and runs a block that many times. A negative count is
an error. Add `as name` for a zero-based loop index.

```frothy
repeat 3 [ print: "tick\n" ]

repeat 3 as i [
  print: i
  print: "\n"
]
```

The index is a local scoped to the repeat body.

`forever` runs until the body errors or the evaluation is interrupted.

```frothy
forever [
  led.toggle:
  wait: 100
]
```

`while`, `repeat`, and `forever` yield `nil` when they finish normally.

## Cells

Cells are fixed-size mutable indexed storage. Create them at the top level with
a positive literal length.

```frothy
readings is cells: 3
```

New cells begin as `nil`. Indexes are zero-based.

```frothy
set readings[0] to 11
set readings[1] to 22
readings[0] + readings[1]       -- 33
```

An out-of-bounds index is an error. Both sizes are profile settings: the
shipped profile allows up to 32 elements in one Cells value and 128 cell
elements across the live image.

Cells and their persistable contents are included by `save`. Transient `Bytes`
and `Handle` values are rejected as cell contents.

## Buffers

A buffer keeps bytes that change many times, such as the latest reply or
status line. Create it at the top level with a positive literal capacity:

```frothy
reply is buffer: 64
buffer.set: reply, "status: ok"
buffer.append: reply, "!"
print: reply                    -- status: ok!
buffer.length: reply            -- 11
```

A buffer takes its capacity from the Text pool when you define it. It takes no
new storage after that, so a loop or an event body can change it for as long as
it runs.

`buffer.set` and `buffer.append` take an integer, Text, Bytes or a buffer. A
value that does not fit answers `capacity exceeded (4)` with the note
`buffer is full (limit 64 bytes)`, and the contents do not change.
`buffer.length`, `buffer.capacity`, `buffer.at` and `buffer.equals?` read a
buffer. `print`, `i2c.write`, `tcp.write`, `http.post` and the BLE words that
send data take a buffer where they take Text or Bytes.

A definition with the same capacity keeps the buffer and empties it, so a file
can run again. A Cells element or a record field cannot hold a buffer.
`buffer` is a reserved word: a parameter, a local or a `repeat ... as` name
cannot be `buffer`. `save` keeps the contents of a buffer; see
[Buffers and `save`](/reference/device/image-and-persistence/#buffers-and-save).

## Records

Records give names to small fixed shapes. Declare a shape at the top level.

```frothy
record Point [ x, y ]
```

The declaration creates a constructor word with the same name. Construct a
record at the top level by calling it.

```frothy
point is Point: 3, 9
```

Read and write fields with `->`.

```frothy
point -> x                       -- 3
set point -> y to 12
```

Field names cannot contain dots. The field count is a profile setting; the
shipped profile permits 4 per shape. Record construction inside a word body is not currently supported;
construct records at the top level and pass them into words.

Record shapes and values are persistable. Transient `Bytes` and `Handle` values
cannot be stored in record fields.

## Errors And Rescue

An error returns control to the prompt instead of wedging the device. A
diagnostic names the error and shows its numeric code. Reader and parser
diagnostics can also point at the offending source span.

```text
error: bad value: 0 (3)
```

Type, domain, and range failures include the value that was rejected. Extra
lines may identify the expected kind, native argument position, source span,
or valid bound. Values are escaped and bounded for the transcript, and secret
arguments are redacted. See [Error and notice codes](/errors/) for the full
wire shape and recovery table.

`attempt [ ... ] rescue [ ... ]` catches runtime errors.

```frothy
attempt [ 10 / divisor ] rescue [ 0 ]
```

If the attempt succeeds, the entire expression yields its value. If it fails,
Frothy restores the value stack to the beginning of the attempt, runs the
rescue block, and yields the rescue value.

Inside the rescue block, `error.code` and `error.name` describe the caught
error.

```frothy
to safe-divide with a, b [
  attempt [ a / b ] rescue [
    print: error.name
    error.code
  ]
]
```

Errors raised by called words can be caught by the caller's attempt. Parse and
compile errors happen before execution and cannot be caught. An interrupt is
also never catchable.

## Events

Event forms register code that the device runs at safe points. Registration
belongs inside a word body, not as a bare prompt expression.

Register a repeating or one-shot timer:

```frothy
to start-ticking [
  every 1000 [ print: "tick\n" ]
]

to stop-later [
  after 5000 [ led.off: ]
]
```

Register a GPIO edge handler:

```frothy
to watch-button [
  on $boot_button falling debounce 25 [
    led.toggle:
  ]
]
```

The edge is `rising`, `falling`, or `changes`. `debounce <ms>` is optional.

Wi-Fi exposes two event sources:

```frothy
to watch-network-down [
  on wifi.disconnected [ led.off: ]
]

to watch-network-up [
  on wifi.reconnected [ led.on: ]
]
```

The current profile permits one event body per definition. Use one small
registration word for each event source, then call those words during setup.

Cancel a registration with the same source identity:

```frothy
cancel every 1000
cancel after 5000
cancel $boot_button
cancel wifi.disconnected
```

For GPIO, cancellation uses the pin regardless of edge or debounce settings.
For timers, `every` and `after` are distinct and the millisecond value must
match. Event output appears as asynchronous `! ` lines at the prompt.

See the [events module](/reference/modules/events/) for lifecycle and capacity
details.

## Bytes And Handles

`Bytes` and `Handle` are real Frothy values, but they represent live working
state rather than saved project data.

A `Bytes` value holds transient bytes. Words such as `i2c.read`, `tcp.read`,
`http.get`, and BLE reads return one.

```frothy
bytes.length: (http.get: "http://example.com/")
```

Bytes cannot be installed in top-level names, Cells, or record fields. A
`here` local can hold them during one word call. Copy bytes into persistent
Text when the content must survive the current evaluation or loop pass:

```frothy
reply-text is text.pack: (http.get: "http://example.com/")
```

`text.pack` reuses an equal Text value. It makes a new Text value only when no
equal Text value exists. Keep bytes that change many times in a
[buffer](#buffers).

A `Handle` refers to an open platform resource such as I2C, UART, PWM, TCP,
trace, pulse, or BLE state.

```frothy
bus is i2c.open: 0, $sda, $scl, 400000
i2c.close: bus
set bus to nil
```

Handles are volatile. Close them and remove them from top-level project slots
before `save`. Reopen required resources from `boot` after restore.

## The Image, Save, And Boot

Frothy starts with a firmware-owned base image and adds your top-level bindings
to an overlay image.

```frothy
threshold is 500
to alarm [ when adc.read: $a0 > threshold [ led.on: ] ]
```

`save` writes the overlay to persistent storage. `restore` replaces the live
overlay with that saved overlay. `clear` removes the live overlay but leaves the
saved copy available. `dangerous.wipe` removes both.

```frothy
save
clear
restore
```

If the top-level `boot` slot holds Code after restore, Frothy runs it before
returning to the prompt.

```frothy
boot is fn [
  led.off:
  wifi.connect:
]
save
```

On an ESP32 board, safe boot starts the board without a bad saved program. On
an RP2040 board, Ctrl-C stops a `boot` that does not end. The [image and persistence reference](/reference/device/image-and-persistence/)
covers the full lifecycle.

## The Prompt Is Part Of The Language Experience

The prompt evaluates expressions and installs definitions. It also provides
inspection commands without colons.

```frothy
words
see blink
status
events
mem
```

- `words` lists visible names.
- `see name` reconstructs a definition or describes a value.
- `status` reports the current session and runtime profile.
- `events` lists active event bindings.
- `mem` reports heap, slots, pending code, objects, and event capacity. Use
  `mem heap`, `mem slots`, `mem code`, `mem objects`, or `mem events` for one
  group.
- `clear` removes the live overlay and returns to the base image.

Host tooling also uses `apply HEX`, `run HEX`, `install-library`,
`install-user`, and `wipe-user`. They are prompt protocol or installation-tier
commands rather than source-language forms; their exact contracts are in the
[word catalog](/reference/words/#apply).

Press Ctrl-C to abandon incomplete multiline input or interrupt running code.
Frothy checks interrupts at safe points and returns the prompt to a usable
state.

## Source Files And Includes

A `.fr` file contains the same top-level definitions and expressions you type
at the prompt.

```frothy
to main [
  led.blink: 3, 75
]

main:
```

`include "helper.fr"` is a host-side `frothy` tool directive. The CLI resolves
it before sending source to the device. It is not device language syntax and
does not create a runtime word.

## What To Open Next

- [Word catalog](/reference/words/) — every current form, command, constant,
  helper, and ESP32 word in a searchable list.
- [Modules](/reference/modules/) — broad usage guides for GPIO, Wi-Fi, I2C,
  text, signals, BLE, and the rest of the built-in surface.
- [Device & sessions](/reference/device/) — prompt behavior, persistence,
  diagnostics, recovery, and tooling sessions.
- [Toolchain](/reference/toolchain/) — projects, source files, CLI commands,
  builds, flashing, and editor support.
