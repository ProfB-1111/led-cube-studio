# 03 · Controller board modification (common-cathode fix)

## Why

The kit board drives **common-anode** layers: U1–U4 (APM4953, dual P-channel MOSFETs)
switch +5 V onto the layers, and the 595s sink the columns. This cube was built
**common-cathode** (layers = cathodes, columns = anodes), so nothing lit.

Fix: turn the layer switches into **low-side N-channel switches** to GND, and let the
595 outputs **source** current into the anode columns. The firmware matches
(`LAYER_ON 1`, `COLUMN_ON 1`).

## Parts

| Ref | Original | Replacement |
|---|---|---|
| U1–U4 | APM4953 (dual P-ch, SO-8) | **AOSD32334C** (dual N-ch, SO-8), Digi-Key |
| D1–D8 | glass mini-MELF diodes (likely LL4148), anode at the FET | same parts, **rotated 180°** |

AOSD32334C pinout: 1 S2 · 2 G2 · 3 S1 · 4 G1 · 5/6 D1 · 7/8 D2.
U1 = layers 1–2, U2 = 3–4, U3 = 5–6, U4 = 7–8; gates driven from P2.0–P2.7.

## Procedure

1. **Remove U1–U4** (hot air 360–380 °C at low–medium flow for the board's lead-free solder;
   shield the DIP-40 socket, ribbon headers and electrolytic capacitors with Kapton/foil).
2. **Bend pins 1 and 3 (the sources) up** on each AOSD32334C. Their original pads are +5 V
   and must stay unconnected; Kapton over those pads helps.
3. **Solder pins 2 and 4–8** (gates and drains) to their pads.
   Paste used: Chip Quik SMD291SNL (SAC305, liquidus 217 °C); hot air 360–380 °C, iron 350–370 °C.
   Put paste on pads 2 and 4–8 only.
4. **Wire all eight source pins to GND** with a short bus (24–26 AWG), and one heavier lead
   (22–24 AWG) to a solid ground (the board has stitched ground pours on both sides; the bulk
   capacitor's negative lead or the DC jack GND are ideal). Each source carries a full layer:
   up to ~1 A peak.
5. **Rotate D1–D8** so the black band (cathode) faces U1–U4. Current now flows
   layer → diode → MOSFET drain → GND.

## Checks before power

| Check | Expected |
|---|---|
| Source pins 1, 3 → GND | continuity |
| Source pins 1, 3 → +5 V | none |
| +5 V → GND | no short |
| Gates (2, 4) → GND | none (a beep = solder bridge) |
| Diode mode, red on layer line, black on U drain | ≈ 0.6 V; reversed: OL |

## After power-up

- Flash the player firmware (sheet 05). With no animation stored it sweeps the layers
  bottom → top, 200 ms each.
- If a layer stays dark: check its diode direction, then its source ground wire.

## Notes

- The diodes stay in: with no column resistors, LED current is limited only by the 595
  output resistance plus the diode's ~0.7 V drop. Blue LEDs still get ~4 V (5 V − 0.3 V − 0.7 V).
- 595 /OE is tied to GND on this board, so there is no hardware global brightness control.
