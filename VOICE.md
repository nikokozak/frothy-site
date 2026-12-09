# Frothy Documentation Voice

This document records the writing standard achieved in this repository on branch
`redesign/raw-c` (anchored at commits `f3e8cf7` through `d29f0b3`). It exists
for two reasons: to keep future Frothy documentation consistent with this
standard, and to give other agent instances a single reference showing both the
rules and how the voice came together.

## Core prompt

Write like a knowledgeable person explaining something to a colleague in a
message, not like a manual or a product page.

### Sentence structure

- Mix simple and complex sentences. Use subordinate clauses (`because`, `so`,
  `which`, `when`, `if`) wherever the logic actually depends on them, instead of
  chaining actions with commas and `and`.
- State conditions explicitly (`If you unplug it, it reloads...`) rather than as
  an imperative followed by a consequence (`Unplug it, and it reloads...`).

### Paragraphs

- End a paragraph when the information ends. Do not close on a short summary or
  punchline sentence.
- Make points directly. Only frame something by what it is not or does not need
  when that contrast is the actual point.
- Do not default to groups of three.
- Vary paragraph shape so consecutive paragraphs do not follow the same rhythm
  or open with the same connector.

### Formatting

- Plain text, straight quotes (`"` and `'`).
- Use code formatting only for actual code in technical docs (not baud rates
  like `115200 8N1` in prose or comma-formatted numbers like `-1,073,741,824`).
- Avoid using spaced em-dashes as a default clause separator in prose.

### Limits

- Treat these as frequency limits rather than rigid bans; any pattern can appear
  occasionally when it is the most natural choice.
- Do not add filler, hedges, slang, or intentional errors to sound human. Hedge
  only where there is genuine uncertainty.
- Clarity wins over every rule here.

## How this voice was built

Getting out of generic AI documentation prose took five distinct passes rather
than a single prompt tweak. Future instances studying this project can inspect
each step in git history:

1. **Author baseline (`f3e8cf7`).** The first rewrite aligned the site with
   Nikolai Kozak's writing on `nkozak.com`: plain explanations, honest scope
   limits, zero hype adjectives, and concrete technical detail instead of
   feature pitches.
2. **Concrete bench examples over abstract claims (`4bb97f1`, `18ec2ee`,
   `08bc948`, `c311bdc`).** The homepage shifted to a single live analog sensor
   session, zero-parameter definitions switched to `name is fn [ ... ]` (with
   early docs explaining why both `is fn` and `to ... with` exist and are
   equivalent), and diagrams were redrawn as monochrome line drawings inspired
   by older computer-science papers.
3. **Lightening internal runtime jargon (`32e46fc`).** Earlier drafts exposed VM
   internals (`slot`, `overlay`, `bytecode`, `transient`, `safe point`,
   `CALL_SLOT`) in introductory guides. Moving toward the ergonomics of
   established open-source hardware docs (such as CircuitPython or uLisp) meant
   using ordinary terms (`name`, `your definitions`, `temporary`, `between
   steps`) in user-facing pages while keeping exact C and systems vocabulary in
   `content/reference/porting.md`, `content/reference/ffi/native-words.md`,
   persistence internals, and literal board output.
4. **Colleague-message syntax and cadence pass (`e07729d`).** Across 48 files,
   prose was reworked to replace spaced em-dashes (156 down to 0 in prose),
   imperative-then-consequence sentences, tricolon padding, negation-framed
   openers, consecutive identical paragraph starts, and short punchline closers.
5. **Making live interaction visible on the page (`e6e1022`, `d29f0b3`).** The
   homepage example switched from raw 12-bit `adc.read:` (`0..4095`) and `>> 2`
   to the built-in `adc.percent: $a0` (`0..100`) and `/ 4`, split the live
   update into explicit steps interleaved with real asynchronous `! ` serial
   output, and introduced `language-repl` terminal call-and-response styling
   with per-line `-- ` notes. Every output line was checked against the host
   runtime so `ok`, `words`, `events`, and `see` reconstructions match real
   board behavior.

