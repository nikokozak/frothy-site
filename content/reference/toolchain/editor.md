---
title: "Editor"
weight: 3
description: "The browser editor (Run Line, Plot, Controls, Try A/B, Agent pairing) and the VS Code extension."
aliases:
  - /reference/editor/
  - /reference/vscode/
tags: [editor, plot, controls, agents, vs code]
---

Any text editor paired with `frothy send`, or any serial terminal at `115200 8N1`, talks to the same prompt. The browser editor and VS Code extension are optional tools that make live tuning, plotting, and sending forms faster.

## Browser editor

The [browser editor](https://app.frothy.dev/editor) connects straight to a board over Web Serial in desktop Chrome, Edge, or Opera (Safari and Firefox don't expose Web Serial). If you do not have a board plugged in, **Run in browser** runs core Frothy in session RAM via WebAssembly in modern browsers that support cross-origin isolation. For a visual walkthrough with screenshots, see [Using the Browser Editor](/guide/editor/).

- **Connect / Run in browser / Interrupt:** **Connect** opens the browser's serial picker and verifies the connected board. If a `forever` loop is hogging the prompt, **Interrupt and connect** sends Ctrl-C first. **Run in browser** starts an isolated in-tab WebAssembly session for core Frothy (hiding **Save to Device**, **Try A/B**, and AI **Agent**, and refusing hardware I/O and `every`/`after`/`on` events). **Interrupt** breaks out of running code without dropping the session.
- **Run Line / Run File:** **Run Line** (`Cmd/Ctrl+Enter`) sends your active text selection if you have one, the whole `[ ... ]` block when your cursor is on its opening or closing line, or just that single line when your cursor is inside a block. Hovering the line-number gutter highlights the exact lines that will run, and clicking `▶` runs them. **Run File** resolves local `include` lines and sends the whole file. Running `main.fr` runs `wipe-user` first so you start from clean user definitions; running any other file loads into the live session as-is.
- **Browse Words:** Queries the live chip for both user and base functions and lets you read any definition via `see`. Live device functions also feed autocomplete.
- **Pin:** Pins one line or block as a one-click rerun button while you edit definitions elsewhere in the file.
- **Plot:** Open **Plot** beside **Output** (or click **Plot** next to a `print.value:` line with `Ctrl/Cmd+Alt+P`) to chart incoming numeric lines (`123`, `light:123`, or `light:123 temp:24.5`). Tracks up to 4 signals (4,096 samples each) with live min, max, mean, sample count, **Hold** / **Resume**, and optional gain/offset scaling.
- **Live Controls:** Click **Tune** on any top-level integer binding (`cutoff is 4500`) or open **Controls** next to **Plot** to attach a slider. Dragging it sends `set <name> to <int>` quietly in RAM without pausing timers. Click **Write to code** on a control card once you like a value to bake it back into your `.fr` source.
- **Try A/B audition and Agent pairing:** Click **Agent** in the header to generate a project-scoped pairing token, download `frothy-agent.mjs`, and copy the **MCP JSON** block or shell exports. Proposals from an agent land in the Audition bar as **Candidate B** with an inline diff rather than running right away. Flip between **A: Current** and **B: Candidate** in RAM while timers and **Plot** stay live, then hit **Keep B** to write into your `.fr` file or **Discard** to put Candidate A back. The editor blocks `save`, `restore`, `wipe-user`, `dangerous.wipe`, `clear`, and library install commands on all agent requests. See [Agent and MCP Guide](/agent-guide/).
- **Projects and export:** Edits autosave locally in the browser; signing in on `app.frothy.dev` adds private project saves, and **Download** exports plain `.fr` files anytime.

## VS Code extension

Install **Frothy** from the VS Code Marketplace (publisher `NikolaiKozak`) for local `.fr` and `.frothy` files. It spawns a single `frothy session --records` child process, so it needs the `frothy` CLI on your `PATH` (or configured via `frothy.binaryPath`).

### Shortcuts

```text
Cmd/Ctrl+Enter          Run Form
Cmd/Ctrl+Shift+Enter    Run File
Cmd/Ctrl+Alt+R          Rerun
Cmd/Ctrl+Alt+.          Interrupt while running
```

### Commands and settings

Command Palette actions: `Frothy: Connect`, `Frothy: Run Form`, `Frothy: Run File`, `Frothy: Browse Words`, `Frothy: Inspect Word`, `Frothy: Show Status`, `Frothy: Memory`, `Frothy: Save Overlay`, `Frothy: Restore Overlay`, and `Frothy: Interrupt`.

Settings: `frothy.binaryPath`, `frothy.port`, `frothy.baud`, and `frothy.autoConnect`.

If you're building the extension locally from a source checkout:

```sh
make vsix
code --install-extension editors/vscode/frothy-VERSION.vsix
```
