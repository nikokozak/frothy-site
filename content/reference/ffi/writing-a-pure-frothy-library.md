---
title: "Writing a Pure-Frothy Library"
weight: 2
description: "Package reusable Frothy functions with lib.fr and an optional lib.toml manifest."
tags: [libraries]
---

A pure-Frothy library is a directory containing `lib.fr` and an optional `lib.toml`, with no C files or build scripts.

`lib.toml`:

```toml
name    = "servo"
version = "0.1.0"
boards  = ["host", "esp32_devkit_v1"]
```

`lib.fr`:

```frothy
-- Attach a servo on a pin. Returns a PWM handle for the other functions.
to servo.attach with pin [ pwm.open: pin, 50 ]

-- Move to an angle from 0 to 180 degrees.
to servo.write with servo, angle [ pwm.write: servo, map: angle, 0, 180, 250, 1250 ]
```

`boards` restricts which targets can compile against the library. If you skip `lib.toml` altogether, the library implicitly supports every board and takes its name from its folder name. If you do include `lib.toml`, its `name` has to match the folder name.

Once you push the directory to GitHub, anyone can pin it by URL and commit SHA in their `frothy.toml`. [frothy-servo](https://github.com/nikokozak/frothy-servo) is a real working template to copy from.
