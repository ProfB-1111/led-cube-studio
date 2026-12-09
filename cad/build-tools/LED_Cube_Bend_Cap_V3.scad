// =====================================================================
//  LED_Cube_Bend_Cap_V3.scad
//  Hold-down cap for LED_Cube_Bend_Jig_V4b
//
//  HOW IT WORKS
//    The cap is a box with one open end that fits over the back end of the
//    jig plate. Slide it on from the back (the LED-tip end), open end first,
//    until its open front face hits the raised bend bar.
//    - The back wall closes off the back of the jig.
//    - The top web presses the LED down into the pocket.
//    - The bottom web grips the underside of the plate.
//    - The two side webs wrap around both long edges of the plate.
//    Sliding the cap on also pushes the LED's collar against the pocket's
//    front wall.
//
//    Top view, with the cap on the jig:
//
//         .--------.
//        /          \ ............ LED-side plate edge (+Y)
//       |   [LED]    |=========
//       |            |  bend bar
//       |    cap     |  |
//       |            |  |  ... jig plate continues toward +X
//       |            |  |
//        \          / ........... trim edge (-Y)
//         '--------'
//       ^ closed back   ^ open front face stops on the bend bar (x = 0)
//
//  AXES: same as the jig.
//    X = along the leads (the cap slides toward +X)
//    Y = across the jig
//    Z = up. The plate top is z = 0 and the LED centreline is y = 0.
// =====================================================================


// ---------------------------------------------------------------------
//  1. JIG DIMENSIONS  (must match LED_Cube_Bend_Jig_V4b)
// ---------------------------------------------------------------------
plate_thick = 4.5;      // jig plate_thick
plate_y1    = -22.0;    // jig plate_y1: trim edge (= -trim_length)
plate_y2    = 5.65;     // jig plate_y2: LED-side edge
plate_x1    = -7.0;     // jig plate_x1: back end of the plate
led_top     = 1.49;     // how far the LED sticks up above the plate


// ---------------------------------------------------------------------
//  2. CAP SIZE
// ---------------------------------------------------------------------
back_wall     = 1.5;    // thickness of the closed back wall
back_gap      = 0.20;   // gap between the back wall and the back of the jig
top_thick     = 2.5;    // top web thickness
bottom_thick  = 2.0;    // bottom web thickness
side_thick    = 2.0;    // side web thickness (both sides)
corner_round  = 3.0;    // corner radius seen from the top
edge_round    = 1.0;    // radius on all other outside edges (must be < corner_round)


// ---------------------------------------------------------------------
//  3. FIT  (tune after a test print)
// ---------------------------------------------------------------------
press      = 0.15;      // how far the top web pushes the LED down (clamping force)
side_gap   = 0.20;      // gap between each side web and the plate edge
bottom_gap = 0.05;      // gap between the bottom web and the plate underside
lead_in    = 0.6;       // ramp on the inside front edges so the cap slides on easily

$fn = 48;


// =====================================================================
//  CALCULATED VALUES
// =====================================================================
// Front face of the cap stops against the bend bar at x = 0
cap_x1 = plate_x1 - back_gap - back_wall;
cap_x2 = 0;

// Inside of the sleeve (the hole the plate slides through)
in_y1 = plate_y1 - side_gap;
in_y2 = plate_y2 + side_gap;
in_z1 = -plate_thick - bottom_gap;     // top surface of the bottom web
in_z2 = led_top - press;               // underside of the top web

// Outside of the cap
out_y1 = in_y1 - side_thick;
out_y2 = in_y2 + side_thick;
out_z1 = in_z1 - bottom_thick;
out_z2 = in_z2 + top_thick;

eps = 0.01;


// =====================================================================
//  PARTS
// =====================================================================

// Rounded rectangle from corner (x1,y1) to (x2,y2)
module rounded_rect(x1, y1, x2, y2, r) {
    offset(r = r) offset(delta = -r)
        translate([x1, y1]) square([x2 - x1, y2 - y1]);
}

// Solid outer block: corners rounded to corner_round seen from the top,
// and all edges rounded to edge_round.
// Shrink the block by edge_round on every side, then roll a ball over it.
module outer_block() {
    r = edge_round;
    minkowski() {
        translate([0, 0, out_z1 + r])
            linear_extrude(out_z2 - out_z1 - 2*r)
                rounded_rect(cap_x1 + r, out_y1 + r, cap_x2 - r, out_y2 - r,
                             corner_round - r);
        sphere(r = r, $fn = 24);
    }
}

// Hole for the plate and LED: open at the front, closed by the back wall
module plate_slot() {
    slot_x1 = plate_x1 - back_gap;     // inside face of the back wall
    translate([slot_x1, in_y1, in_z1])
        cube([cap_x2 - slot_x1 + 1, in_y2 - in_y1, in_z2 - in_z1]);
}

// Ramps on the inside top and bottom edges of the FRONT face (the end that
// goes on first) so the cap rides over the back of the plate and the LED tip
module lead_in_ramps() {
    s = lead_in * sqrt(2);
    for (z = [in_z2, in_z1])
        translate([cap_x2, in_y1, z])
            rotate([0, 45, 0])
                translate([-s/2, 0, -s/2])
                    cube([s, in_y2 - in_y1, s]);
}


// =====================================================================
//  ASSEMBLY
// =====================================================================
difference() {
    outer_block();
    plate_slot();
    lead_in_ramps();
}
