# 06 · External control: FPGA, ESP32 and other UART devices

Anything with a UART can drive the cube live, without Cube Studio: an FPGA, an ESP32,
an Arduino or a Raspberry Pi. The Player V2 firmware already supports it.

## Connection

The USB-TTL adapter in the enclosure dock exposes the cube's serial line at its
**TX, RX and GND** pins (the CH340 module's header).

| Signal | Direction | Level | Notes |
|---|---|---|---|
| Cube **RX** (module pin *TX*) | device → cube | 3.3 V or 5 V logic | STC reads > ~2 V as high, so 3.3 V FPGA / ESP32 outputs connect directly. This is the only line needed to send frames. |
| Cube **TX** (module pin *RX*) | cube → device | **5 V** | Only needed to read the ping reply. **Use a divider** (e.g. 10 kΩ / 20 kΩ) or a level shifter for 3.3 V devices. |
| **GND** | | | Always connect. |

> **Pin names:** the module's pins are named from the adapter's side. Its *TX* pin drives
> the cube's RX: connect your device's **TX** to that same line.

### The USB adapter shares the line

- **Unplug the module's USB from the computer** while an external device is connected.
  Only one device may drive the cube's RX line.
- Measured on this build with the USB unplugged and the cube on: module VCC ≈ 0.5 V and
  falling (the CH340 is off, not back-powered); TX line idles at ≈ 2.4 V, most likely the
  STC's weak input pull-up. An external push-pull output should override this easily.
  **Not yet tested with an external device.**
- **Test before a class:** use a second USB-TTL adapter (3.3 V setting) as a stand-in.
  Its TX → the module's TX pin, GND → GND, RX unconnected. In Cube Studio pick the second
  adapter's port, connect (no "Player" reply is expected), turn on **Live** and draw.
  If the cube follows, external control works as built.
- **If it does not:** cut the trace between the CH340's TXD pin and the module's TX header pin
  and bridge it with a **1 kΩ** resistor (many CH340 modules already have one, marked *102*).
  The external device then overrides the CH340; the USB path still works for the Studio.

## Protocol (UART 115200 8N1)

```
A5 46 <64 bytes> <sum>   show a frame        sum = (0x46 + 64 bytes) & 0xFF
A5 50                    ping                 reply "CUBE-PLAYER V2 frames=N\r\n"
A5 52                    back to the stored animation
```

- Send a frame at least every 2 s, or the cube returns to its stored animation.
- **Never send `A5 42 49 53 50`**: that resets the cube into its bootloader (used for flashing).
- Details and the raw frame layout: sheet 05.

## Frame bytes from x, y, z

With this cube's calibration (sheet 04):

```
byte  = z*8 + chipOf[x]        chipOf = {5, 6, 7, 4, 1, 3, 0, 2}
bit   = y                      (y = 0 front ... 7 back, x = 0 left, z = 0 bottom)
```

So each frame byte is one left-right position x of one layer, and its bits run front → back.
A different cube (or a rewired one) needs its own map: the admin page's calibration, or
`…/exec?action=map` from the gallery backend.

## ESP32 example (Arduino)

```cpp
// One lit voxel walking through the cube. Serial2: TX = GPIO17 -> cube RX, plus GND.
const uint8_t chipOf[8] = {5, 6, 7, 4, 1, 3, 0, 2};
uint8_t raw[64];

void setVoxel(int x, int y, int z) { raw[z * 8 + chipOf[x]] |= 1 << y; }

void sendFrame() {
  uint8_t sum = 0x46;
  Serial2.write(0xA5); Serial2.write(0x46);
  for (int i = 0; i < 64; i++) { Serial2.write(raw[i]); sum += raw[i]; }
  Serial2.write(sum);
}

void setup() { Serial2.begin(115200, SERIAL_8N1, -1, 17); }

void loop() {
  for (int i = 0; i < 512; i++) {
    memset(raw, 0, sizeof raw);
    setVoxel(i % 8, (i / 8) % 8, i / 64);
    sendFrame();
    delay(30);
  }
}
```

## FPGA lab outline

| Lab | Student builds | Shows on the cube |
|---|---|---|
| 1 | UART transmitter (115200 8N1) sending a fixed 67-byte frame from a ROM | One corner LED: checks orientation |
| 2 | Frame builder + checksum adder, driven by a counter | A plane sweeping through the cube |
| 3 | Switch / button inputs | A dot moved around the cube |
| 4 | Logic on the FPGA | 3D Game of Life, Snake with buttons, a sine-wave LUT |

- Baud divider: e.g. 100 MHz / 115 200 ≈ 868 clocks per bit (0.01 % error).
- The checksum is one 8-bit accumulator over the command byte and the 64 data bytes.
- If no one is sending, the cube plays its stored animation; a student's bug never leaves it stuck.
- **Possible firmware addition (not implemented):** a "logical frame" command `A5 4C …`
  where byte = z·8 + y and bit = x, with the wiring map stored in the cube, so students
  never need `chipOf`.

## FPGA board USB ports

An FPGA board's USB port is a **USB device** (programming / USB-UART to a PC), and so is the
cube's adapter. Two devices cannot talk to each other, so a USB cable between them does
nothing. Use a GPIO / Pmod pin for TX instead.
