---
title: "Guide"
weight: 1
aliases:
  - /guide/concepts/
  - /guide/11-where-to-go-next/
  - /guide/10-where-to-go-next/
description: "Six short bench projects that take you from a freshly flashed board through live redefinition, events, flash recovery, plotting, buffers, handles, and AI audition."
---

This six-part walkthrough takes you from a freshly flashed board to using Frothy comfortably on real projects. Each chapter builds something small on a live board and introduces the language, the browser editor, and the serial tools in the order you actually run into them.

## What you need

- Any one of the seven [supported boards](/boards/) flashed with Frothy (see [Get Started](/start/) if you haven't flashed yours yet) and a USB data cable.
- Either interface below to talk to your board (skim its short tour before Chapter 1 if you are new to it):
  - **Browser editor (recommended):** open [app.frothy.dev/editor](https://app.frothy.dev/editor) in desktop Chrome, Edge, or Opera. [Using the Browser Editor](/guide/editor/) covers connecting, running a single line vs. a whole block, **Plot**, and **Controls**.
  - **Terminal & CLI:** run `frothy connect` and `frothy send` (or use any `115200 8N1` serial monitor). [Using the Terminal & CLI](/guide/terminal/) covers inline semicolon blocks, `.fr` files, and Ctrl-C recovery.

Chapters 4 and 6 highlight browser **Plot**, **Controls**, and **Agent** features alongside the equivalent terminal commands. You can work through all six chapters with just a bare board and USB cable. Where a step uses an onboard LED (`$led_builtin`), an onboard button (`$boot_button`), or an analog pin (`$a0`), each chapter shows the physical hardware version first and gives an equivalent path for boards that omit that part (`NodeMCU ESP-32S` and `XIAO ESP32C3` have no onboard LED, and RP2040 boards have no `$boot_button`).

## Chapters

1. [1. First Live Session](/guide/01-first-live-session/): connect to the prompt, read error carets and notices, start a periodic heartbeat, and redefine it live while it runs.
2. [2. State and Events](/guide/02-state-and-events/): build a three-mode tap controller using top-level state, `here` locals, GPIO inputs, and debounced button events.
3. [3. Persistence and Recovery](/guide/03-persistence-and-recovery/): make your program survive power loss with `boot` and `save`, compare `clear` vs. `restore`, and practice safe-boot recovery.
4. [4. Bench Tools and Files](/guide/04-bench-tools-and-files/): stream live waveforms or sensor readings into **Plot**, drag sliders in **Controls**, and move from prompt snippets into `.fr` files with `frothy send` and `include`.
5. [5. Data, Buffers, and Errors](/guide/05-data-buffers-and-errors/): build a rolling sample recorder with `cells`, `record`, a reusable `buffer:`, `console.read-line:`, and `attempt`/`rescue` while checking live table usage with `mem`.
6. [6. Handles and AI Audition](/guide/06-handles-and-ai-audition/): drive PWM brightness, handle `notice 100` on `save` by reopening hardware in `boot`, and pair a local AI agent to audition **Candidate B** in RAM.

If you already know the workflow and want a lookup reference instead, jump to the [Manual](/manual/) or the [Function Catalog](/reference/words/). Because the Guide uses board pins, timers, and flash recovery, it expects a connected board; if you do not have hardware plugged in yet, start with [Exercises](/tutorials/) using **Run in browser** in the [browser editor](https://app.frothy.dev/editor).
