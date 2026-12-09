// =====================================================================
//  LED_Cube_Layer_Spacer_V1.scad
//  Removable spacer blade that holds two cube layers exactly 20 mm apart
//  while you solder the anodes. Print 4.
//
//  HOW IT WORKS
//    1. Stand the blade on edge on the lower layer, halfway between two
//       rows, across the cathode wires. Each wire drops into a groove on
//       the bottom edge.
//    2. Lower the next layer on top so its wires drop into the top grooves.
//       The layers are now 20.0 mm apart (wire centre to wire centre) and
//       the chains are held 20 mm apart sideways.
//    3. Solder the anodes.
//    4. Twist the handle about 30 degrees. The upper layer lifts about
//       0.1 mm as the flat groove floors roll over, then the blade drops
//       clear of both layers' wires.
//       Do not twist past about 38 degrees: the corners would reach the
//       anodes of the next row.
//    5. Slide the blade out sideways.
//
//  AXES: the blade lies along X. Its long axis (the twist axis) is the
//  X axis. Z is up when the blade is standing in the cube. The wire
//  centres sit at z = +10 and z = -10.
//
//  part = "blade" exports one spacer, lying flat, ready to print.
//  part = "test"  exports a short piece with two grooves for tuning the fit.
// =====================================================================

part = "blade";          // [blade, test]


// ---------------------------------------------------------------------
//  1. CUBE DIMENSIONS
// ---------------------------------------------------------------------
layer_pitch = 20.0;      // wire centre to wire centre, between layers
chain_pitch = 20.0;      // spacing of the cathode wires along the blade
chains      = 8;
lead_size   = 0.5;       // cathode lead (square)


// ---------------------------------------------------------------------
//  2. GROOVES  (tune with part = "test")
// ---------------------------------------------------------------------
groove_width = 0.65;     // lead + 0.075 per side
groove_depth = 0.5;      // lead sits flush with the edge
lead_in      = 0.3;      // 45-degree chamfer at the mouth of each groove
lift         = 0.05;     // detent: how far each layer lifts as you start twisting


// ---------------------------------------------------------------------
//  3. BLADE
// ---------------------------------------------------------------------
thickness   = 3.0;
end_overhang = 12;       // blade length past the first and last wire
window_h    = 12;        // lightening windows between grooves
window_gap  = 3;         // web left on each side of a groove
window_r    = 1.5;

handle_len  = 22;        // past the last wire's end overhang
handle_h    = 18;
finger_hole = 7;

$fn = 64;


// =====================================================================
//  CALCULATED VALUES
// =====================================================================
floor_r  = layer_pitch / 2 - lead_size / 2;   // groove floor height (9.75)
outer_r  = floor_r + groove_depth;            // rounded edge radius (10.25)

// The groove floor is flat in the middle and rounded outside that.
// A flat half-width of f lifts each layer by sqrt(floor_r^2 + f^2) - floor_r.
flat_half   = min(thickness / 2, sqrt((floor_r + lift)^2 - floor_r^2));
floor_round = floor_r + lift;                 // radius of the rounded part

x1 = -end_overhang;
x2 = (chains - 1) * chain_pitch + end_overhang;

eps = 0.01;


// =====================================================================
//  2D PROFILES ACROSS THE BLADE  (u = Y across the thickness, v = Z)
// =====================================================================

// Outer edge: the thickness, with top and bottom rounded about the twist axis
module outer_profile() {
    intersection() {
        square([thickness, 2 * outer_r + 2], center = true);
        circle(r = outer_r, $fn = 240);
    }
}

// Groove floor: flat over the middle (the detent), rounded beyond
module floor_profile() {
    intersection() {
        square([thickness, 2 * floor_r], center = true);
        circle(r = floor_round, $fn = 240);
    }
}

// Extrude a (Y, Z) profile along X from x0 to x1
module along_x(x0, x1)
    multmatrix([[0, 0, 1, x0], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
        linear_extrude(x1 - x0) children();


// =====================================================================
//  PARTS
// =====================================================================

// One groove pair (top and bottom) centred at x = xg
module groove(xg) {
    // Main slot: everything outside the groove floor, across the slot width
    along_x(xg - groove_width / 2, xg + groove_width / 2)
        difference() { square([thickness + 2, 2 * outer_r + 4], center = true); floor_profile(); }
    // 45-degree lead-in at the mouth, top and bottom
    for (s = [1, -1])
        scale([1, 1, s])
            translate([xg, thickness / 2 + 1, 0]) rotate([90, 0, 0])
                linear_extrude(thickness + 2)
                    polygon([[-groove_width / 2, outer_r - lead_in],
                             [ groove_width / 2, outer_r - lead_in],
                             [ groove_width / 2 + lead_in + 1, outer_r + 1],
                             [-groove_width / 2 - lead_in - 1, outer_r + 1]]);
}

// Lightening window between two grooves
module window(xa, xb) {
    w = xb - xa;
    translate([xa, thickness / 2 + 1, -window_h / 2]) rotate([90, 0, 0])
        linear_extrude(thickness + 2)
            offset(r = window_r) offset(delta = -window_r)
                square([w, window_h]);
}

// Handle past the last wire, with a finger hole (kept inside the blade height)
module handle() {
    translate([x2 - eps, thickness / 2, 0]) rotate([90, 0, 0])
        linear_extrude(thickness)
            difference() {
                hull() {
                    translate([0, -handle_h / 2]) square([eps, handle_h]);
                    translate([handle_len - handle_h / 2, 0]) circle(d = handle_h);
                }
                translate([handle_len - handle_h / 2, 0]) circle(d = finger_hole);
            }
}

module blade(xa, xb, n_grooves, with_handle) {
    difference() {
        union() {
            along_x(xa, xb) outer_profile();
            if (with_handle) handle();
        }
        for (i = [0 : n_grooves - 1]) groove(i * chain_pitch);
        for (i = [0 : n_grooves - 2])
            window(i * chain_pitch + window_gap, (i + 1) * chain_pitch - window_gap);
    }
}


// =====================================================================
//  OUTPUT  (laid flat on the bed: thickness is vertical)
// =====================================================================
echo(str("Detent lift per layer: ",
         sqrt(floor_r^2 + flat_half^2) - floor_r, " mm"));

rotate([90, 0, 0]) translate([0, thickness / 2, 0]) {   // flat face down
    if (part == "test")
        blade(-8, chain_pitch + 8, 2, false);
    else
        blade(x1, x2, chains, true);
}
