---
title: "Using the Browser Editor"
url: /guide/editor/
weight: 10
companion: true
description: "A quick tour of the Frothy browser editor: connecting over USB, running a single line versus a whole block, splitting the layout, and using Plot and Controls."
---

The [browser editor](https://app.frothy.dev/editor) is the fastest way to work through Frothy because you do not have to install anything locally and multi-line code blocks, live plots, and sliders work out of the box. Connecting to a physical board over USB Web Serial requires desktop Chrome, Edge, or Opera because Safari and Firefox do not support Web Serial. If you do not have a board plugged in, **Run in browser** works in modern browsers that support WebAssembly and cross-origin isolation.

## Connecting and finding your way around

Plug a flashed board into USB, open [app.frothy.dev/editor](https://app.frothy.dev/editor), and click **Connect** in the top right of the editor bar. Pick the board's serial port from the browser dialog. If the board is stuck in a loop and does not answer right away, click **Interrupt and connect** so the editor sends Ctrl-C before checking the prompt.

<figure class="tech-fig">
  <img src="/images/guide/editor-workbench.png" alt="Frothy browser editor showing the Files sidebar on the left, code editor in the middle with a highlighted repeat block, action buttons below, and Output, Plot, and Controls tabs at the bottom.">
  <figcaption>The browser editor workbench: project files on the left, live Frothy source in the middle, action buttons below the code, and Output, Plot, Controls, and Console input underneath.</figcaption>
</figure>

The main parts you will use right away:

- **Files (left sidebar):** holds `main.fr`, `frothy.toml`, and any extra `.fr` files you add with `+`. Changes autosave in your browser automatically.
- **Examples dropdown:** loads small runnable sketches (`Hello`, `Blink`, `Live Pulse Synth`, and others) if you want a reference file to experiment with.
- **Action buttons below the code:** **Run Line** (`Cmd/Ctrl+Enter`), **Run File** (`Cmd/Ctrl+Shift+Enter`), **Save to Device** (runs `save`), and **Interrupt** (sends Ctrl-C without closing USB).
- **Output / Plot / Controls:** shows every line sent to and received from the board, graphs `print.value:` streams, and attaches sliders to integer variables.
- **Console input (bottom bar):** opens when a running function calls `console.read-line:` so you can type plain text data and click **Send input** (for one-off Frothy commands like `words` or `see beat`, run a line from the code pane or open **Browse Words** in the toolbar).

## Running a single line vs. running a whole block

This is the one editor behavior worth knowing before you start Chapter 1. When you press **Run Line** (`Cmd/Ctrl+Enter`) or click the `▶` button in the line-number gutter, the line your cursor is on decides whether the editor runs one line or a whole `[ ... ]` block:

- **To run a whole block** (such as `repeat 3 [ ... ]` or `beat is fn [ ... ]`), place your cursor on the **opening line** (with `[`) or the **closing line** (`]`), or select the entire block, then press **Run Line** (`Cmd/Ctrl+Enter`) or click `▶` on that line.
- **To run one line inside a block by itself**, place your cursor on that inner line (such as `led.on:` on line 7) and press **Run Line** or click its gutter `▶`. That lets you test one step inside a function without running the rest of the block.

Hovering over the line-number gutter highlights every line that will run in green so you can check the exact span before you click.

<figure class="tech-fig">
  <div class="shot-pair">
    <div class="shot-pair-item">
      <img src="/images/guide/editor-target-block.png" alt="Hovering line 6 (repeat 3 [) highlights lines 6 through 11 in green.">
      <p class="shot-pair-label">Line 6 (opening line): runs the whole block (lines 6-11).</p>
    </div>
    <div class="shot-pair-item">
      <img src="/images/guide/editor-target-line.png" alt="Hovering line 7 (led.on:) highlights only line 7 in green.">
      <p class="shot-pair-label">Line 7 (inside the block): runs only led.on:.</p>
    </div>
  </div>
  <figcaption>The gutter preview shows exactly what Run Line will send: opening or closing lines select the whole block, while lines inside the brackets run on their own.</figcaption>
</figure>

Two extra shortcuts save time once your files grow:

- **Right-click any gutter line** to pin that line or block to the pin button in the upper-right corner of the code pane, so you can re-run it with one click while editing elsewhere in the file.
- **Run File** (`Cmd/Ctrl+Shift+Enter`) sends every form in the active file from top to bottom. Running `main.fr` runs `wipe-user` first so you start from clean user definitions; running any other `.fr` file layers onto the live session without wiping it.

## Running without a board (Run in browser) {#running-without-a-board}

Click **Run in browser** next to **Connect** to run core Frothy inside a browser Web Worker via WebAssembly. It works in modern browsers with cross-origin isolation and matches standard ESP32 core limits (`4,178` bytes of pending code, `32`-element `Cells`, and `24` call depth; note that the XIAO ESP32C3 has `1,114` pending code bytes). Pure-language sketches and the [Exercises](/tutorials/) run unchanged.

Three details differ from a physical board:

- **Core language only:** GPIO, ADC, PWM, I2C, UART, Wi-Fi, BLE, and background events (`every`, `after`, `on`) require a connected board and report an error in browser mode. Board-only sketches in the **Examples** menu are marked `(board only)`.
- **Board-only tools are hidden:** **Save to Device**, **Try A/B**, and AI **Agent** pairing stay hidden while the browser runtime is active. **Plot**, **Controls**, **Browse Words**, **Run Line**, **Run File**, and **Interrupt** all work as usual.
- **Session lifetimes:** Your `.fr` source files autosave in the browser (and to your account if you are signed in). Running definitions and in-session `save`/`restore` snapshots live only in worker RAM, so they clear when you click **Disconnect** or reload the page. **Run File** on `main.fr` sends `wipe-user` first, which clears previous running definitions and any in-session `save` before running the file.

## Split layout, Plot, Controls, and Agent

Click the two-pane split button next to **Connect** whenever you want code on the left and **Output**, **Plot**, or **Controls** side-by-side on the right.

<figure class="tech-fig">
  <img src="/images/guide/editor-split-plot.png" alt="Frothy browser editor in horizontal split view with Frothy source and an inline Tune chip on the left and the Plot panel on the right.">
  <figcaption>Split view with code on the left (showing the inline Tune button beside rate is 500) and the Plot tab open on the right.</figcaption>
</figure>

- **Tune (`↗ Tune`):** appears automatically next to top-level integer variables like `rate is 500`. Clicking it adds a live slider in **Controls** that updates the value in RAM as you drag, with a **Write to code** button to copy the tuned number back into your file.
- **Plot:** charts numeric lines printed with `print.value: "label", value` up to four traces at a time.
- **Agent:** generates a local pairing token if you want a CLI or MCP AI client to observe live output and propose **Candidate B** edits in RAM.

You are ready to start [1. First Live Session](/guide/01-first-live-session/). For the full shortcut list and VS Code setup, see the [Editor Reference](/reference/toolchain/editor/).
