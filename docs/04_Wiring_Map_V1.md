# 04 · Wiring map: ribbon cables ↔ controller board ↔ cube

How every LED column and layer of the cube reaches the controller board, and how
Cube Studio's calibration ties them to x / y / z.

![Cube to ribbon cable layout](img/LED_Cube_to_Ribbon_Cable_Layout.png)

## Ribbon cables

| Cable | Pins | Carries |
|---|---|---|
| 34-pin | 1 – 8 | Layers L1 – L8 (cathode layers) |
| 34-pin | 9 – 32 | Columns C1 – C24 (anodes) |
| 34-pin | 33, 34 | Not used |
| 40-pin | 1 – 40 | Columns C25 – C64 (anodes) |

> **Correction:** the layout picture labels C17 as *Pin15*; that is a typo. **C17 is pin 25**
> of the 34-pin cable (C17 – C24 = pins 25 – 32).

## Cube coordinates (Cube Studio)

- **x** = left → right, **y** = front → back, **z** = bottom → top, each 0 – 7,
  seen from the front (the side faced during calibration).
- Voxel index = x + 8·y + 64·z.

## Controller board numbering

- **Layers:** board layer *L* = port pin **P2.L** (STC pins 21 – 28). U1 switches
  layers 0 – 1, U2 2 – 3, U3 4 – 5, U4 6 – 7 (AOSD32334C, see sheet 03).
- **Columns:** 64 outputs of eight 74HC595s in four chains of two.
  Board column **n = 8·b + q**, where *b* is the byte (chip) and *q* the output Qq.

| Byte b | Chip | Chain | Data pin |
|---|---|---|---|
| 0 | U7 | A (first) | P1.4 (pin 5) |
| 1 | U8 | A (second) | |
| 2 | U9 | B (first) | P1.6 (pin 7) |
| 3 | U10 | B (second) | |
| 4 | U12 | C (first) | P1.7 (pin 8) |
| 5 | U13 | C (second) | |
| 6 | U14 | D (first) | P0.7 (pin 32) |
| 7 | U15 | D (second) | |

Shift clock P3.7 (pin 17), latch P3.6 (pin 16) for all eight; /OE tied to GND, /MR to +5 V.

## The calibration result

Saved with **Save map for everyone** (admin page) and served by the gallery backend
(`…/exec?action=map`):

```json
{"colMap":[40, 48, 56, 32, 8, 24, 0, 16, 41, 49, 57, 33, 9, 25, 1, 17, 42, 50, 58, 34, 10, 26, 2, 18, 43, 51, 59, 35, 11, 27, 3, 19, 44, 52, 60, 36, 12, 28, 4, 20, 45, 53, 61, 37, 13, 29, 5, 21, 46, 54, 62, 38, 14, 30, 6, 22, 47, 55, 63, 39, 15, 31, 7, 23],
 "layerMap":[0, 1, 2, 3, 4, 5, 6, 7]}
```

- `layerMap[z]` = board layer. It is the identity: **P2.0 is the bottom layer**, P2.7 the top.
- `colMap[x + 8·y]` = board column n. It has a simple structure:
  **each 595 drives one front-to-back line of 8 columns (fixed x)**, with
  **Q0 at the front (y = 0) through Q7 at the back (y = 7)**:

| Cube x | Chip | Chain | Byte b | Board columns |
|---|---|---|---|---|
| x = 0 | U13 | C | 5 | 40 – 47 |
| x = 1 | U14 | D | 6 | 48 – 55 |
| x = 2 | U15 | D | 7 | 56 – 63 |
| x = 3 | U12 | C | 4 | 32 – 39 |
| x = 4 | U8 | A | 1 | 8 – 15 |
| x = 5 | U10 | B | 3 | 24 – 31 |
| x = 6 | U7 | A | 0 | 0 – 7 |
| x = 7 | U9 | B | 2 | 16 – 23 |

So a frame byte is one x-line of one layer, and its bits are y.

## Full column table

In the layout picture the **front of the cube is the top edge** and the cathode-layer
wires run along the back (bottom edge). So the top picture row is the front row (y = 0)
and the bottom row is the back row (y = 7). The table also assumes the picture is a view
**from above**, which puts the right-hand end of each picture row at x = 0 (the cube's
left when you stand at the front).
**Verify once:** in Cube Studio, light only (x = 0, y = 0, z = 0). The table says that is
**C57** (40-pin, pin 33). If a different LED lights, the picture is a view from below:
swap x → 7 − x in the table.

