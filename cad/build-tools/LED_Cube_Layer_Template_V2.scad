// =====================================================================
//  LED_Cube_Layer_Template_V2.scad
//  Layer soldering template for the 8x8x8 LED cube
//  (default: full 8 x 8 layer. Set leds_x = 2, leds_y = 3 for a test print)
//
//  HOW IT WORKS
//    1. Drop each bent LED into a pocket, body down. The body goes through
//       the hole and the collar sits in its recess, flush with the plate top.
//       The anode points straight up. Every cathode tail points toward -Y.
//    2. Each 22 mm cathode tail runs 20 mm to the next LED and lands on top
//       of that LED's bend. Solder it there (the lap joint).
//    3. Push the finished layer out from below through the holes.
//
//  AXES (looking down on the template)
//    X = across the cathode chains
//    Y = along the cathode chains (the tails point toward -Y)
//    Z = up. The plate top is z = 0.
//    The cathode lead of the first LED is at x = 0, y = 0.
// =====================================================================


// ---------------------------------------------------------------------
//  1. LED DIMENSIONS  (same LED as the bending jig)
// ---------------------------------------------------------------------
body_thick   = 2.0;     // body thickness (along the tail direction)
body_len     = 6.0;     // body length below the collar
collar_thick = 3.0;     // collar thickness (along the tail direction)
collar_len   = 1.0;     // collar height
led_width    = 5.02;    // width across the leads
lead_size    = 0.5;
lead_pitch   = 2.54;    // the anode sits this far from the cathode, toward +X


// ---------------------------------------------------------------------
//  2. GRID
// ---------------------------------------------------------------------
leds_x = 8;             // number of cathode chains
leds_y = 8;             // LEDs per chain
pitch  = 20.0;          // LED spacing in both directions


// ---------------------------------------------------------------------
//  3. CLEARANCES  (tune after the test print)
// ---------------------------------------------------------------------
pocket_gap   = 0.15;    // gap on each side of the body and collar
collar_drop  = 0.0;     // extra recess depth (positive = collar sits lower)


// ---------------------------------------------------------------------
//  4. TEMPLATE BODY SIZES
// ---------------------------------------------------------------------
plate_thick   = 3.0;    // the collar recess is cut into this
plate_margin  = 8.0;    // plate border around the outer pockets
corner_radius = 3.0;

rim_width     = 3.0;    // rim around the underside that the template stands on
rim_height    = 4.0;    // body hangs below the plate; keep body_len - plate_thick + 1 or more

// Tail landing: extra plate on the -Y edge so the last row's cathode tails
// lie over the plate instead of hanging out past the edge
tail_len      = 22.0;   // cathode tail length (from the bending jig trim_length)
tail_cover    = 4.0;    // plate beyond the tail tips

// Support ribs under the plate (stop a large plate sagging).
// They run along X, midway between rows, so they stay clear of the LED bodies.
support_ribs  = true;
support_w     = 1.6;

// Optional tail-support ribs between LEDs (hold each tail straight and level)
tail_ribs     = false;
rib_width     = 1.6;
rib_end_gap   = 3.0;    // stop this far short of the next pocket (solder access)
bend_dist     = 2.0;    // collar face to the start of the bend (from the bending jig)
bend_radius   = 0.5;    // inside bend radius (from the bending jig)
rib_groove_w  = 0.7;    // groove on top of the rib
rib_groove_d  = 0.3;

$fn = 48;


// =====================================================================
//  CALCULATED VALUES  (no need to edit below here)
// =====================================================================
// The LED body is centred between its two leads
body_offset_x = lead_pitch / 2;

// Pocket sizes
hole_x     = led_width    + 2 * pocket_gap;
hole_y     = body_thick   + 2 * pocket_gap;
recess_y   = collar_thick + 2 * pocket_gap;
recess_d   = collar_len + collar_drop;

