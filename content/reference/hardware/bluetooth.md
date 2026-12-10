---
title: "Bluetooth Low Energy"
weight: 14
url: /reference/modules/bluetooth/
aliases:
  - /reference/hardware/bluetooth/
description: "Scan, advertise, connect, and read or serve short GATT characteristics over BLE on ESP32."
advanced: true
icon: bluetooth
tags: [bluetooth, ble, esp32, gatt]
---

Frothy can play either end of a small Bluetooth Low Energy link: act as a central scanning for a nearby sensor and reading its characteristics, or act as a peripheral exposing a tiny GATT service that a phone or laptop can talk to.

BLE debugging gets frustrating quickly when a library hides everything behind callbacks, so Frothy keeps the low-level pieces inspectable: scan queues, peer addresses, ATT handles, queue drops, and raw stack error codes are all readable from the prompt while the common path stays short.

## What's supported right now

This page covers BLE-enabled `esp32_plain` firmware. Hardware testing so far has focused on the classic `esp32_devkit_v1` (original ESP32); other ESP32 variants haven't been fully hardware-validated for BLE yet. On the Arduino Nano RP2040 Connect, BLE supports scanning and advertising only, not connections.

This module covers Bluetooth Low Energy only, not Bluetooth Classic (SPP or audio).

On ESP32, all four BLE roles are compiled in, with a hard limit of **one active connection total**:

- **observer:** scan for advertisements
- **broadcaster:** send advertisements
- **central:** connect out to a peripheral
- **peripheral:** accept an incoming connection to your local GATT server

If `ble.on` isn't listed by `words`, your build doesn't include BLE.

## Turning the radio on and off

```frothy
ble.on:
ble.info:
```

`ble.on:` brings up the BLE stack and waits until the radio is ready. `ble.info:` prints radio state, enabled roles, scanning/advertising status, active connection count, queue counters, and the last platform or protocol error reason.

```frothy
ble.off:
```

`ble.off:` tears down any live link, invalidates connection handles, clears scan/advertising/subscription queues, and frees the active stack memory. If you installed a local GATT table, it stays around for the next `ble.on:` until you `clear` or `restore`.

## Scanning and connecting to a peripheral

Start an active scan:

```frothy
ble.scan.start: 100, 50, 1, 0, -90
```

Arguments are `(interval_ms, window_ms, active, repeats, min_rssi)`: this scans 50 ms out of every 100 ms, asks for scan responses, filters duplicates (`0`), and ignores anything weaker than -90 dBm. Set `repeats` to `1` if you want every repeated advertisement packet.

Pull reports off the scan queue one at a time:

```frothy
ble.scan.next?:
ble.scan.rssi:
ble.scan.flags:
ble.scan.data:
```

The queue holds up to 8 reports (up to 31 payload bytes each). Check `ble.info:` if you suspect packets are being filtered or dropped.

`ble.scan.peer:` and `ble.scan.data:` return temporary `Bytes`. Pack the peer address into `Text` *before* stopping the scan, because `ble.scan.stop:` wipes the current report:

```frothy
peer is text.pack: (ble.scan.peer:)
ble.scan.stop:
link is ble.connect: (bytes.from-text: peer), 5000
ble.connection.info: link
```

That packed `peer` is 7 bytes: one address-type byte followed by the 6 address bytes. Pass it back via `bytes.from-text:` when connecting.

`link` is a runtime `Handle`:

```frothy
ble.connection.ready?: link
ble.connection.rssi: link
ble.connection.mtu: link, 128, 5000
```

If a picky peripheral needs tighter or looser connection timing:

```frothy
ble.connection.params: link, 15, 30, 0, 4000
```

Arguments are `(connection, min_interval_ms, max_interval_ms, latency, supervision_timeout_ms)`. Most peripherals work fine with defaults, so leave this alone unless a datasheet or power budget tells you otherwise.

## Reading and writing a remote characteristic

Look up a characteristic by service UUID and characteristic UUID:

```frothy
battery is ble.gatt.find: link, "180F", "2A19", 5000
```

Both 4-hex-digit 16-bit UUIDs and standard hyphenated 128-bit UUIDs work. `ble.gatt.find:` returns the remote characteristic's ATT handle integer, which is only valid for this connection, so rediscover it after reconnecting rather than hardcoding or saving it.

Read and write short values (up to 20 bytes on the client side):

```frothy
ble.gatt.read: link, battery, 5000
ble.gatt.write: link, battery, (bytes.from-byte: 42), 1, 5000
```

Reads return `Bytes`. The fourth argument to `ble.gatt.write:` is `1` for write-with-response or `0` for write-without-response.