| Column | Cable | Pin | (x, y) | Board n | Chip | Chain | Output | Byte | Bit |
|---|---|---|---|---|---|---|---|---|---|
| C1 | 34-pin | 9 | (0, 7) | 47 | U13 | C | Q7 | 5 | 7 |
| C2 | 34-pin | 10 | (1, 7) | 55 | U14 | D | Q7 | 6 | 7 |
| C3 | 34-pin | 11 | (2, 7) | 63 | U15 | D | Q7 | 7 | 7 |
| C4 | 34-pin | 12 | (3, 7) | 39 | U12 | C | Q7 | 4 | 7 |
| C5 | 34-pin | 13 | (4, 7) | 15 | U8 | A | Q7 | 1 | 7 |
| C6 | 34-pin | 14 | (5, 7) | 31 | U10 | B | Q7 | 3 | 7 |
| C7 | 34-pin | 15 | (6, 7) | 7 | U7 | A | Q7 | 0 | 7 |
| C8 | 34-pin | 16 | (7, 7) | 23 | U9 | B | Q7 | 2 | 7 |
| C9 | 34-pin | 17 | (0, 6) | 46 | U13 | C | Q6 | 5 | 6 |
| C10 | 34-pin | 18 | (1, 6) | 54 | U14 | D | Q6 | 6 | 6 |
| C11 | 34-pin | 19 | (2, 6) | 62 | U15 | D | Q6 | 7 | 6 |
| C12 | 34-pin | 20 | (3, 6) | 38 | U12 | C | Q6 | 4 | 6 |
| C13 | 34-pin | 21 | (4, 6) | 14 | U8 | A | Q6 | 1 | 6 |
| C14 | 34-pin | 22 | (5, 6) | 30 | U10 | B | Q6 | 3 | 6 |
| C15 | 34-pin | 23 | (6, 6) | 6 | U7 | A | Q6 | 0 | 6 |
| C16 | 34-pin | 24 | (7, 6) | 22 | U9 | B | Q6 | 2 | 6 |
| C17 | 34-pin | 25 | (0, 5) | 45 | U13 | C | Q5 | 5 | 5 |
| C18 | 34-pin | 26 | (1, 5) | 53 | U14 | D | Q5 | 6 | 5 |
| C19 | 34-pin | 27 | (2, 5) | 61 | U15 | D | Q5 | 7 | 5 |
| C20 | 34-pin | 28 | (3, 5) | 37 | U12 | C | Q5 | 4 | 5 |
| C21 | 34-pin | 29 | (4, 5) | 13 | U8 | A | Q5 | 1 | 5 |
| C22 | 34-pin | 30 | (5, 5) | 29 | U10 | B | Q5 | 3 | 5 |
| C23 | 34-pin | 31 | (6, 5) | 5 | U7 | A | Q5 | 0 | 5 |
| C24 | 34-pin | 32 | (7, 5) | 21 | U9 | B | Q5 | 2 | 5 |
| C25 | 40-pin | 1 | (0, 4) | 44 | U13 | C | Q4 | 5 | 4 |
| C26 | 40-pin | 2 | (1, 4) | 52 | U14 | D | Q4 | 6 | 4 |
| C27 | 40-pin | 3 | (2, 4) | 60 | U15 | D | Q4 | 7 | 4 |
| C28 | 40-pin | 4 | (3, 4) | 36 | U12 | C | Q4 | 4 | 4 |
| C29 | 40-pin | 5 | (4, 4) | 12 | U8 | A | Q4 | 1 | 4 |
| C30 | 40-pin | 6 | (5, 4) | 28 | U10 | B | Q4 | 3 | 4 |
| C31 | 40-pin | 7 | (6, 4) | 4 | U7 | A | Q4 | 0 | 4 |
| C32 | 40-pin | 8 | (7, 4) | 20 | U9 | B | Q4 | 2 | 4 |
| C33 | 40-pin | 9 | (0, 3) | 43 | U13 | C | Q3 | 5 | 3 |
| C34 | 40-pin | 10 | (1, 3) | 51 | U14 | D | Q3 | 6 | 3 |
| C35 | 40-pin | 11 | (2, 3) | 59 | U15 | D | Q3 | 7 | 3 |
| C36 | 40-pin | 12 | (3, 3) | 35 | U12 | C | Q3 | 4 | 3 |
| C37 | 40-pin | 13 | (4, 3) | 11 | U8 | A | Q3 | 1 | 3 |
| C38 | 40-pin | 14 | (5, 3) | 27 | U10 | B | Q3 | 3 | 3 |
| C39 | 40-pin | 15 | (6, 3) | 3 | U7 | A | Q3 | 0 | 3 |
| C40 | 40-pin | 16 | (7, 3) | 19 | U9 | B | Q3 | 2 | 3 |
| C41 | 40-pin | 17 | (0, 2) | 42 | U13 | C | Q2 | 5 | 2 |
| C42 | 40-pin | 18 | (1, 2) | 50 | U14 | D | Q2 | 6 | 2 |
| C43 | 40-pin | 19 | (2, 2) | 58 | U15 | D | Q2 | 7 | 2 |
| C44 | 40-pin | 20 | (3, 2) | 34 | U12 | C | Q2 | 4 | 2 |
| C45 | 40-pin | 21 | (4, 2) | 10 | U8 | A | Q2 | 1 | 2 |
| C46 | 40-pin | 22 | (5, 2) | 26 | U10 | B | Q2 | 3 | 2 |
| C47 | 40-pin | 23 | (6, 2) | 2 | U7 | A | Q2 | 0 | 2 |
| C48 | 40-pin | 24 | (7, 2) | 18 | U9 | B | Q2 | 2 | 2 |
| C49 | 40-pin | 25 | (0, 1) | 41 | U13 | C | Q1 | 5 | 1 |
| C50 | 40-pin | 26 | (1, 1) | 49 | U14 | D | Q1 | 6 | 1 |
| C51 | 40-pin | 27 | (2, 1) | 57 | U15 | D | Q1 | 7 | 1 |
| C52 | 40-pin | 28 | (3, 1) | 33 | U12 | C | Q1 | 4 | 1 |
| C53 | 40-pin | 29 | (4, 1) | 9 | U8 | A | Q1 | 1 | 1 |
| C54 | 40-pin | 30 | (5, 1) | 25 | U10 | B | Q1 | 3 | 1 |
| C55 | 40-pin | 31 | (6, 1) | 1 | U7 | A | Q1 | 0 | 1 |
| C56 | 40-pin | 32 | (7, 1) | 17 | U9 | B | Q1 | 2 | 1 |
| C57 | 40-pin | 33 | (0, 0) | 40 | U13 | C | Q0 | 5 | 0 |
| C58 | 40-pin | 34 | (1, 0) | 48 | U14 | D | Q0 | 6 | 0 |
| C59 | 40-pin | 35 | (2, 0) | 56 | U15 | D | Q0 | 7 | 0 |
| C60 | 40-pin | 36 | (3, 0) | 32 | U12 | C | Q0 | 4 | 0 |
| C61 | 40-pin | 37 | (4, 0) | 8 | U8 | A | Q0 | 1 | 0 |
| C62 | 40-pin | 38 | (5, 0) | 24 | U10 | B | Q0 | 3 | 0 |
| C63 | 40-pin | 39 | (6, 0) | 0 | U7 | A | Q0 | 0 | 0 |
| C64 | 40-pin | 40 | (7, 0) | 16 | U9 | B | Q0 | 2 | 0 |

Layers: L1 – L8 on 34-pin pins 1 – 8 → board layers 0 – 7 → z = 0 (bottom) … 7 (top),
assuming L1 is the bottom layer (consistent with the identity `layerMap`).

## Building a raw frame (as the Studio does)

```
for each lit voxel (x, y, z):
    n = colMap[x + 8*y]          # board column
    L = layerMap[z]              # board layer
    raw[L*8 + (n >> 3)] |= 1 << (n & 7)
```

With this cube's map that simplifies to
`raw[z*8 + chipOf[x]] |= 1 << y`, with `chipOf = [5, 6, 7, 4, 1, 3, 0, 2]` (bytes for x = 0…7).
