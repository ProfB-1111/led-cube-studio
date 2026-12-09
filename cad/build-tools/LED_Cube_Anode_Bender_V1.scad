// =====================================================================
//  LED_Cube_Anode_Bender_V1.scad
//  Clamshell that puts a small S-shaped jog in every anode of one row,
//  so each anode clears the LED below it in the finished cube.
//  Works on LED_Cube_Layer_Template_V2.
//
//  HOW IT WORKS
//    1. Lay side A on the row, on the side away from the cathode tails.
//       Its flat bottom presses every collar flush into the template.
//    2. Set side B on the plate on the cathode-tail side of the anodes.
//       The square pegs on A's end blocks go into B's holes.
//    3. Squeeze A and B together until the end blocks meet.
//       Each anode is pressed into the S-shaped channel between the jaws:
//       straight for jog_start, a smooth S-bend, then straight again,
//       jog_offset further over.
//    4. Open, move to the next row, repeat.
//
//  AXES: same as the layer template, centred on the row being bent.
//    X = along the row (first LED's cathode at x = 0, anode at x = 2.54)
//    Y = across the row. The anodes jog toward +Y; the cathode tails
//        point toward -Y.
//    Z = up. The template top (collar faces) is z = 0.
//
//  part = "A" or "B" exports one jaw upright, ready to print.
//  part = "assembly" shows both jaws closed, for checking.
// =====================================================================

part = "assembly";      // [A, B, assembly]


// ---------------------------------------------------------------------
//  1. LED AND TEMPLATE  (must match the layer template)
// ---------------------------------------------------------------------
leds_in_row = 8;
pitch       = 20.0;
lead_pitch  = 2.54;      // anode is this far from the cathode, along X
lead_root   = 0.6;       // lead size next to the collar (thickest part)


// ---------------------------------------------------------------------
//  2. THE JOG
// ---------------------------------------------------------------------
jog_start   = 2.0;       // straight anode above the collar before the bend
jog_offset  = 2.2;       // sideways jog (2.2 clears the 3 mm collar below)
jog_angle   = 45;        // steepest angle of the S, from vertical
bend_radius = 1.0;       // radius of both curves in the S (on the lead centreline)


// ---------------------------------------------------------------------
//  3. JAW SIZES
// ---------------------------------------------------------------------
jaw_height  = 20;        // grip height
a_depth     = 8;         // how far A reaches toward +Y
b_depth     = 8;         // how far B reaches toward -Y
end_len     = 6;         // solid end block past the row, each end
end_margin  = 1.0;       // gap from the outer LED collars to the end blocks

relief_w    = 2.4;       // cathode slot width (along X) at every LED
relief_h    = 4.5;       // cathode slot height: stub, bend and resting tail

peg_size    = 3.0;       // square alignment pegs on A
peg_len     = 6.0;
peg_z       = 12;        // peg height
peg_gap     = 0.15;      // clearance on each side of the peg in B's holes


// ---------------------------------------------------------------------
//  4. FIT
// ---------------------------------------------------------------------
channel_gap = 0.05;      // clearance on each side of the lead in the channel

$fn = 48;


// =====================================================================
//  CALCULATED VALUES
// =====================================================================
half_w = lead_root / 2 + channel_gap;     // half width of the channel

// Row extent along X: collars run from 1.27 - 2.51 to 1.27 + 2.51
// around each LED's body centre
row_x1 = lead_pitch / 2 - 2.51 - end_margin;
row_x2 = (leds_in_row - 1) * pitch + lead_pitch / 2 + 2.51 + end_margin;
bar_x1 = row_x1 - end_len;
bar_x2 = row_x2 + end_len;

// --- Anode centreline, as a list of [y, z] points ---
// Two arcs of jog_angle each, joined by a straight run at jog_angle.
arc_y    = bend_radius * (1 - cos(jog_angle));   // sideways step of one arc
arc_z    = bend_radius * sin(jog_angle);         // height of one arc
slant_y  = jog_offset - 2 * arc_y;               // sideways step of the straight run
slant_z  = slant_y / tan(jog_angle);
jog_end  = jog_start + 2 * arc_z + slant_z;      // where the anode is straight again

