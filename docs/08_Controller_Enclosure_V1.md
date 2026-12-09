# 08 · Controller enclosure

A 3D-printed box for the kit controller PCB, the same 225 × 225 × 40 mm footprint as the
cube base, so the cube base stands on top of it (its four feet sit in pockets on the lid).

Source: [`cad/controller-enclosure/LED_Cube_Controller_Enclosure_V17.scad`](../cad/controller-enclosure/LED_Cube_Controller_Enclosure_V17.scad)
(set `part = "…"` to export). Fit-test coupons: `LED_Cube_Controller_Tests_V4.scad`.

**Orientation:** front = PCB edge A, back = C, left = B, right = D.
Origin at the front-left-bottom corner; x right, y back, z up.

## Features

| Feature | Details |
|---|---|
| PCB mount | 151 × 150 mm board centred left-right, moved 15 mm forward (room for the DC plug). Four standoffs (Ø12 flaring to 18 mm) hanging from the lid; M2.5 × 12 from below. PCB top at z = 23. |
| Lid | 3 mm top; four Ø12.8 × 2.5 mm foot pockets (25 mm in from the edges) on bosses, for the cube base's feet. |
| Bottom cover | 3.5 mm inset plate with feet, 7 × M2.5 × 12 into posts blended into the walls. |
| Ribbon + DC insert | Back wall, centre: the 40-pin (top) and 34-pin (bottom) ribbons and the 4 mm DC cable leave through a clamped, gripping insert. The top jaw is part of the body (45° wedge); a mid and a lower piece slide up and screw on (2 + 2 × M2.5 × 6). Ridges and channels grip each cable. |
| Switch extenders | **PWR** (square, back wall, 4 mm travel, latching) and **RST** (round with a key, right wall, 1 mm travel), each in a guide sleeve; 5 mm engraved labels. |
| USB-TTL dock | Left wall, outside: magnetic dock for the 60 × 17 × 9 mm USB-TTL module (Ø10 × 5 mm magnet flush in a 2 mm lip at the USB-A end), 45° sill and top chamfer, engraved **TTL**. |
| TTL wire pocket | Inside, above the PCB, from the left wall to the back: stores the adapter cable. Floor plate on 3 screws; the cable passes a **strain-relief clamp under the plate** (one 3.1 × 2.6 mm groove for a 3 mm cable, three grip teeth, flat screwed cap 2 × M2.5 × 6) and an 8 mm entry slot. |

## Parts and printing

All parts print without supports in the orientation exported (PLA, 0.4 mm nozzle).

| File | Qty | Orientation / notes |
|---|---|---|
| `LED_Cube_Controller_Body_V15.stl` | 1 | Upside down (lid on the bed). Largest part. |
| `LED_Cube_Controller_Cover_V15.stl` | 1 | Flat top on the bed, feet up. |
| `LED_Cube_Controller_WirePocketFloor_V17.stl` | 1 | Upside down; clamp block and screw recesses facing up. |
| `LED_Cube_Controller_WireClampCap_V15.stl` | 1 | Recesses up. |
| `LED_Cube_Controller_InsertLower_V15.stl` | 1 | Flat face on the bed. |
| `LED_Cube_Controller_InsertMid_V15.stl` | 1 | Flat face on the bed. |
| `LED_Cube_Controller_PowerExtender_V16.stl` | 1 | Lying flat (flange on three sides); U-slot open onto the bed. |
| `LED_Cube_Controller_ResetExtender_V15.stl` | 1 | Standing; add a **5–6 mm brim** so it does not tip. |

The V15 / V16 / V17 file numbers are the model version each part last changed in; together
they are the current set.

## Hardware

| Screw | Qty | Where |
|---|---|---|
| M2.5 × 12 | 11 | cover → body (7), PCB → standoffs (4) |
| M2.5 × 6 | 9 | floor plate (3), clamp cap (2), insert (4: lower → mid 2, mid → body jaw 2) |
| Magnet Ø10 × 5 mm | 1 | dock lip |

All screws are M2.5 pan-head self-tappers into 2.2 mm pilots.

## Assembly order

1. Fit the magnet in the dock lip.
2. Lay the PCB in from below onto the standoffs (switch posts into the extenders' sockets)
   and screw it in (4 × M2.5 × 12).
3. Route the USB-TTL cable: through the entry slot, along the clamp groove, close the clamp cap.
   Coil the spare cable in the pocket and screw the floor plate in.
4. Plug in the ribbons and the DC cable; seat them in the jaw, add the mid and lower insert
   pieces.
5. Screw on the bottom cover.

## Version notes worth knowing

- **V15:** earlier exports were *mirror images* (`mirror()` instead of a rotation to flip parts
  for printing). V13 / V14 print files must not be used.
- **V16:** power extender prints flat (it tipped over standing up).
- **V17:** single 3 mm USB-TTL cable instead of three 1.5 mm wires.
- Every past change is listed at the top of the `.scad` file.