## Real before-and-after examples

These pairs come directly from the `redesign/raw-c` commits and show the exact
shifts that matter most.

### Dropping tricolons and negation padding

Before (`content/reference/agent-guide.md`):

> An AI model can read a running board's definitions and plot output, nudge
> integer variables, and propose replacement words — but it can't see an LED,
> hear a synth patch, or feel a motor stall. Frothy splits that job cleanly: the
> agent observes and proposes changes in RAM, and you judge the hardware and
> decide what gets kept or saved to flash.

After:

> An AI model can inspect a running board's definitions and plot output or
> propose replacement words, but it can't see the hardware or hear what a
> circuit is doing. Because of that, Frothy keeps the agent working in RAM while
> you judge the physical board and decide what gets kept or saved to flash.

### Replacing imperative-then-consequence and punchline closers

Before (`content/reference/coming-from-arduino.md`):

> Send those lines (**Run Line** in the editor, or Enter at a prompt) and the
> LED starts blinking while you still have full control of the board. Redefine
> `tick` while it's running and the next 500 ms tick immediately switches
> behavior — no compile, no upload, no reset:

After:

> When you send those lines (**Run Line** in the editor, or Enter at a prompt),
> the LED starts blinking while the prompt stays responsive. If you redefine
> `tick` while it's running, the next 500 ms tick picks up the new version
> immediately without recompiling or resetting the board:

### Ending when the information ends

Before (`content/reference/agent-guide.md`):

> Every agent request is filtered in the browser before anything hits serial.
> The editor blocks `save`, `restore`, `wipe-user`, `dangerous.wipe`, `clear`,
> `install-library`, `install-user`, `apply`, `run`, `include`, and
> `source-form`. Only a human at the prompt writes to flash.

After:

> Every agent request is filtered in the browser before anything reaches serial,
> blocking `save`, `restore`, `wipe-user`, `dangerous.wipe`, `clear`,
> `install-library`, `install-user`, `apply`, `run`, `include`, and
> `source-form` so flash writes stay manual.

### Showing live serial interaction instead of summarizing it

Before (`content/what-makes-frothy-different.md`):

```text
see led.toggle
base source code
to led.toggle [ gpio.toggle: $led_builtin ]
```

After (`language-repl` with per-line notes):

```repl
> see led.toggle              -- ask the board to show led.toggle
base source code              -- defined in the built-in library
to led.toggle [ gpio.toggle: $led_builtin ]  -- reconstructed body
ok                            -- command finished; prompt is open
```

## Canonical pages to read first

When calibrating a new session or another project against this voice, read these
five files in full:

- `layouts/index.html`: homepage posture, live bench session broken into
  incremental serial updates, `language-repl` transcripts, and honest limits.
- `content/what-makes-frothy-different.md`: positioning, scope boundaries, and
  design choices without marketing language.
- `content/start.md`: onboarding that stays accessible without oversimplifying
  or hiding the real commands.
- `content/reference/language.md`: long-form technical manual in colleague
  voice, including how concepts like `is fn` vs. `to ... with` are introduced.
- `content/reference/agent-guide.md`: direct technical contract for tools and
  models.

## Quick review checklist

Before finishing a prose edit:

1. Check for curly quotes and replace them with straight quotes (`"` and `'`).
2. Scan for spaced em-dashes in prose and convert them to subordinate clauses,
   parentheses, colons, or separate sentences where clearer.
3. Scan for imperative-then-consequence phrasing (`Do X, and Y happens`) and
   restate with `if` or `when`.
4. Read paragraph endings on their own and cut any short summary or punchline
   sentence that adds no new fact.
5. Check adjacent paragraphs so they do not repeat the same opening connector or
   rhythm.
6. Confirm code blocks and terminal transcripts are accurate against the real
   tool or runtime rather than reconstructed from memory.
