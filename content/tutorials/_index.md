---
title: "Examples"
weight: 2
aliases:
  - /examples/
description: "Small hardware sketches, live plotting and tuning walkthroughs, AI candidate audition, and standalone language exercises."
---

Small, concrete sketches you can run right away in the [browser editor](https://app.frothy.dev/editor) or from the `frothy` CLI.

## Live hardware and tuning

- [Live Tuning and AI Candidate Audition](/tutorials/live-tuning-and-agent-audition/): run a live signal loop, chart it in **Plot**, drag sliders in **Controls**, and A/B test AI-proposed code in RAM.
- [Blink an LED](/tutorials/blink-an-led/): start a periodic timer, redefine what it does mid-run, inspect it with `see`, and commit with `save`.
- [Read a Button](/tutorials/read-a-button/): read a digital input, invert an active-low switch cleanly, and catch individual presses.
- [Read a Sensor and Plot](/tutorials/read-a-sensor/): sample `$a0`, stream readings to **Plot** with `print.value:`, and move a threshold live.
- [Fade an LED with PWM](/tutorials/fade-an-led/): open a PWM handle, drive duty cycles, and wire up a brightness slider.

## Pure language exercises

No breadboard needed — these run on any connected board or on the local host build:

- [Build a Calculator](/tutorials/build-a-calculator/): top-level state, small composable words, and passing words as values.
- [Advent of Code: Safe Dial](/tutorials/advent-of-code-safe-dial/): fixed `Cells` arrays and modular wrap-around.
- [Advent of Code: Grid Scan](/tutorials/advent-of-code-grid-scan/): flattened 2D `Cells` with bounds checks and nested `repeat` loops.
