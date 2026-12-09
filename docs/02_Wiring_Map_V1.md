# 02 · Wiring map: ribbon cables ↔ cube ↔ calibration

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

The picture is drawn **as viewed from below** (looking up at the underside of the base,
where the ribbon wires are soldered). The **front of the cube is the top edge**; the
cathode-layer wires run along the back (bottom edge). Seen from below, left and right are
swapped compared with looking down from above: the **right-hand side of the picture is the
cube's right side (x = 7)**.

## Cube coordinates (Cube Studio)

- **x** = left → right, **y** = front → back, **z** = bottom → top, each 0 – 7,
  seen from the front.
- Voxel index = x + 8·y + 64·z.

## The calibration result

Saved with **Save map for everyone** (admin page) and served by the gallery backend
(`…/exec?action=map`):

```json
{"colMap":[40, 48, 56, 32, 8, 24, 0, 16, 41, 49, 57, 33, 9, 25, 1, 17, 42, 50, 58, 34, 10, 26, 2, 18, 43, 51, 59, 35, 11, 27, 3, 19, 44, 52, 60, 36, 12, 28, 4, 20, 45, 53, 61, 37, 13, 29, 5, 21, 46, 54, 62, 38, 14, 30, 6, 22, 47, 55, 63, 39, 15, 31, 7, 23],
 "layerMap":[0,1,2,3,4,5,6,7]}
```

- `layerMap[z]` = board layer (port pin P2.z). It is the identity: **L1 / P2.0 is the bottom layer**.
- `colMap[x + 8·y]` = board column n (0 – 63), i.e. bit n of a layer's 8 bytes.
  Pattern: **n = 8·b(x) + y**, with b = [5, 6, 7, 4, 1, 3, 0, 2] for x = 0 … 7.
  So each frame byte is one left-right position x of one layer, and its bits run front → back.

## Column table

Positions follow from the picture as viewed from below: the top picture row is the front
row (y = 0), the bottom row the back row (y = 7), and the right-hand end of each picture row
is x = 7. For example, the front-left bottom LED (x = 0, y = 0, z = 0) is **C64**
(40-pin, pin 40) and the front-right one is **C57** (40-pin, pin 33).

| Column | Cable | Pin | (x, y) | Board column n |
|---|---|---|---|---|
| C1 | 34-pin | 9 | (7, 7) | 23 |
| C2 | 34-pin | 10 | (6, 7) | 7 |
| C3 | 34-pin | 11 | (5, 7) | 31 |
| C4 | 34-pin | 12 | (4, 7) | 15 |
| C5 | 34-pin | 13 | (3, 7) | 39 |
| C6 | 34-pin | 14 | (2, 7) | 63 |
| C7 | 34-pin | 15 | (1, 7) | 55 |
| C8 | 34-pin | 16 | (0, 7) | 47 |
| C9 | 34-pin | 17 | (7, 6) | 22 |
| C10 | 34-pin | 18 | (6, 6) | 6 |
| C11 | 34-pin | 19 | (5, 6) | 30 |
| C12 | 34-pin | 20 | (4, 6) | 14 |
| C13 | 34-pin | 21 | (3, 6) | 38 |
| C14 | 34-pin | 22 | (2, 6) | 62 |
| C15 | 34-pin | 23 | (1, 6) | 54 |
| C16 | 34-pin | 24 | (0, 6) | 46 |
| C17 | 34-pin | 25 | (7, 5) | 21 |
| C18 | 34-pin | 26 | (6, 5) | 5 |
| C19 | 34-pin | 27 | (5, 5) | 29 |
| C20 | 34-pin | 28 | (4, 5) | 13 |
| C21 | 34-pin | 29 | (3, 5) | 37 |
| C22 | 34-pin | 30 | (2, 5) | 61 |
| C23 | 34-pin | 31 | (1, 5) | 53 |
| C24 | 34-pin | 32 | (0, 5) | 45 |
| C25 | 40-pin | 1 | (7, 4) | 20 |
| C26 | 40-pin | 2 | (6, 4) | 4 |
| C27 | 40-pin | 3 | (5, 4) | 28 |
| C28 | 40-pin | 4 | (4, 4) | 12 |
| C29 | 40-pin | 5 | (3, 4) | 36 |
| C30 | 40-pin | 6 | (2, 4) | 60 |
| C31 | 40-pin | 7 | (1, 4) | 52 |
| C32 | 40-pin | 8 | (0, 4) | 44 |
| C33 | 40-pin | 9 | (7, 3) | 19 |
| C34 | 40-pin | 10 | (6, 3) | 3 |
| C35 | 40-pin | 11 | (5, 3) | 27 |
| C36 | 40-pin | 12 | (4, 3) | 11 |
| C37 | 40-pin | 13 | (3, 3) | 35 |
| C38 | 40-pin | 14 | (2, 3) | 59 |
| C39 | 40-pin | 15 | (1, 3) | 51 |
| C40 | 40-pin | 16 | (0, 3) | 43 |
| C41 | 40-pin | 17 | (7, 2) | 18 |
| C42 | 40-pin | 18 | (6, 2) | 2 |
| C43 | 40-pin | 19 | (5, 2) | 26 |
| C44 | 40-pin | 20 | (4, 2) | 10 |
| C45 | 40-pin | 21 | (3, 2) | 34 |
| C46 | 40-pin | 22 | (2, 2) | 58 |
| C47 | 40-pin | 23 | (1, 2) | 50 |
| C48 | 40-pin | 24 | (0, 2) | 42 |
| C49 | 40-pin | 25 | (7, 1) | 17 |
| C50 | 40-pin | 26 | (6, 1) | 1 |
| C51 | 40-pin | 27 | (5, 1) | 25 |
| C52 | 40-pin | 28 | (4, 1) | 9 |
| C53 | 40-pin | 29 | (3, 1) | 33 |
| C54 | 40-pin | 30 | (2, 1) | 57 |
| C55 | 40-pin | 31 | (1, 1) | 49 |
| C56 | 40-pin | 32 | (0, 1) | 41 |
| C57 | 40-pin | 33 | (7, 0) | 16 |
| C58 | 40-pin | 34 | (6, 0) | 0 |
| C59 | 40-pin | 35 | (5, 0) | 24 |
| C60 | 40-pin | 36 | (4, 0) | 8 |
| C61 | 40-pin | 37 | (3, 0) | 32 |
| C62 | 40-pin | 38 | (2, 0) | 56 |
| C63 | 40-pin | 39 | (1, 0) | 48 |
| C64 | 40-pin | 40 | (0, 0) | 40 |

## Building a raw frame (as the Studio does)

```
for each lit voxel (x, y, z):
    n = colMap[x + 8*y]          # board column
    L = layerMap[z]              # board layer
    raw[L*8 + (n >> 3)] |= 1 << (n & 7)
```

With this cube's map that simplifies to `raw[z*8 + b[x]] |= 1 << y`, with `b = [5, 6, 7, 4, 1, 3, 0, 2]`.
