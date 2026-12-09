// =====================================================================
//  LED_Cube_Layer_Ejector_V2.scad
//  Ejector base for LED_Cube_Layer_Template_V2
//
//  HOW IT WORKS
//    1. Set the template (with the soldered layer in it) into the base.
//       The wall lines it up so every pin sits under an LED body.
//    2. Press the template straight down with both hands. The template
//       slides down over the pins, the pins push every LED body up through
//       its hole together, and the template stops on the base floor.
//    3. Lift the layer off by its anodes or tails.
//    4. Hook your fingers into the half-circle notches in the walls and
//       lift the template back out of the base.
//
//  AXES: same X and Y as the template (first cathode lead at x = 0, y = 0,
//  tails pointing toward -Y). Z = up, with the base floor top at z = 0.
// =====================================================================


// ---------------------------------------------------------------------
//  1. TEMPLATE DIMENSIONS  (must match LED_Cube_Layer_Template_V2)
// ---------------------------------------------------------------------
leds_x        = 8;
leds_y        = 8;
pitch         = 20.0;
lead_pitch    = 2.54;
led_width     = 5.02;
body_thick    = 2.0;
collar_thick  = 3.0;
pocket_gap    = 0.15;
plate_margin  = 8.0;
corner_radius = 3.0;
tail_len      = 22.0;
tail_cover    = 4.0;

// How far the LED bodies hang below the template's plate top.
// The body bottoms sit level with the bottom of the template's rim.
template_height = 7.0;   // plate_thick + rim_height


// ---------------------------------------------------------------------
//  2. EJECTOR SETTINGS
// ---------------------------------------------------------------------
push_clear  = 0.5;       // how far the body bottoms end up ABOVE the template top
pin_w       = 4.4;       // pin size across the leads (body hole is 5.32)
pin_t       = 1.6;       // pin size along the tails  (body hole is 2.30)

floor_thick = 2.0;
wall_thick  = 2.0;
wall_gap    = 0.4;       // gap between the wall and the template edge
wall_above  = 3.0;       // wall stands this far above the pin tips, so the
                         // template is already lined up before the pins touch

grip_radius = 9.0;       // half-circle finger notch in the middle of each wall

$fn = 48;


// =====================================================================
//  CALCULATED VALUES
// =====================================================================
// Same outline formulas as the template
body_offset_x = lead_pitch / 2;
hole_x   = led_width    + 2 * pocket_gap;
recess_y = collar_thick + 2 * pocket_gap;

plate_x1 = body_offset_x - hole_x / 2 - plate_margin;
plate_x2 = (leds_x - 1) * pitch + body_offset_x + hole_x / 2 + plate_margin;
plate_y1 = min(-recess_y / 2 - plate_margin, -tail_len - tail_cover);
plate_y2 = (leds_y - 1) * pitch + recess_y / 2 + plate_margin;

// Pin height: lifts the body bottoms from the rim bottom to above the plate top
pin_h  = template_height + push_clear;
wall_h = pin_h + wall_above;

eps = 0.01;


// =====================================================================
//  PARTS
// =====================================================================

// Rounded rectangle from corner (x1,y1) to (x2,y2)
module rounded_rect(x1, y1, x2, y2, r) {
    offset(r = r) offset(delta = -r)
        translate([x1, y1]) square([x2 - x1, y2 - y1]);
}

// Template outline, grown by the wall gap
module pocket_outline() {
    offset(delta = wall_gap)
        rounded_rect(plate_x1, plate_y1, plate_x2, plate_y2, corner_radius);
}

// Floor plate
module base_floor() {
    translate([0, 0, -floor_thick])
        linear_extrude(floor_thick)
            offset(delta = wall_thick) pocket_outline();
}

// Wall around the template
module wall() {
    linear_extrude(wall_h)
        difference() {
            offset(delta = wall_thick) pocket_outline();
            pocket_outline();
        }
}

// Half-circle finger notches, one in the middle of each wall
module finger_grips() {
    o   = wall_gap + wall_thick;                  // wall outer face, beyond the template edge
    len = wall_thick + 2;                         // cut only through the wall
    xm  = (plate_x1 + plate_x2) / 2;
    ym  = (plate_y1 + plate_y2) / 2;
    // Walls on the -Y and +Y sides
    for (y = [plate_y1 - o + wall_thick / 2, plate_y2 + o - wall_thick / 2])
        translate([xm, y, wall_h]) rotate([90, 0, 0])
            cylinder(r = grip_radius, h = len, center = true);
    // Walls on the -X and +X sides
    for (x = [plate_x1 - o + wall_thick / 2, plate_x2 + o - wall_thick / 2])
        translate([x, ym, wall_h]) rotate([0, 90, 0])
            cylinder(r = grip_radius, h = len, center = true);
}

// One push pin, centred under an LED body, with a small chamfer on top
module pin() {
    c = 0.4;
    translate([body_offset_x, 0, 0])
        hull() {
            translate([-pin_w / 2, -pin_t / 2, 0])
                cube([pin_w, pin_t, pin_h - c]);
            translate([-pin_w / 2 + c, -pin_t / 2 + c, 0])
                cube([pin_w - 2 * c, pin_t - 2 * c, pin_h]);
        }
}


// =====================================================================
//  ASSEMBLY
// =====================================================================
union() {
    base_floor();
    difference() {
        wall();
        finger_grips();
    }
    for (i = [0 : leds_x - 1], j = [0 : leds_y - 1])
        translate([i * pitch, j * pitch, -eps]) pin();
}
