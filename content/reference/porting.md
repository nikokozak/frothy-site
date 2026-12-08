---
title: "Porting to a New Target"
weight: 7
description: "Bring Frothy up on a new microcontroller by implementing src/platform.h plus a board manifest and profile."
advanced: true
icon: cpu
tags: [porting, platform, target, board]
guideTopic: true
---

Everything in Frothy's kernel — reader, parser, compiler, VM, persistence engine, and event dispatcher — is plain portable C with zero chip-specific includes. All hardware glue sits behind **one header: `src/platform.h`**. Bringing Frothy to another MCU (STM32, nRF, RP2350, whatever you have on the bench) means implementing that header against your chip's SDK without touching `src/`.

Read `src/platform.h` alongside this page as the real spec, and keep `targets/host/platform.c` open next to it — the host port implements the entire seam in a single readable file.

## The four pieces of a port

Only the first row is real C porting work; the other three are small declarations:

| Piece | Where it lives | What it does |
| --- | --- | --- |
| **Target** | `targets/<name>/platform.c` + `target.mk` | Implements the `fr_platform_*` hooks. This is the actual port. |
| **Board** | `boards/<board>/{board.h, board.json, board.mk, board_defs.c}` | Pin numbers and board-owned constants (`$led_builtin`, `$a0`, `$sda`, `$scl`, ...). |
| **Profile** | `profiles/<name>.h` | Sizing macros: slot counts, image size, stack depth, table limits. |
| **Build wiring** | `board.json` + `target.mk` | Points the board at a target and profile and adds your C sources. |

