---
title: "Editor"
weight: 3
description: "Browser editor (Run Line, Plot, Controls, Try A/B, and Agent pairing) and VS Code extension."
aliases:
  - /reference/editor/
  - /reference/vscode/
tags: [editor, plot, controls, agents, vs code]
---

You do not need a special editor to use Frothy. Any text editor with `frothy send file.fr`, or any serial terminal at `115200 8N1`, works directly.

## Browser Editor

The [browser editor](https://app.frothy.dev/editor) talks to a connected board over Web Serial in desktop Chrome, Edge, or Opera.

- **Connect / Interrupt** — Connect opens the Web Serial picker and verifies the board profile. If a `forever` loop holds the prompt, **Interrupt and connect** sends Ctrl-C first. **Interrupt** stops running code without disconnecting.
- **Run Line / Run File** — **Run Line** (`Cmd/Ctrl+Enter`) sends the selection or the form at the cursor. **Run File** sends the open file with local `include` directives resolved; running `main.fr` clears user definitions first, while other files run into the live session.
- **Browse Words** — Queries the live board for user-defined and built-in words and displays definitions with `see`. Live device words also join autocomplete.
- **Pin** — Saves one line or block as a one-click rerun action while you edit definitions elsewhere in the file.
- **Plot** — Open **Plot** beside **Output** (or select **Plot** on a `print.value:` line with `Ctrl/Cmd+Alt+P`) to chart decimal lines such as `123`, `light:123`, or `light:123 temp:24.5`. Plot tracks up to four signals (4,096 samples each) with minimum, maximum, mean, count, **Hold** / **Resume**, and explicit gain/offset calibration.
- **Live Controls** — Select **Tune** on any top-level integer binding (`cutoff is 4500`) or open **Controls** beside **Plot** to attach a live slider. Moving a slider sends `set <name> to <int>` quietly in RAM. Select **Write to code** on the control card to write the tuned number back to your `.fr` file.
- **Try A/B Audition and AI Agent Pairing** — Select **Agent** in the header to create a project-scoped pairing token and copy the **MCP JSON** block for `tools/frothy-agent/frothy-agent.mjs`. When an agent proposes code, the editor stages **Candidate B** with an inline diff. Alternate **A: Current** and **B: Candidate** in RAM while timers and **Plot** continue running. Select **Keep B** to save into your `.fr` file, or **Discard** to restore Candidate A. The browser blocks `save`, `restore`, `wipe-user`, `dangerous.wipe`, `clear`, and library install commands on agent requests. See [Agent and MCP Guide](/agent-guide/).
- **Local Projects** — Edits autosave locally in the browser; accounts support explicit private saves on `app.frothy.dev`, and Download exports your `.fr` files at any time.

## VS Code Extension

Install **Frothy** from the VS Code Marketplace (publisher: **NikolaiKozak**) for local `.fr` and `.frothy` files. The extension runs one `frothy session --records` child process and requires the `frothy` CLI on your `PATH` (or set via `frothy.binaryPath`).

### Shortcuts

```text
Cmd/Ctrl+Enter          Run Form
Cmd/Ctrl+Shift+Enter    Run File
Cmd/Ctrl+Alt+R          Rerun
Cmd/Ctrl+Alt+.          Interrupt while running
```

### Commands And Settings

Common commands in the Command Palette: `Frothy: Connect`, `Frothy: Run Form`, `Frothy: Run File`, `Frothy: Browse Words`, `Frothy: Inspect Word`, `Frothy: Show Status`, `Frothy: Memory`, `Frothy: Save Overlay`, `Frothy: Restore Overlay`, and `Frothy: Interrupt`.

Settings: `frothy.binaryPath`, `frothy.port`, `frothy.baud`, and `frothy.autoConnect`.

For local development builds of the extension:

```sh
make vsix
code --install-extension editors/vscode/frothy-VERSION.vsix
```
