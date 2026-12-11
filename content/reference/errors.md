---
title: "Error and Notice Codes"
description: "Every Frothy status code (0 to 27) and notice code (100+), why it happens, and how to recover."
weight: 3
url: /errors/
aliases:
  - /reference/errors/
icon: triangle-alert
diagnosticCatalog: true
referenceCatalog: true
---

## Status Codes

<a id="code-0"></a>
**`0 — ok`** *(success)*

The form succeeded. Printed as `ok` rather than an error line.

---

<a id="code-1"></a>
**`1 — out of range`** *(runtime)*

A number, index, or left shift went past its allowed bounds. The error prints the offending value and usually the limit it crossed.

---

<a id="code-2"></a>
**`2 — wrong type`** *(runtime)*

A value has the wrong type for this function or operator (for example, adding a `Text` to an `Int`, or trying to call a variable that doesn't hold `Code`). Pass the type named in the detail line.

---

<a id="code-3"></a>
**`3 — bad value`** *(runtime)*

The type is fine, but that specific value isn't valid here (for example, dividing by `0`, passing a shift count outside `0..30`, or picking an unsupported pin mode). The detail line names which argument was rejected.

---

<a id="code-4"></a>
**`4 — capacity exceeded`** *(runtime)*

One of the board's fixed tables, buffers, or line limits filled up. Most code-4 errors include a `note:` line naming the exact store and limit (for example `note: pending code is full (limit 4178 bytes) -- a save that succeeds frees it`, `note: the line limit is <n> bytes`, or `note: buffer is full (limit <n> bytes)`, in which case the old bytes stay untouched). In **Run in browser** mode, typing `save` and running it still compacts pending code memory inside the current session. Check `mem` and [Limits](/limits/).

---

<a id="code-5"></a>
**`5 — overflow`** *(runtime)*

An arithmetic result or call stack exceeded its ceiling (such as exceeding 24 nested calls, including an event firing on top of deep code). Shrink the input or flatten the recursion.

---

<a id="code-6"></a>
**`6 — underflow`** *(runtime)*

An internal evaluation expected a value on the VM stack that wasn't there. Check the expression or call shape.

---

<a id="code-7"></a>
**`7 — not found`** *(runtime)*

The requested function, variable, or record field doesn't exist. Check `words` for typos or define it first. In **Run in browser** mode, board pin constants (`$a0`, `$boot_button`, `$scl`, `$sda`) and peripheral modules (`pwm.*`, `i2c.*`, `uart.*`, `wifi.*`, `ble.*`, `trace.*`, `pulse.*`, `sleep.*`, `watchdog.*`) are omitted because they require a physical board.

---

<a id="code-8"></a>
**`8 — invalid`** *(language)*

The reader, parser, or compiler rejected the source (for example, `==` instead of `=`, a float like `3.14`, a missing `:`, or two forms on one top-level line). Look at the caret under the echoed source line.

---

<a id="code-9"></a>
**`9 — unsupported`** *(device)*

This firmware build or board doesn't support that operation or feature. In **Run in browser** mode, physical GPIO/ADC calls (`led.*`, `gpio.*`, `adc.*`) and background events (`every`, `after`, `on`) return this error because they require a connected board. Check `words` or [Boards](/boards/) to see what your target includes.

---

<a id="code-10"></a>
**`10 — interrupted`** *(runtime)*

You pressed Ctrl-C (or clicked **Interrupt**). Interrupts are never catchable by `attempt`/`rescue`. At the prompt this prints `interrupted` followed by `ok`; while `boot` is running it prints `error: interrupted (10)`.

---

<a id="code-11"></a>
**`11 — corrupt data`** *(device)*

Saved flash data or an incoming payload failed a magic-number, length, or checksum check. Don't trust partial data; re-send, restore, or wipe it. Note that a saved image from a different firmware release reports `other release (27)` instead of checking the checksum.

---

<a id="code-12"></a>
**`12 — i/o failed`** *(device)*

A hardware peripheral or flash operation failed (for instance, an I2C NACK, disconnected breakout, or storage error). Check power, pull-ups, and wiring before retrying.

---

<a id="code-13"></a>
**`13 — not saved`** *(persistence)*

Volatile state couldn't be written safely.

At the prompt, a bare `save` stores open peripheral handle variables as `nil` and prints [notice 100](#notice-100) instead. It still refuses with code 13 when nulling the variable wouldn't be safe: a live Bluetooth connection, a binding installed in library mode, or more open handle variables than the device can track at once. Close the resource, rebind the variable, and run `save` again.

Running `set` to store a `Bytes` value into a local also raises code 13, because the next loop pass frees `Bytes` and would leave the local dangling. Bind it with `here` inside the loop body instead.

Calling `save:` inside a function fails earlier with [code 26](#code-26).

---

<a id="code-14"></a>
**`14 — bad handle`** *(resource)*

The `Handle` is already closed, stale from an earlier session, or belongs to a different peripheral driver. Reopen the peripheral and pass the live handle.

---

<a id="code-15"></a>
**`15 — no network`** *(network)*

Wi-Fi isn't connected. Call `wifi.connect:` (or `wifi.host:`) before retrying.

---

<a id="code-16"></a>
**`16 — timed out`** *(network)*

A network connect, read, or HTTP request hit its timeout. Check reachability and retry (or wrap in `attempt`/`rescue`).

---

<a id="code-17"></a>
**`17 — dns failed`** *(network)*

Hostname lookup failed. Check spelling, DNS reachability, and `wifi.ready?:`.

---

<a id="code-18"></a>
**`18 — refused`** *(network)*

The remote host actively rejected the TCP connection. Check the IP, port, and whether the server is actually listening.

---

<a id="code-19"></a>
**`19 — too large`** *(network)*

A network request or response went past the board's buffer cap (for example, an HTTP body over 4,096 bytes). Trim or split the payload.

---

<a id="code-20"></a>
**`20 — bad protocol`** *(network)*

The remote server sent malformed or unexpected protocol bytes (such as a non-2xx HTTP status or broken headers). Verify both sides agree on plain HTTP/TCP.

---

<a id="code-21"></a>
**`21 — ble not ready`** *(bluetooth)*

The BLE stack or prerequisite state isn't up yet. Call `ble.on:` (or install the GATT table / start scanning first) before running this function.

---

<a id="code-22"></a>
**`22 — ble busy`** *(bluetooth)*

Another BLE scan, advertising job, or GATT procedure is still active or winding down. Wait for it to finish or stop it first.

---

<a id="code-23"></a>
**`23 — ble timed out`** *(bluetooth)*

A BLE connect, discovery, read, write, or indication didn't finish before its timeout. Check range, peer state, and `ble.info:`.

---

<a id="code-24"></a>
**`24 — ble disconnected`** *(bluetooth)*

The remote BLE peer dropped the link. Close the dead handle and reconnect before touching peer characteristics again.

---

<a id="code-25"></a>
**`25 — busy`** *(resource)*

A valid exclusive pin, UART port, PWM channel, or TCP listener is already claimed by another handle or the active console. Reuse or close the existing handle, or pick another resource.

---

<a id="code-26"></a>
**`26 — prompt only`** *(persistence)*

`save`, `restore`, and `dangerous.wipe` replace the image that running code executes out of, so they refuse to run inside any function, event body, or `boot` routine. This error is catchable with `attempt`/`rescue`. Run the command by itself at the prompt instead.

---

<a id="code-27"></a>
**`27 — other release`** *(persistence)*

The saved flash image has a different binary format or `profile_hash` than the running firmware (see [An image from another release](/reference/device/image-and-persistence/#an-image-from-another-release)). You'll see this at boot or from `restore` right after flashing a newer release. Re-send your source files first and then run `save`, because running `save` before sending your source writes an empty program over the old one.

---

## Notice Codes

Notices flag something worth knowing about a form that still succeeded (the reply ends with `ok`). Notice codes start at 100 so they never collide with error codes, and they cannot be caught with `attempt`/`rescue`.

<a id="notice-100"></a>
**`100 — saved; handle values stored as nil`** *(persistence)*

`save` succeeded and left your running session untouched. The variables listed in the detail lines currently hold open hardware handles, which flash can't carry across reboots, so those variables were written as `nil` in flash. Reopen those peripherals inside `boot` so they come back after power loss.

<a id="notice-101"></a>
**`101 — handles are still open`** *(handles)*

`close-handles` couldn't release the handle kinds named in the detail line. The platform keeps tracking them; calling `close-handles` again will retry.

<a id="notice-102"></a>
**`102 — word not called`** *(prompt)*

You typed a bare function name (like `led.on`) without a trailing colon, so the prompt displayed the function value without running it. Add the colon to call it: `led.on:`.

<a id="notice-103"></a>
**`103 — base word replaced`** *(prompt)*

You rebound a name that belonged to a base-image or library function (like `wait is 5`). The new binding takes effect, so watch out if that wasn't intentional. In user mode, `clear` brings the original function back if you haven't saved yet; after `save`, run `wipe-user` and reboot (note that `wipe-user` also clears the rest of your saved program). In library mode (after `install-library`), definitions save immediately and survive `clear` and `wipe-user`, so you need to reinstall the library without the collision and reboot. Defining `boot` never triggers this notice.
