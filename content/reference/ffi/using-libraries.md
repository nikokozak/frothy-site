---
title: "Using Libraries"
weight: 1
description: "Add pure-Frothy or native libraries to a project through [deps] in frothy.toml."
tags: [libraries, frothy.toml]
---

Libraries live in folders containing a `lib.fr` file and an optional `lib.toml` manifest. Some are pure Frothy; others also compile C source into the firmware.

Declare dependencies under `[deps]` in `frothy.toml`:

```toml
name   = "stage-lights"
board  = "esp32_devkit_v1"

[deps]
servo = { git = "https://github.com/nikokozak/frothy-servo", rev = "a2e4c5fbe31105fbb2098be974a7bf0dbe1de37a" }
blink = { path = "libs/blink" }
```

Every dependency is either:

- `git`, pinned to a commit SHA (`rev`) or branch (`branch`)
- `path`, pointing to a local folder relative to the project

Run `frothy build` to fetch git dependencies and compile everything into the firmware image, or `frothy fetch` if you just want to pull the repos down first:

```sh
frothy fetch
frothy build
```

Fetched git checkouts are cached under `$FROTH_HOME/deps/<host>/<owner>/<repo>/<rev>/`.

## Working example

[frothy-servo](https://github.com/nikokozak/frothy-servo) is the simplest public example: four pure-Frothy words over PWM under an MIT license. Pin its URL and commit SHA in `[deps]` and build.

That is the order worth following in general: pull in an existing library if one fits, write a pure-Frothy library when you want to share your own words, and drop down to C native words only when timing or an SDK driver genuinely demands C.
