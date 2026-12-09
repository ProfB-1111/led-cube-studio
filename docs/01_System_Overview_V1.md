# 01 · System overview

An 8×8×8 blue LED cube built from a kit, with its own firmware, a browser app
(Cube Studio) for designing and loading animations, a shared online gallery, and
3D-printed tools, base and controller enclosure.

## Block diagram

```mermaid
flowchart LR
  subgraph PC["Computer (Chrome / Edge)"]
    S["Cube Studio<br/>index.html / admin.html"]
  end
  G["Gallery backend<br/>Google Sheet + Apps Script"]
  S <-- "HTTPS (gallery, wiring map)" --> G
  S -- "USB" --> U["USB-TTL adapter<br/>CH340"]
  U -- "UART 115200<br/>TX / RX / GND" --> M["STC12C5A60S2<br/>Player V2 firmware"]
  M -- "4 data + clock + latch" --> C["8 × 74HC595<br/>64 anode columns"]
  M -- "P2.0–P2.7" --> F["U1–U4 AOSD32334C<br/>8 layer switches"]
  C -- "40-pin + 34-pin ribbons" --> K["8×8×8 LED cube"]
  F -- "D1–D8" --> K
```

## Main parts

| Part | Details |
|---|---|
| LEDs | 512 blue, rectangular 2 × 5 × 7 mm, 20 mm pitch, V<sub>f</sub> ≈ 3.0–3.2 V |
| Cube wiring | **Common-cathode layers** (8 horizontal layers, cathodes joined), **64 vertical anode columns** |
| Controller | Kit PCB, 151 × 150 mm. STC12C5A60S2 (8051, 1T) at 22.1184 MHz in a DIP-40 socket |
| Column drivers | 8 × 74HC595 in 4 chains of 2; outputs source current into the anodes. **No column resistors** |
| Layer drivers | U1–U4, **modified**: AOSD32334C dual N-channel MOSFETs, low-side (sheet 03) |
| Layer diodes | D1–D8, glass mini-MELF in series with each layer, reversed for the modification |
| Power | 5 V via DC jack; SW1 latching power button (back); momentary reset (right side) |
| Programming / live link | CH340 USB-TTL adapter on the STC UART (P3.0 RXD, P3.1 TXD), stored in a magnetic dock on the enclosure |
| Interconnect | 34-pin ribbon (layers + C1–C24) and 40-pin ribbon (C25–C64), see sheet 04 |

## How the cube is driven

- One layer is lit at a time. A 1 ms timer interrupt blanks the layers, shifts that layer's
  64 column bits into the 595s, latches them, and turns on the layer's MOSFET.
- 8 layers × 1 ms = **125 Hz** full refresh. Each LED is on at most 1/8 of the time.
- A frame is 64 bytes (8 layers × 8 bytes, one bit per LED), in board wiring order.
  Cube Studio converts x/y/z to board order using the calibration map (sheet 04).

## Sheets

| # | Sheet |
|---|---|
| 01 | System overview (this sheet) |
| 02 | [Building the cube: jigs and base](02_Building_the_Cube_V1.md) |
| 03 | [Controller board modification](03_Controller_Board_Modification_V1.md) |
| 04 | [Wiring map](04_Wiring_Map_V1.md) |
| 05 | [Firmware and serial protocol](05_Firmware_and_Protocol_V1.md) |
| 06 | [External control: FPGA / ESP32](06_External_Control_FPGA_ESP32_V1.md) |
| 07 | [Cube Studio, gallery and hosting](07_Cube_Studio_and_Gallery_V1.md) |
| 08 | [Controller enclosure](08_Controller_Enclosure_V1.md) |
| 09 | [Future: custom controller PCB](09_Future_Custom_PCB_V1.md) |