// Plate outline (around the pocket centres)
plate_x1 = body_offset_x - hole_x / 2 - plate_margin;
plate_x2 = (leds_x - 1) * pitch + body_offset_x + hole_x / 2 + plate_margin;
plate_y1 = min(-recess_y / 2 - plate_margin,   // normal border
               -tail_len - tail_cover);       // or far enough to cover the end tails
plate_y2 = (leds_y - 1) * pitch + recess_y / 2 + plate_margin;

// Height of the underside of a cathode tail above the plate
tail_bottom = bend_dist + bend_radius - collar_drop;

eps = 0.01;


// =====================================================================
//  PARTS
// =====================================================================

// Rounded rectangle from corner (x1,y1) to (x2,y2)
module rounded_rect(x1, y1, x2, y2, r) {
    offset(r = r) offset(delta = -r)
        translate([x1, y1]) square([x2 - x1, y2 - y1]);
}

// Flat plate
module plate() {
    translate([0, 0, -plate_thick])
        linear_extrude(plate_thick)
            rounded_rect(plate_x1, plate_y1, plate_x2, plate_y2, corner_radius);
}

// Rim under the plate edge so the LED bodies hang clear of the bench
module rim() {
    translate([0, 0, -plate_thick - rim_height])
        linear_extrude(rim_height + eps)
            difference() {
                rounded_rect(plate_x1, plate_y1, plate_x2, plate_y2, corner_radius);
                offset(delta = -rim_width)
                    rounded_rect(plate_x1, plate_y1, plate_x2, plate_y2, corner_radius);
            }
}

// Support ribs under the plate, one midway between each pair of rows
module support_ribs() {
    for (j = [0 : leds_y - 2])
        translate([plate_x1 + rim_width / 2, j * pitch + pitch / 2 - support_w / 2,
                   -plate_thick - rim_height])
            cube([plate_x2 - plate_x1 - rim_width, support_w, rim_height + eps]);
    // and one across the tail-landing area
    translate([plate_x1 + rim_width / 2, (plate_y1 - recess_y / 2) / 2 - support_w / 2,
               -plate_thick - rim_height])
        cube([plate_x2 - plate_x1 - rim_width, support_w, rim_height + eps]);
}

// One LED pocket, centred on the cathode lead position
module pocket() {
    translate([body_offset_x, 0, 0]) {
        // Collar recess
        translate([-hole_x / 2, -recess_y / 2, -recess_d])
            cube([hole_x, recess_y, recess_d + 1]);
        // Body hole, straight through the plate
        translate([-hole_x / 2, -hole_y / 2, -plate_thick - 1])
            cube([hole_x, hole_y, plate_thick + 2]);
    }
}

// One tail-support rib, running from this LED toward the next one in -Y
module tail_rib() {
    y_start = -recess_y / 2 - 0.5;
    y_end   = -pitch + recess_y / 2 + rib_end_gap;
    difference() {
        translate([-rib_width / 2, y_end, -eps])
            cube([rib_width, y_start - y_end, tail_bottom + eps]);
        translate([-rib_groove_w / 2, y_end - 1, tail_bottom - rib_groove_d])
            cube([rib_groove_w, y_start - y_end + 2, 1]);
    }
}

// Grid size engraved on the underside (mirrored so it reads correctly)
module label() {
    translate([(plate_x1 + plate_x2) / 2, plate_y1 + rim_width + 4, -plate_thick - eps])   // in the tail-landing area
        linear_extrude(0.4) mirror([1, 0, 0])
            text(str("V2  ", leds_x, "x", leds_y), size = 4,
                 halign = "center", valign = "center");
}


// =====================================================================
//  ASSEMBLY
// =====================================================================
difference() {
    union() {
        plate();
        rim();
        if (support_ribs) support_ribs();
        if (tail_ribs)
            for (i = [0 : leds_x - 1], j = [1 : leds_y - 1])
                translate([i * pitch, j * pitch, 0]) tail_rib();
    }
    for (i = [0 : leds_x - 1], j = [0 : leds_y - 1])
        translate([i * pitch, j * pitch, 0]) pocket();
    label();
}
