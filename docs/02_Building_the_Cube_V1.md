# 02 · Building the cube: jigs and base

All parts are OpenSCAD models (human-readable, parametric) printed in PLA on a
Prusa Core One L+ (0.4 mm nozzle). Files are in [`cad/build-tools/`](../cad/build-tools)
and [`cad/cube-base/`](../cad/cube-base). Each `.scad` file starts with a
*HOW IT WORKS* section and its tunable parameters; set `part = "…"` to export a part.

## LED and cube geometry

| Item | Value |
|---|---|
| LED | rectangular, 2.0 × 5.02 mm body, 6 mm long, 3 × 1 mm collar, 0.5 mm square leads, 2.54 mm pitch |
| Cube pitch | 20 mm between LEDs and between layers |
| Cathode | bent 92° (springback to 90°), 2 mm below the collar, 0.5 mm inside radius, trimmed to 22 mm |
| Layers | cathode tails form 8 chains per layer, lap-soldered onto the next LED's bend |
| Anodes | small S-jog so each anode clears the LED below, soldered vertically into columns |

## Build sequence and tools

| Step | Tool (file) | What it does |
|---|---|---|
| 1. Bend and trim cathodes (×512) | **Bend jig** `LED_Cube_Bend_Jig_V4` + **hold-down cap** `LED_Cube_Bend_Cap_V3` | LED lies in a pocket; sweep the cathode around the rounded bend block to the stop, then flush-cut along the plate edge. The cap slides over the jig, holds the LED down and seats its collar. |
| 2. Assemble a layer | **Layer template** `LED_Cube_Layer_Template_V2` | 64 pockets on a 20 mm grid; LEDs drop in body-down, collars flush; each 22 mm tail lands on the next LED's bend for a lap joint. Set `leds_x = 2, leds_y = 3` for a test print. |
| 3. Jog the anodes | **Anode bender** `LED_Cube_Anode_Bender_V1` (jaws A + B) | Clamshell squeezed over one row: puts the same S-jog in all 8 anodes. |
| 4. Release the layer | **Layer ejector** `LED_Cube_Layer_Ejector_V2` | Template goes into the base; pressing down pushes every LED up through its hole at once. |
| 5. Stack the layers | **Corner towers** `LED_Cube_Corner_Tower_V8` (base, 28 modules, skeleton) | The template drops into the tower base; each layer's four corner LEDs sit in cups on 20 mm modules, and the skeleton frame squares the towers while you tack the layer. The cube is built upside down and flipped onto the base at the end. |
| 5a. Layer spacing | **Spacer blades** `LED_Cube_Layer_Spacer_V1` (print 4) | Stand between layers, grooves hold the wires exactly 20 mm apart; twist ~30° and slide out after soldering. |
| 5b. Hold-down | **Weight holder** `LED_Cube_Weight_Holder_V4` | Holds a 200 g weight on six legs resting on the cathode wires while soldering. |

Test coupons (bend coupon, template test, base test corner, spacer `part = "test"`) are
there to tune clearances before printing the full parts.

## Cube base (`LED_Cube_Base_V6`)

- 40 mm tall square base; the cube stands on its bottom layer with all 64 anodes
  through holes in the top. Anode jogs point to the **rear**; cathode tails at the **front**.
- The 8 cathode-layer wires (1 mm magnet wire) drop through holes just **behind the back row**.
- Underneath: each anode row runs through a rib; anodes are bent forward and pinched under a
  bar (7 × `bar`, 1 × `back_bar` which also pinches the layer wires). Ribbon wires are
  soldered to the lead ends (see sheet 04 for the pin layout).
- Rear wall: **34-pin lock header on top, 40-pin below**; both ribbons enter through slots
  and are clamped together under one plate.
- Screws (M2.5 pan-head self-tappers, pilots 2.2 mm): **12 mm** for the lock headers (4),
  ribbon clamp (2) and cover (7); **6 mm** for the pinch bars (36).
- Print the body upside down; `GrooveEnforcer_V6` is a support-enforcer for the ribbon slots.
- Covered by a 20 cm open-top 3 mm acrylic box (아크릴집 / acrylzip.com).

## Parts to print

| File | Qty | Notes |
|---|---|---|
| `LED_Cube_Bend_Jig_V4.stl`, `LED_Cube_Bend_Cap_V3.stl` | 1 each | |
| `LED_Cube_Layer_Template_V2.stl` | 1 | |
| `LED_Cube_Anode_Bender_JawA_V1.stl`, `…JawB_V1.stl` | 1 each | printed upright |
| `LED_Cube_Layer_Ejector_V2.stl` | 1 | |
| `LED_Cube_Corner_Tower_Base_V7.stl` | 1 | flat on its floor, no supports |
| `LED_Cube_Corner_Tower_Module_V3.stl` | 28 | 7 per corner |
| `LED_Cube_Corner_Tower_Skeleton_V8.stl` | 1 | top face down |
| `LED_Cube_Layer_Spacer_V1.stl` | 4 | |
| `LED_Cube_Weight_Holder_V4.stl` | 1 | upside down |
| `LED_Cube_Base_Body_V6.stl` (+ `GrooveEnforcer_V6`) | 1 | upside down |
| `LED_Cube_Base_PinchBar_V5.stl` | 7 | |
| `LED_Cube_Base_BackPinchBar_V5.stl`, `…RibbonClamp_V5.stl`, `…Cover_V5.stl` | 1 each | |
