---
title: "Native Functions"
weight: 3
description: "Expose C functions as Frothy functions through lib.toml, the tagged value ABI, and firmware builds."
aliases:
  - /reference/ffi/how-it-works/
  - /reference/ffi/project-ffi/
  - /reference/ffi/board-ffi-example/
  - /reference/ffi/project-ffi-example/
advanced: true
tags: [libraries, native, c]
---

When a driver needs DMA, tight hardware timing, or an Espressif/Pico SDK API that Frothy doesn't expose directly, write it in C and register it as a native function inside a library. From Frothy code, calling a native function looks identical to calling any other function, with no separate FFI syntax.

Add `[extension]` for your `.c` files and one `[[natives]]` entry per exposed function in `lib.toml`:

```toml
name    = "neopixel"
version = "0.1.0"
boards  = ["esp32_devkit_v1"]

[extension]
sources = ["native/neopixel.c"]

[[natives]]
name       = "neopixel.show"
arity      = 1
c_function = "fr_lib_neopixel_show"
```

- `[extension].sources` lists `.c` paths relative to the library root.
- Each `[[natives]]` block binds a Frothy function `name` and fixed `arity` to a C symbol.
- Function names usually follow `<lib>.<name>`. Letters, digits, `.`, `_`, and `-` are allowed, as long as the name doesn't start with `-` or a digit.

## C ABI

Every native C function uses this exact signature:

```c
#include "runtime.h"
#include "tagged.h"
#include "types.h"

fr_err_t fr_lib_neopixel_show(fr_runtime_t *runtime, const fr_tagged_t *args,
                              uint8_t arg_count, fr_tagged_t *out) {
  fr_int_t count = 0;
  FR_TRY(fr_tagged_decode_int(args[0], &count));
  /* ... drive the hardware ... */
  return fr_tagged_encode_int(count, out);
}
```

Arguments and return values cross the boundary as `fr_tagged_t`:

- Decode integers with `fr_tagged_decode_int(args[i], &n)` (into `fr_int_t`).
- Check types with `fr_tagged_is_int`, `fr_tagged_is_nil`, `fr_tagged_is_bool`, or `fr_tagged_is_falsy`.
- Write the result into `*out` using `fr_tagged_encode_int(v, out)` or `fr_tagged_encode_bool(b, out)`.
- Propagate non-OK errors upward with `FR_TRY(expr)`.

## Generated build files

During `frothy build`, the generator writes two derived files under `.frothy/build/<board>/`:

- `lib_natives.c`: the table mapping each native function name to its C function pointer
- `libs.cmake`: the source and include wiring fed into the firmware build

Leave both untouched; `frothy build` overwrites them.

## Handles and persistence

Values crossing into or out of C can be `Int`, `Bool`, `Nil`, and (where supported) `Text`, `Bytes`, or `Handle`.

A `Handle` is a tagged index into the runtime's handle table (storing a resource kind, generation counter, and platform slot index). Never hand Frothy a raw C pointer or invent your own integer resource ID. Handle kinds and their close hooks live in core/platform code, so a manifest-only library can't invent a brand-new `Handle` kind without matching core and platform support.

`Bytes` and `Handle` values are volatile: pack `Bytes` into `Text` if it needs to survive, and remember that `save` stores open handle slots as `nil` (with notice 100) so `boot` has to reopen hardware after a reset. Neither belongs in `Cells` or record fields. Never invoke persistence entry points from a native while Frothy code is running: saving replaces the image the caller is currently executing out of, so those entry points reject mid-execution calls with [`prompt only (26)`](/errors/#code-26).

For the standard reopen-on-boot pattern, see [Persist the recipe, not the handle](/reference/device/image-and-persistence/#persist-the-recipe-not-the-handle).

Because native functions belong to the firmware base image and saved overlays look them up by name, saved images stay pointer-safe across firmware rebuilds.
