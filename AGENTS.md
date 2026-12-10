# Frothy Site Guide

This repository owns the public Frothy website and documentation (`frothy.dev`).
Read [VOICE.md](./VOICE.md) before writing or editing any prose here.

## Voice standard

Public documentation and site copy in this repository follow the voice benchmark
established on `redesign/raw-c` (commits `f3e8cf7` through `d29f0b3`) and
documented in [VOICE.md](./VOICE.md). That standard supersedes the umbrella
ASD-STE100 rule for `site/` documentation whenever the two differ, while keeping
technical accuracy first.

The short version:

- Write like a knowledgeable person explaining something to a colleague in a
  message, not like a manual or a product page.
- Mix simple and complex sentences, using subordinate clauses (`because`, `so`,
  `which`, `when`, `if`) where the logic depends on them instead of chaining
  clauses with commas and `and`.
- State conditions explicitly (`If you unplug it, it reloads...`) instead of
  using an imperative followed by a consequence (`Unplug it, and it reloads...`).
- End a paragraph when the information ends instead of closing on a punchline or
  summary sentence.
- Make points directly, using negation framing only when that contrast is the
  actual point.
- Avoid defaulting to groups of three, and vary consecutive paragraph openings
  and shapes.
- Use straight quotes, avoid spaced em-dashes in prose, and use code formatting
  only for actual code.
- Keep internal runtime vocabulary (`slot`, `overlay`, `bytecode`, `transient`,
  `safe point`) light in user-facing pages while keeping exact low-level terms
  in `porting.md`, `native-words.md`, literal board output, and persistence
  internals.

Read [VOICE.md](./VOICE.md) for the full derivation, before/after examples, and
the canonical reference pages to calibrate against.

## Code and transcript conventions

- Use `name is fn [ ... ]` for zero-parameter functions and
  `to name with a, b [ ... ]` for parameterized functions. Keep literal `see`
  output as `to name [ ... ]` because that is what the board prints.
- Use "function" rather than "word" in documentation prose and comments past the
  brief introductory note explaining that Frothy borrows "word" from Forth (which
  is why the firmware `words` command and notices use it). Keep literal firmware
  output (`words`, `notice: word not called (102)`, `notice: base word replaced (103)`)
  and editor UI button labels (`Browse Words`) unchanged.
- Use `language-repl` (```` ```repl ```` in Markdown or
  `<code class="language-repl">` in templates) for terminal call-and-response
  blocks. Show real `> ` prompts, board replies, `! ` async event lines, and
  `ok` status lines, with aligned `-- ` notes where they clarify what happened
  on the wire.
- Keep `<pre>` lines at or under 66 characters on the homepage and reference
  pages so code blocks do not scroll horizontally at desktop widths.
- When changing examples or transcripts, check them against the host runtime in
  `../core/` when a build is available so `see`, `words`, `events`, and `ok`
  replies match real board output.

## Verification

Run the smoke script before committing:

```sh
./tools/smoke.sh
```

It rebuilds the site with Hugo and verifies routes, aliases, search index terms,
catalog anchors, JSON exports, AI endpoints (`/llms.txt`, `/llms-full.txt`),
and JS syntax.