steps = 12;
arc1 = [ for (i = [0 : steps])
         let(a = jog_angle * i / steps)
         [ bend_radius * (1 - cos(a)), jog_start + bend_radius * sin(a) ] ];
arc2 = [ for (i = [0 : steps])
         let(a = jog_angle * (1 - i / steps))
         [ jog_offset - bend_radius * (1 - cos(a)), jog_end - bend_radius * sin(a) ] ];
centreline = concat([[0, -1]], arc1, arc2, [[jog_offset, jaw_height + 1]]);

eps = 0.01;


// =====================================================================
//  2D PROFILES  (u = Y, v = Z)
// =====================================================================

// Everything on the B side (-Y side) of the anode centreline
module b_side_2d() {
    polygon(concat(centreline, [[-50, jaw_height + 1], [-50, -1]]));
}

// The S-shaped channel the anode is formed in
module channel_2d() {
    for (i = [0 : len(centreline) - 2])
        hull() {
            translate(centreline[i])     circle(r = half_w);
            translate(centreline[i + 1]) circle(r = half_w);
        }
}

// Bounding boxes of each jaw
module a_box_2d() translate([-50, 0]) square([50 + a_depth, jaw_height]);
module b_box_2d() translate([-b_depth, 0]) square([b_depth + jog_offset + 1, jaw_height]);

// Extrude a (Y, Z) profile along X from x0 to x1
module along_x(x0, x1)
    multmatrix([[0, 0, 1, x0], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
        linear_extrude(x1 - x0) children();


// =====================================================================
//  PARTS
// =====================================================================

// Cathode relief slot at every LED, through the whole jaw in Y
module cathode_reliefs() {
    for (i = [0 : leds_in_row - 1])
        translate([i * pitch - relief_w / 2, -50, -1])
            cube([relief_w, 100, relief_h + 1]);
}

// One alignment peg position at each end block
function peg_xs() = [bar_x1 + end_len / 2, bar_x2 - end_len / 2];

// Side A: presses the collars, holds the anode roots, receives the jog
module jaw_a() {
    difference() {
        union() {
            // Row section: channel cut out
            along_x(row_x1 - eps, row_x2 + eps)
                difference() { a_box_2d(); b_side_2d(); channel_2d(); }
            // End blocks: no channel, so B closes solidly against them
            for (x0 = [bar_x1, row_x2])
                along_x(x0, x0 + end_len)
                    difference() { a_box_2d(); b_side_2d(); }
        }
        cathode_reliefs();
    }
    // Square pegs pointing toward B (-Y)
    for (x = peg_xs())
        translate([x - peg_size / 2, jog_offset - peg_len, peg_z - peg_size / 2])
            cube([peg_size, peg_len + 1, peg_size]);
}

// Side B: pushes each anode over into A
module jaw_b() {
    difference() {
        union() {
            along_x(row_x1 - eps, row_x2 + eps)
                difference() { intersection() { b_box_2d(); b_side_2d(); } channel_2d(); }
            for (x0 = [bar_x1, row_x2])
                along_x(x0, x0 + end_len)
                    intersection() { b_box_2d(); b_side_2d(); }
        }
        cathode_reliefs();
        // Holes for A's pegs
        for (x = peg_xs())
            translate([x - peg_size / 2 - peg_gap, jog_offset - peg_len - 1,
                       peg_z - peg_size / 2 - peg_gap])
                cube([peg_size + 2 * peg_gap, peg_len + 1 + eps, peg_size + 2 * peg_gap]);
    }
}


// =====================================================================
//  OUTPUT
// =====================================================================
echo(str("Anode is straight again ", jog_end, " mm above the collar"));

if (part == "A") jaw_a();
else if (part == "B") jaw_b();
else {
    color("orange") jaw_a();
    color("mediumpurple") jaw_b();
}
