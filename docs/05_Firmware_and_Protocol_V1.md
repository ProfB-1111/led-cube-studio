# 05 · Firmware and serial protocol

Source: [`firmware/LED_Cube_Player_V2.c`](../firmware/LED_Cube_Player_V2.c)
(C, SDCC). Prebuilt: `LED_Cube_Player_V2.hex`. Cube Studio has the hex built in.
`LED_Cube_Test_V2.c` is a stand-alone hardware test (layer walk, then every 595 output
in turn, reporting each step on the serial port).

## What the player does

| Mode | Behaviour |
|---|---|
| **PLAY** | Plays the animation stored in flash at 0x2000, looping forever. With nothing stored: sweeps the layers, 200 ms each. |
| **LIVE** | Shows frames streamed over the UART. Falls back to PLAY **2 s** after the last live frame. |

- **Timer 0**, every 1 ms: blank the layers, shift one layer's 64 bits into the 595s
  (four chains in parallel, second chip first), latch, enable that layer. 125 Hz full refresh.
- **UART**: 115200 baud, 8N1 (Timer 1, mode 2, 1T: 22 118 400 / 32 / 6). Receive into a
  128-byte ring buffer; a byte-wise parser handles the commands below.
- Pins: data A/B/C/D = P1.4 / P1.6 / P1.7 / P0.7, shift clock P3.7, latch P3.6,
  layers P2.0–P2.7 (push-pull), UART P3.0 RXD / P3.1 TXD.

## Flash memory map (STC12C5A60S2, 61 440 bytes)

| Address | Content |
|---|---|
| 0x0000 – 0x1FFF | Player firmware (~2 KB used; linker limited to 8 KB with `--code-size 0x2000`) |
| 0x2000 | Header: `"CUBE"`, version `1`, frame count (uint16, little-endian), flags `0`, 8 spare bytes |
| 0x2010 + 66·i | Frame i: duration in ms (uint16, LE) + 64-byte raw frame |

Capacity: (61 440 − 8 192 − 16) / 66 = **806 frames**.

## Raw frame (64 bytes)

`byte = layer·8 + chain·2 + chip`, `bit n = output Qn`, `1 = LED on`; layer 0 = P2.0.
Cube x/y/z → raw needs the wiring map (sheet 04). For this cube:
`raw[z*8 + chipOf[x]] |= 1 << y` with `chipOf = [5, 6, 7, 4, 1, 3, 0, 2]`.

## Serial commands (host → cube)

| Bytes | Meaning |
|---|---|
| `A5 46` + 64 bytes + sum | Show a live frame ('F'). `sum = (0x46 + all 64 bytes) & 0xFF`; frames with a bad sum are ignored. |
| `A5 50` | Ping ('P'). Reply: `CUBE-PLAYER V2 frames=N\r\n` |
| `A5 52` | Resume the stored animation now ('R') |
| `A5 42 49 53 50` | 'B' 'I' 'S' 'P': blank the cube, wait 500 ms, reset into the STC bootloader (`IAP_CONTR = 0x60`). Used by Cube Studio's **Flash to cube**. |

A live frame is 67 bytes ≈ 5.8 ms at 115200 baud (up to ~170 frames/s). Keep sending
at least every 2 s to stay in LIVE mode.

## Building

```
sdcc -mmcs51 --code-size 0x2000 LED_Cube_Player_V2.c
packihx LED_Cube_Player_V2.ihx > LED_Cube_Player_V2.hex
```

## Flashing

**From Cube Studio (normal):** Cube tab → **Flash to cube** (with an animation) or
**Flash player only** (admin page). The Studio talks to the STC bootloader directly over
Web Serial (a JavaScript port of stcgal's STC12 protocol; its packets were checked byte for byte
against stcgal). With Player V2 running, the cube restarts into its bootloader by itself;
otherwise the Studio asks for a power cycle with SW1.

**Manually with stcgal** (fallback; `pip install stcgal`):

```
stcgal -P stc12 -p COM9 LED_Cube_Player_V2.hex
```

Start the command with the cube off, then switch it on when stcgal says *Waiting for MCU*.
Only one program can hold the COM port: close the Studio's connection first.

## Version history

| Version | Change |
|---|---|
| Player V1 | Player + live receiver, demo sweep |
| Player V2 | Boot-to-ISP command (`A5 'B' 'I' 'S' 'P'`), ID string `PLAYER V2` |
