---
title: "Examples"
weight: 2
aliases:
  - /examples/
description: "Task-shaped live hardware experiments, sensor plotting, AI candidate audition, and language exercises."
---

These pages start from a concrete hardware or live-coding task. Every hardware example works in both the [browser editor](https://app.frothy.dev/editor) and the `frothy` CLI.

## Live Experiments And Hardware

- [Live Tuning and AI Candidate Audition](/tutorials/live-tuning-and-agent-audition/) — Combine `every`, live **Controls** sliders, `print.value:` **Plot** charting, and `Candidate B` audition with an AI agent in RAM.
- [Blink an LED](/tutorials/blink-an-led/) — Start a periodic blink event, redefine its behavior while it runs, inspect with `see`, and commit with `save`.
- [Read a Button](/tutorials/read-a-button/) — Read a digital input and trigger behavior on a press.
- [Read a Sensor and Plot](/tutorials/read-a-sensor/) — Sample an analog pin with `adc.read:`, stream named samples with `print.value:`, and tune a live threshold.
- [Fade an LED with PWM](/tutorials/fade-an-led/) — Open a PWM handle, shape duty cycles, and attach a live brightness slider.

## Pure Language Exercises

These exercises run on any connected board or on the host build with no extra wiring:

- [Build a Calculator](/tutorials/build-a-calculator/) — Named top-level state and small arithmetic words.
- [Advent of Code: Safe Dial](/tutorials/advent-of-code-safe-dial/) — Fixed `Cells` storage and modular arithmetic.
- [Advent of Code: Grid Scan](/tutorials/advent-of-code-grid-scan/) — Flattened 2D `Cells` with nested `repeat` loops.
