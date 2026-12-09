# 06 · Future: custom controller PCB (requirements draft)

A starting list for a replacement for the kit board, collected from what this build
taught. Nothing here is designed yet.

## Keep compatible

- **Same outline and holes** (151 × 150 mm, Ø3.5 mm holes 13 mm in from the front/back/left
  edges and 15 mm from the right), the same switch positions and the same DC jack position,
  so the existing controller enclosure (`cad/controller-enclosure/`) fits unchanged.
- **Same ribbon pinout** (sheet 02): 34-pin = layers L1–L8 on pins 1–8 and columns C1–C24 on
  pins 9–32; 40-pin = C25–C64. The cube and its base plug in as they are.

## Lessons from the kit board

| Problem on the kit board | Requirement |
|---|---|
| Built for common-anode; this cube is common-cathode | **Low-side N-channel layer switches** (cathodes) and **sourcing column drivers** (anodes), designed in from the start |
| Layer gates float high at power-up / during ISP (quasi-bidirectional pins), so random 595 contents can light whole columns on all layers | **Gate pull-down resistors** (e.g. 100 kΩ) on every layer MOSFET; column drivers cleared or disabled at reset |
| No column resistors; current limited only by 595 output resistance and the layer diodes | **A current-limiting resistor per column** (resistor arrays), sized for blue LEDs at ~1/8 duty |
| 595 /OE tied to GND | **/OE on a PWM pin**: global brightness for free |
| Serial line shared by the USB adapter and any external device | **Dedicated external UART header** with a jumper or analogue switch (e.g. 74LVC1G3157) selecting USB or external; level shifting for 3.3 V devices |
| Flash limited to 806 frames | Bigger memory (ESP32 flash, or an SPI flash chip) |
| One brightness level per LED | **Bit-angle modulation** for 16 levels per LED (needs a fast MCU) |
| Audio jacks not used by firmware | Route line-in through a bias network to an **ADC** for an on-board music mode |

## Proposed architecture

- **MCU: ESP32-S3** (Wi-Fi, ~500 KB RAM, 8–16 MB flash, floating point):
  - drives the column chain over SPI (fast enough for 16-level BAM at > 100 Hz);
  - generates effects live (Snake, Matrix rain, swarm, Life …), so no frame limit and no repeats;
  - Wi-Fi hotspot that serves Cube Studio, with a "Send to cube" button, auto-play of the newest
    upload, a word filter, a fallback animation and a PIN admin page (the art-piece plan);
  - keeps the same 115200-baud live protocol (sheet 03) on the external header, so FPGA and
    other devices still work.
- **Option:** keep an STC12 / DIP-40 socket as a "classic" mode, with the ESP32 streaming frames to it.
- **Column drivers:** 8 × 74HC595 (or 74HCT595 if driven from 3.3 V) + series resistors,
  or a sourcing driver array.
- **Layer drivers:** 4 × dual N-channel logic-level MOSFETs (e.g. AOSD32334C) with gate
  pull-downs; sources on a wide ground pour; bulk capacitor next to them.
- **USB-C** with an on-board USB-UART (CH340 / CP2102) and auto-reset/boot for programming.
- **Power:** 5 V input, polyfuse, reverse-polarity protection, 470–1000 µF bulk + 100 nF per IC.
- **Extras:** a 5 V LED-strip output through a MOSFET (for the backlit QR lightbox), a mode
  button, status LEDs, test points on every layer and on the UART.

## Open questions

- Keep the STC at all, or ESP32 only?
- Constant-current column drivers vs. resistors.
- Exact brightness levels and refresh target (eye response is roughly logarithmic: "50 %"
  looks right at ~20–25 % on-time).
