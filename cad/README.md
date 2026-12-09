# CAD files

OpenSCAD models (`.scad`, parametric and commented) and ready-to-print STLs, printed in PLA
on a Prusa Core One L+ with a 0.4 mm nozzle. Each `.scad` file starts with a description,
its tunable parameters and a version history; set `part = "…"` at the top to export a part.
The number in a file name is the model version that part last changed in.

All STLs are exported in their print orientation and need no supports unless noted.

## `build-tools/`: jigs for building the cube

| File | Qty | What it is for |
|---|---|---|
| `LED_Cube_Bend_Jig_V4.scad` / `.stl` | 1 | Bends each LED's cathode 92° (springs back to 90°), 2 mm below the collar over a 0.5 mm radius, and sets the trim length (22 mm). Lay the LED in the pocket, sweep the lead to the stop, flush-cut along the plate edge. |
| `LED_Cube_Bend_Cap_V3.scad` / `.stl` | 1 | Hold-down cap that slides over the bend jig: keeps the LED seated while bending. |
| `LED_Cube_Bend_Coupon_V3.stl` | 1 | Small test print to tune the jig's slot clearances first. |
| `LED_Cube_Layer_Template_V2.scad` / `.stl` | 1 | 64 pockets on a 20 mm grid. LEDs drop in body-down; each bent cathode tail lands on the next LED for a lap joint, forming one layer. |
| `LED_Cube_Anode_Bender_V1.scad`, `…JawA_V1.stl`, `…JawB_V1.stl` | 1 each | Clamshell squeezed over a row of LEDs in the template: puts the same small S-jog in all 8 anodes so they clear the LED below. Printed upright. |
| `LED_Cube_Layer_Ejector_V2.scad` / `.stl` | 1 | Pushes a finished layer up out of the template: every LED at once. |
| `LED_Cube_Corner_Tower_V8.scad` | | Corner towers that hold each layer exactly 20 mm above the last while stacking (the cube is built upside down). |
| `LED_Cube_Corner_Tower_Base_V7.stl` | 1 | Tower base; the layer template drops into it. Flat on its floor. |
| `LED_Cube_Corner_Tower_Module_V3.stl` | 28 | Stacking modules, 7 per corner; cups hold the corner LEDs. |
| `LED_Cube_Corner_Tower_Skeleton_V8.stl` | 1 | Frame that keeps the four towers square. Top face down. |
| `LED_Cube_Corner_Tower_Base_Test_V7.stl` | 1 | Test corner of the tower base, to check the fit. |
| `LED_Cube_Layer_Spacer_V1.scad` / `.stl` | 4 | Spacer blades between layers; grooves hold the wires 20 mm apart. Twist ~30° and slide out after soldering. |
| `LED_Cube_Layer_Spacer_Test_V1.stl` | 1 | Short test piece of the spacer. |
| `LED_Cube_Weight_Holder_V4.scad` / `.stl` | 1 | Holds a 200 g weight on six legs that rest on the cathode wires while soldering. Printed upside down. |

## `cube-base/`: the base the cube stands in

40 mm tall square base. The 64 anodes pass through the top and are pinched under bars;
the 8 layer wires drop in behind the back row. Ribbon wires are soldered underneath and
leave through **34-pin (top) and 40-pin (bottom) lock headers** in the rear wall.
Covered by a 20 cm open-top acrylic box.

| File | Qty | What it is for |
|---|---|---|
| `LED_Cube_Base_V6.scad` | | Source for all base parts. |
| `LED_Cube_Base_Body_V6.stl` | 1 | The base body. Printed upside down. |
| `LED_Cube_Base_GrooveEnforcer_V6.stl` | | Support-enforcer volume for the ribbon slots: load it as a *support enforcer* on the body in PrusaSlicer. |
| `LED_Cube_Base_PinchBar_V5.stl` | 7 | Clamp the bent anode leads under each row. |
| `LED_Cube_Base_BackPinchBar_V5.stl` | 1 | Back-row bar; also pinches the layer wires. |
| `LED_Cube_Base_RibbonClamp_V5.stl` | 1 | Clamps both ribbons together at the rear wall. |
| `LED_Cube_Base_Cover_V5.stl` | 1 | Bottom cover. |

Screws (M2.5 pan-head self-tappers): 12 mm for the lock headers (4), ribbon clamp (2) and
cover (7); 6 mm for the pinch bars (36).

## `controller-enclosure/`: box for the controller PCB

Same 225 × 225 × 40 mm footprint as the cube base, which stands on top (its feet sit in
pockets on the lid). Holds the kit PCB, routes the ribbons and DC cable through a clamped
insert in the back wall, brings the power and reset switches out through extenders, and has
a magnetic dock for the USB-TTL adapter on the left side with a cable pocket inside.

| File | Qty | What it is for |
|---|---|---|
| `LED_Cube_Controller_Enclosure_V17.scad` | | Source for all enclosure parts. |
| `LED_Cube_Controller_Body_V15.stl` | 1 | Main body. Printed upside down (lid on the bed). |
| `LED_Cube_Controller_Cover_V15.stl` | 1 | Bottom cover with feet. Flat top on the bed. |
| `LED_Cube_Controller_InsertLower_V15.stl` | 1 | Lower piece of the ribbon/DC cable insert (back wall). Flat face on the bed. |
| `LED_Cube_Controller_InsertMid_V15.stl` | 1 | Middle piece of the insert. Flat face on the bed. |
| `LED_Cube_Controller_PowerExtender_V16.stl` | 1 | Extends the latching power button (SW1) to the back wall. Prints lying flat. |
| `LED_Cube_Controller_ResetExtender_V15.stl` | 1 | Extends the reset button to the right wall. Prints standing: **add a 5–6 mm brim**. |
| `LED_Cube_Controller_WirePocketFloor_V17.stl` | 1 | Floor of the USB-TTL cable pocket, with the cable strain-relief clamp (3 mm cable) underneath. Printed upside down. |
| `LED_Cube_Controller_WireClampCap_V15.stl` | 1 | Flat cap that closes the cable clamp. |
| `LED_Cube_Controller_Tests_V4.scad` | | Small fit-test coupons cut from the body (insert wall, TTL dock, reset and power guides), to check fits before the full print. |

Hardware: 11 × M2.5 × 12 (cover 7, PCB 4), 9 × M2.5 × 6 (cable-pocket floor 3, clamp cap 2,
insert 4), one Ø10 × 5 mm magnet in the dock.

Do **not** use enclosure print files older than V15: earlier exports were mirror images.

## `qr-sign/`: two-colour QR sign

100 × 112 mm sign whose QR code opens the Cube Studio start page.

| File | Qty | What it is for |
|---|---|---|
| `LED_Cube_Studio_QR_V2.scad` | | Source; `width` rescales the sign, the label text is editable. |
| `LED_Cube_Studio_QR_Sign_V2.stl` | 1 | One-piece sign for a single extruder: add a colour change at **3.0 mm** (light base, dark squares). |
| `LED_Cube_Studio_QR_Base_V2.stl`, `…Dark_V2.stl` | 1 each | The two colours as separate parts, for a multi-material printer. |
