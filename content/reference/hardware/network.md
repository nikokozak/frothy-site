---
title: "Wi-Fi, HTTP & TCP"
weight: 10
url: /reference/modules/wifi/
description: "Connect to Wi-Fi, host a captive access point, make bounded HTTP requests, and open TCP clients or listeners."
icon: wifi
tags: [wifi, http, tcp, network]
---

Networking on Wi-Fi-capable boards (all five ESP32 boards plus the Arduino Nano RP2040 Connect) covers four things: joining a network with saved credentials, hosting your own access point with captive DNS, making plain HTTP `GET`/`POST` requests, and opening raw TCP sockets or a simple listener.

## Connecting and making an HTTP request

Save your credentials once (they live in their own `frothy_wifi` flash storage, separate from your saved Frothy program), connect, and pack the response if you want to inspect it afterward:

```frothy
wifi.save: "network-name", "network-password"
wifi.connect:

body is text.pack: (http.get: "http://example.com/")
print: body

reply is text.pack: (http.post: "http://example.com/readings", "reading=42")
print: reply
```

`wifi.connect:` waits up to the platform connection timeout and can be interrupted with Ctrl-C at any time.

## Function list

| Function | Result | What it does |
| --- | --- | --- |
| [`wifi.save`](/reference/words/#wifi-save) | `nil` | Store SSID and password in NVS |
| [`wifi.connect`](/reference/words/#wifi-connect) | `nil` | Connect to Wi-Fi using stored credentials |
| [`wifi.host`](/reference/words/#wifi-host) | `nil` | Start or reconfigure an access point with captive DNS |
| [`wifi.ready?`](/reference/words/#wifi-ready) | `Bool` | True when connected as a station or hosting an AP |
| [`wifi.ip`](/reference/words/#wifi-ip) | `Text` | Current IPv4 address |
| [`http.get`](/reference/words/#http-get) | `Bytes` | Plain `http://` GET returning the response body |
| [`http.post`](/reference/words/#http-post) | `Bytes` | Plain `http://` POST (`text/plain`) returning the body |
| [`tcp.open`](/reference/words/#tcp-open) | `Handle` | Open an outbound TCP connection to `(host, port)` |
| [`tcp.listen`](/reference/words/#tcp-listen) | `Handle` | Open the board's single TCP listener on `port` |
| [`tcp.accept`](/reference/words/#tcp-accept) | `Handle\|nil` | Nonblocking accept for one waiting client |
| [`tcp.available`](/reference/words/#tcp-available) | `Int` | Bytes immediately readable without blocking |
| [`tcp.read`](/reference/words/#tcp-read) | `Bytes` | Read up to `count` bytes |
| [`tcp.write`](/reference/words/#tcp-write) | `nil` | Write `Text`, `Bytes`, or a buffer |
| [`tcp.close`](/reference/words/#tcp-close) | `nil` | Close a TCP client or listener handle |

## Wi-Fi state and lifecycle events

Register disconnect and reconnect handlers before calling `wifi.connect:`:

```frothy
watch-wifi-down is fn [
  on wifi.disconnected [ print: "offline\n" ]
]

watch-wifi-up is fn [
  on wifi.reconnected [ print: "online\n" ]
]

watch-wifi-down:
watch-wifi-up:
wifi.connect:
wifi.ready?:
```

`wifi.ready?:` returns `true` for either a connected station or an active access point. ESP32 station mode automatically retries after a drop; `wifi.disconnected` and `wifi.reconnected` only fire for drops and recoveries *after* the board first came online (initial connection doesn't fire `wifi.reconnected`, and hosting an AP doesn't emit either event). Any TCP socket that was open across a disconnect goes dead and has to be closed and reopened.

SSIDs can be 1 to 32 bytes, and passwords up to 64 bytes (pass `""` for an open network).

## Hosting a captive page

`wifi.host:` switches out of station mode, spins up an access point, and starts a captive DNS responder that answers every DNS query with the board's own IP. When a phone joins that network, its OS pops up the captive-portal sheet pointed straight at port 80. Call `wifi.ip:` to check the address.

Pass `""` as the password for an open AP, or 8–63 bytes for WPA2 (anything between 1 and 7 bytes fails with `bad value (3)`). Calling `wifi.host:` again reconfigures the AP; calling `wifi.connect:` later shuts down the AP and returns to station mode.

`tcp.listen:` opens the board's single TCP listener on any port in `1..65535`. Calling `tcp.listen:` again on the same port hands back the existing handle; calling it on a different port fails with `busy (25)` until you close the first one. You can poll `tcp.accept:` inside an `every` timer because it never blocks and returns `nil` when nobody is waiting:

```frothy
wifi.host: "frothy", ""
server is tcp.listen: 80
serve is fn [ c is tcp.accept: server; if c [ tcp.read: c, 1024; tcp.write: c, "HTTP/1.1 200 OK\r\nConnection: close\r\n\r\n<h1>hello</h1>"; tcp.close: c ] ]
start-serving is fn [ every 150 [ serve: ] ]
start-serving:
```

Don't skip that `tcp.read: c, 1024` before writing your reply. Closing a TCP socket while unread request bytes are still sitting in the buffer makes the stack send a `RST` packet, which often races ahead of the HTML and leaves a phone staring at a blank page.

A couple of practical details when serving HTML from Frothy:

- Because input lines cap at 511 bytes, split larger HTML pages across two or three `Text` bindings and call `tcp.write:` back-to-back (`tcp.write: c, p1; tcp.write: c, p2`).
- Phone captive portals love double-requesting the same URL on a single tap. Debounce any endpoint with side effects (like toggling a relay or LED) using `millis:`. There's a complete working captive-portal example (`examples/14-captive-portal.fr`) in the browser editor's **Examples** menu and under `Frothy: Open Example` in VS Code.

## Bounded HTTP `GET` and `POST`

`http.get:` and `http.post:` speak plain `http://` only (no HTTPS/TLS). Both require a `2xx` status code and return the whole body as temporary `Bytes`, capped at 4,096 bytes. Anything larger, non-2xx, or timed out fails cleanly with a network error and returns no partial data. `http.post:` accepts `Text`, `Bytes`, or a buffer and sends `Content-Type: text/plain`.

```frothy
to body-length with url [
  here body is http.get: url
  bytes.length: body
]

body-length: "http://example.com/"
http.post: "http://example.com/readings", "reading=42"
```

If you fetch in a loop, store the latest response in a buffer instead of calling `text.pack:` every time (see [Keep the latest HTTP body in a buffer](/reference/modules/text-bytes-pad/#keep-the-latest-http-body-in-a-buffer)). Wrap requests in `attempt ... rescue ...` whenever a flaky connection shouldn't stop your program.

## Raw TCP client

```frothy
socket is tcp.open: "example.com", 80
tcp.write: socket, "GET / HTTP/1.0\r\nHost: example.com\r\n\r\n"

when (tcp.available: socket) > 0 [
  print: (tcp.read: socket, 256)
]

tcp.close: socket
set socket to nil
```

`tcp.read:` takes a positive byte count up to 4,096 and may return fewer bytes than asked. `tcp.available:` returning `0` just means nothing is buffered right this instant, not that the remote side closed the connection. `tcp.write:` writes all bytes of its `Text`, `Bytes`, or buffer argument or throws an error.

## Connection limits and cleanup

Outbound `tcp.open:` connections and inbound `tcp.accept:` clients share the same pool: 4 concurrent connections on ESP32, 2 on the Nano RP2040 Connect (the single listener doesn't count against that limit). Exceeding that cap raises `capacity exceeded (4)`. `tcp.close:` closes either a connection or a listener, and `close-handles` cleans up both.

## Reconnecting in `boot`

Because TCP sockets and listeners are volatile handles, close them or let `save` turn them into `nil`, and bring the link back up in `boot`. Your Wi-Fi SSID and password already live in NVS, so you don't need to hardcode them in your Frothy source:

```frothy
socket is false

boot is fn [
  wifi.connect:
  set socket to tcp.open: "example.com", 80
]
```

See [Events](/reference/modules/events/) for handler rules and [Text, Bytes & PAD](/reference/modules/text-bytes-pad/) for response lifetimes.