Subscribe to notifications (or pass `$ble.gatt.indications` if the peripheral uses indications):

```frothy
ble.gatt.subscribe: link, battery, $ble.gatt.notifications, 5000
```

Poll the notification queue from normal Frothy code:

```frothy
when ble.gatt.next-notification: [
  ble.gatt.notification-attribute:
  ble.gatt.notification-data:
]
```

`ble.gatt.next-notification:` returns the connection `Handle`, or `nil` when nothing is queued. Calling `notification-attribute:` and `notification-data:` inspects whichever notification `next-notification:` just popped. Unsubscribe when done:

```frothy
ble.gatt.unsubscribe: link, battery, 5000
```

The GATT client caches up to 4 discovered characteristics and queues up to 4 incoming notifications (when the queue fills, older unread entries stay and new arrivals drop). Only one foreground GATT procedure runs at a time and waits interruptibly up to its timeout, which keeps serial predictable without running a hidden second BLE task. Check `ble.gatt.info:` for cache state, high-water marks, drops, and raw ATT errors.

## Exposing a local GATT server

A local GATT table is just a `Cells` array of `GattRow` records:

```frothy
record GattRow [ kind, uuid, flags, size ]

service is GattRow: $ble.gatt.service, "FFF0", $ble.gatt.primary, 0

value_flags is 0
set value_flags to $ble.gatt.read + $ble.gatt.write + $ble.gatt.notify
value is GattRow: $ble.gatt.characteristic, "FFF1", value_flags, 20

gatt_rows is cells: 2
set gatt_rows[0] to service
set gatt_rows[1] to value
```

Each characteristic row belongs to the service row above it, and its row index in `gatt_rows` becomes the attribute ID you pass to server functions (`1` in this example).

Install the table while the radio is off, seed its initial value, turn BLE on, and start advertising:

```frothy
ble.gatt.install: gatt_rows
ble.gatt.set: 1, "ready"
ble.on:
ble.advertise.start: "\x02\x01\x06", "\x07\x09Frothy", 100, 1
```

The first two arguments to `ble.advertise.start:` are raw BLE AD and scan-response payloads (31 bytes max each). The last argument is `1` for connectable advertising or `0` for non-connectable beacons. Stop with `ble.advertise.stop:`.

Valid `kind` constants are `$ble.gatt.service` and `$ble.gatt.characteristic`. Services take `$ble.gatt.primary` or `$ble.gatt.secondary`. Characteristics combine `$ble.gatt.read`, `$ble.gatt.write`, `$ble.gatt.write-command`, `$ble.gatt.notify`, and `$ble.gatt.indicate`.

When a phone or computer connects, pick up the handle with `ble.accept:` (returns `nil` if nobody is waiting), then poll for incoming writes (4-entry queue):

```frothy
link is ble.accept:

when ble.gatt.next-write: [
  ble.gatt.write-attribute:
  ble.gatt.write-data:
]
```

Read or update your local characteristic value directly:

```frothy
ble.gatt.get: 1
ble.gatt.set: 1, "awake"
```

Push updates once the peer subscribes:

```frothy
ble.gatt.notify: link, 1, "awake"
ble.gatt.indicate: link, 1, "awake", 5000
```

Notifications return as soon as they're queued; indications wait for the peer's ack or the timeout. The server budget caps at 2 services, 6 characteristics, 256 total value bytes, 4 queued writes (up to 64 bytes each), and 2 CCCD subscriptions.

## Closing and saving

A live BLE connection blocks `save` with `notice: not saved (13)` (unlike PWM or I2C handles, Frothy won't silently null out an active radio link). Close the connection and clear `link` first:

```frothy
ble.connection.close: link
set link to false
save
```

Running `save` also shuts down the BLE radio and clears connections, queues, and discovered remote handles; `restore` and `clear` wipe the installed local GATT table too. Put `ble.gatt.install:`, `ble.on:`, and advertising startup inside `boot` if the board needs to come back up advertising after a reboot.

## Hard limits

BLE in Frothy stops short of a full Bluetooth framework on purpose:

- 1 live connection total
- 1 GATT procedure running at a time
- 20-byte max client reads/writes (no long or prepared writes)
- No arbitrary descriptor API
- No pairing, bonding, encryption, or authenticated characteristics
- No Bluetooth Classic

## When something won't connect

Before guessing at timeouts or UUID typos, dump the three diagnostic views:

```frothy
ble.info:
ble.gatt.info:
ble.connection.info: link
```

They show requested vs. actual intervals, queue drops, ATT error codes, stack status, and disconnect reasons. Every BLE function signature is listed in the [Function Catalog](/reference/words/#ble-on).
