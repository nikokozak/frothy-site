---
title: "Coming from Arduino"
weight: 2
url: /coming-from-arduino/
description: "How Arduino sketches, pins, delays, and Serial calls map onto Frothy, and what changes when there's no compile-and-upload loop."
icon: arrow-left-right
tags: [arduino, translation, beginners]
guideTopic: true
---

If you're used to Arduino, the syntax jump to Frothy is small. The main shift is workflow: instead of editing `setup()` and `loop()` in an IDE and waiting on a compile-and-upload cycle every time you want to tweak a threshold or invert a pin, you send definitions straight to the running chip.

You flash Frothy onto your ESP32 or RP2040 board once using the [browser flasher](https://app.frothy.dev/flash). After that, you open the [browser editor](https://app.frothy.dev/editor) (or `frothy connect` in a terminal) and send definitions straight to the running chip over USB.

## Which boards work

Official Frothy firmware covers seven boards:

- ESP32 DevKit V1 and NodeMCU ESP-32S
- Seeed Studio XIAO ESP32C3, ESP32C6, and ESP32S3
- Seeed Studio XIAO RP2040
- Arduino Nano RP2040 Connect

Boards built around AVR, Renesas, or SAMD chips (Arduino UNO, UNO R4, Nano, Nano Every, Nano 33 IoT, Nano R4) aren't supported. The Arduino Nano ESP32 has an ESP32-S3 chip, though it doesn't have an official firmware build yet. See [Boards](/boards/) for USB details and pin constants.

All seven boards run 3.3 V logic. Don't put 5 V into any pin.

## Turning a sketch into live functions

Here is the standard Arduino blink sketch:

```cpp
void setup() {
  pinMode(LED_BUILTIN, OUTPUT);
}

void loop() {
  digitalWrite(LED_BUILTIN, HIGH);
  delay(500);
  digitalWrite(LED_BUILTIN, LOW);
  delay(500);
}
```

In Frothy, instead of locking the chip inside a blocking `loop()`, you define small functions and let an `every` timer call them while the prompt stays open:

```frothy
tick is fn [ led.toggle: ]
blink.start is fn [ every 500 [ tick: ] ]
blink.start:
```

When you send those lines (**Run Line** in the editor, or Enter at a prompt), the LED starts blinking while the prompt stays responsive. If you redefine `tick` while it's running, the next 500 ms tick picks up the new version immediately without recompiling or resetting the board:

```frothy
tick is fn [ led.on: ]
```

Stop the timer with `cancel every 500`. When you want the board to start blinking on its own after power loss, put the startup call in `boot` and run `save`:

```frothy
boot is fn [ blink.start: ]
save
```

(On boards without an onboard LED, `$led_builtin` is `nil` and `led.on:` throws an error; wire an LED to a pin and use `gpio.write: pin, 1` instead.)

## Side-by-side cheat sheet

Calls use a trailing colon `:` with comma-separated arguments. Even zero-argument calls keep the colon (`millis:`, not `millis`).

| Arduino | Frothy | Notes |
| --- | --- | --- |
| `pinMode(pin, OUTPUT)` | `gpio.mode: pin, 1` | |
| `pinMode(pin, INPUT)` | `gpio.mode: pin, 0` | |
| `pinMode(pin, INPUT_PULLUP)` | `gpio.mode: pin, 2` | |
| `digitalWrite(pin, HIGH)` | `gpio.write: pin, 1` | `0` for `LOW` |
| `digitalRead(pin)` | `gpio.read: pin` | returns `0` or `1` |
| `analogRead(A0)` | `adc.read: $a0` | `0` to `4095` |
| `analogWrite(pin, val)` | `h is pwm.open: pin, 1000`, then `pwm.write: h, duty` | duty is `0..10000`; scale 8-bit values via `val * 10000 / 255` |
| `delay(ms)` | `wait: ms` | interruptible with Ctrl-C |
| `millis()` | `millis:` | wraps at ~12.4 days |
| `Serial.print("hi")` | `print: "hi"` | |
| `Serial.print(x)` | `print: x` | integers only |
| `Serial.println("hi")` | `print: "hi\n"` | outside events, `print:` adds no newline |
| `LED_BUILTIN` | `$led_builtin` | `nil` if the board has none |
| `A0` | `$a0` | |
| `a == b`, `a != b` | `a = b`, `a <> b` | |
| `a & b`, `a \| b`, `a ^ b`, `~a`, `a << n`, `a >> n` | `a & b`, `a \| b`, `a ^ b`, `~a`, `a << n`, `a >> n` | `n` in `0..30`; `<<` checks overflow; `a & 1 = 1` groups as `(a & 1) = 1` |
| `// comment` | `-- comment` | |

One thing that catches Arduino users off guard with PWM: `pwm.open:` returns a `Handle`, and handles don't survive a reboot. Close it with `pwm.close: h` when you're done, and reopen it inside `boot` if you want it back after power-cycling.

## Integers and serial plotting

Frothy only has integers (`3.14` is a syntax error), so scale readings into integer units like millivolts or tenths of a degree.

For printing readings inside a loop, `print:` and `print.value:` write straight to serial without allocating any `Text` objects, so they never fill up the object table. `print.value:` emits `label:value\n` (like `light:512`), which the browser editor's **Plot** panel graphs automatically:

```frothy
repeat 20 [
  print.value: "light", (adc.read: $a0)
  wait: 200
]
```

## What doesn't carry over

Arduino's biggest strength is its C++ ecosystem of sensor and display libraries, and almost none of those exist in Frothy. Frothy ships built-in support for GPIO, ADC, PWM, I2C, UART, digital pulse and trace signals, Wi-Fi/HTTP/TCP, and BLE, so check [Hardware Modules](/reference/modules/) before picking a complex breakout board, or see [Libraries and Native C Functions](/reference/ffi/) if you want to wrap a C driver yourself.