The build picks a target from `TARGET` (defaulting to the board's setting) and includes `targets/$(TARGET)/target.mk`, which appends your `platform.c` to `TARGET_SOURCES`. A missing `target.mk` fails the build immediately.

```make
# targets/host/target.mk — the whole file
TARGET_CC ?= cc
TARGET_SOURCES += targets/common/target_defs.c targets/host/platform.c
```

## Hook checklist

The functions in `src/platform.h` fall into six groups. Copy the skeleton straight out of `targets/host/platform.c`.

**Timing** (the scheduler heartbeat):
- `fr_platform_delay_ms`, `fr_platform_millis`, `fr_platform_micros`
- `fr_platform_yield`: let an RTOS tick without mutating Frothy state (no-op on bare metal).

**GPIO and ADC** (the first hardware bring-up):
- `fr_platform_gpio_mode`, `fr_platform_gpio_write`, `fr_platform_gpio_read`
- `fr_platform_adc_read`

**Handles** (teardown):
- `fr_platform_handle_close(kind, platform_index)`: release whatever peripheral a Frothy `Handle` owns (PWM channel, I2C bus, UART, socket).

**Heap reporting** (optional):
- `fr_platform_heap_free`, `fr_platform_heap_largest`: return `0` with `FR_OK` if your target doesn't track heap stats; Frothy reports that honestly as unknown rather than failing.

**Events** (details below):
- `fr_platform_event_drain`: hand ISR-queued candidates to the kernel.
- `fr_platform_event_gpio_install/remove`, `fr_platform_event_timer_install/remove` (plus Wi-Fi hooks under `FR_FEATURE_NET`).

**Interrupt polling** (Ctrl-C, separate from events):
- `fr_platform_poll_interrupt(runtime)`: called at safe points (between VM steps and during blocking waits) to check if the user hit Ctrl-C. Returns `FR_OK` as a no-op on host. Never drain the event queue from inside this hook.

**Persistence** (details below):
- `fr_platform_persist_stream_*` for writing snapshots and `fr_platform_persist_*` for mounting, reading, and wiping them.

Don't try to implement all six groups before seeing a prompt. A good bring-up order is **timing → GPIO → ADC → handles** (returning `0` for heap and `FR_ERR_UNSUPPORTED` for events and persistence). That gets you a live serial prompt blinking an LED in an afternoon; layer in events and flash persistence afterward.

## Persistence contract

How you store snapshot bytes (internal flash sectors, external QSPI, NVS, a flat file on disk) is completely up to your target. The kernel talks to storage through two interfaces:

**Write path** (streaming sink driven by `fr_persist_save`):
1. `fr_platform_persist_stream_begin()`: open a clean staging region.
2. `fr_platform_persist_stream_write(bytes, length)`: append chunks up to the profile's max image size.
3. `fr_platform_persist_stream_finalize(header)`: commit atomically so the read path immediately sees the new image.
4. `fr_platform_persist_stream_abort()`: throw away an unfinished write so the read path never sees a half-written snapshot.

Power loss mid-save must never corrupt the previous working image. Write the full payload first and flip a header or active A/B bank marker as the very last step.

**Restore path** (borrow directly from flash or copy):
- `fr_platform_persist_mount(image_index, &image, &image_length)`: return a pointer to a committed image (`0` is the newest valid envelope; higher indexes walk older backups for fallback). Zero-copy pointers straight into memory-mapped / XIP flash are welcome.
- `fr_platform_persist_mount_commit()`, `fr_platform_persist_mount_discard()`, `fr_platform_persist_unmount()`: mount lifecycle while the kernel validates a candidate snapshot.
- `fr_platform_persist_read(bytes, cap, &out_length, image_index)`: copying variant when the caller wants its own buffer.
- `fr_platform_persist_clear()`: erase all committed snapshots.

The kernel stamps the profile hash into the envelope and rejects mismatched images itself — your target just needs to return the exact bytes untouched (no padding or reordering).

**Zero-copy flash mounts:** If your `mount` returns a pointer directly into flash, implement these two predicates accurately so the kernel knows what it can execute in place vs. what it has to copy:

- `fr_platform_persist_pointer_is_mounted(ptr, length)`: true if the range sits inside the currently mounted image.
- `fr_platform_persist_code_pointer_is_direct(ptr, length)`: true if the range sits inside the mounted image *or* the candidate image being validated. Saved bytecode runs straight out of flash when this returns true.

If your port copies snapshots into RAM instead, return `false` from both and you're done.

**Unmapping the old mount on commit is safe.** `fr_platform_persist_mount_commit` is allowed to unmap or repoint whatever the previous mount returned without deferring or refcounting. The kernel guarantees no VM frame is executing out of the old image because `save`, `restore`, and `dangerous.wipe` refuse mid-execution with `prompt only (26)`.

## Event contract

`every`, `after`, and GPIO edge handlers run through a simple producer/consumer split so Frothy code never executes inside an interrupt handler:

- **Your ISR or hardware timer** only captures `{ binding_index, generation, timestamp_ms }` (using the `binding_index` and `generation` handed to you at install time), pushes that `fr_event_candidate_t` into a small ring buffer, and returns immediately.
- **`fr_platform_event_drain(out_events, out_cap, out_count, overflow_delta)`** copies up to `out_cap` queued candidates out of your ring buffer and reports how many candidates had to be dropped since the last drain (`*overflow_delta`).
- **The kernel (`fr_event_dispatch`)** runs the actual Frothy bodies on the main loop at safe points.

`generation` prevents stale interrupt edges from firing a replaced handler: whenever a user cancels or re-registers a binding, the kernel bumps its generation and quietly drops any drained candidates carrying the old number. Just stamp every candidate with the generation given at install time and let the kernel filter them.

## Board files and profiles

Once `targets/<name>/` compiles, declare the concrete board and profile:

- `board.h`: `#define`s for pin numbers (`FR_BOARD_LED_BUILTIN`, etc.).
- `board_defs.c`: base-image table binding `$led_builtin`, `$a0`, `$boot_button`, and friends (board-local slots begin at `FR_SLOT_BOARD_LOCAL_BASE`).
- `board.json`: board metadata (`name`, `chip`, `target`, `profile`, `peripherals`, `pins`).
- `board.mk`: any board-specific build flags.
- `profiles/<name>.h`: `FR_PROFILE_*` table sizes plus `FR_WORD_SIZE`. Copy `profiles/host_normal.h` and trim table sizes to fit your chip's RAM. Remember the profile feeds the save-compatibility hash, so builds that share flash images need identical profiles.

## Bringing up an STM32 from scratch

As a concrete order of operations:

1. Create `targets/stm32/target.mk` pointing `TARGET_CC` at your cross-compiler and appending `targets/common/target_defs.c` and `targets/stm32/platform.c`.
2. Implement `targets/stm32/platform.c` against `src/platform.h`: hook timing to SysTick, GPIO/ADC to the HAL, return `0` from heap queries, and return `FR_ERR_UNSUPPORTED` from events and persistence for now.
3. Copy `profiles/host_normal.h` to `profiles/stm32_plain.h` and tune table sizes for your SRAM.
4. Add `boards/nucleo_f4/` with `board.h`, `board_defs.c` (`$led_builtin`), `board.json` (selecting `stm32` + `stm32_plain`), and `board.mk`.
5. Build, flash, and connect over UART — `gpio.write: $led_builtin, 1` should light the LED right away.
6. Wire up the ISR candidate queue and `fr_platform_event_drain` for `every`, `after`, and pin edges (plus `poll_interrupt` for Ctrl-C).
7. Implement the flash streaming and mount hooks last so `save` and `restore` persist across power cycles.

Every step gives you a running board you can test interactively on the bench before writing the next layer.
