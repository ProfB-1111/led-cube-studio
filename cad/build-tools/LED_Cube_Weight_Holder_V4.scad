// =====================================================================
//  LED_Cube_Weight_Holder_V4.scad
//  Holds a 200 g weight (30.5 mm dia x 36 mm long) lying on its side,
//  above a cube layer while you solder.
//
//  HOW IT WORKS
//    Six legs reach down between the anodes and rest on three neighbouring
//    cathode wires (x = 0, 20, 40), at two points along each wire, halfway
//    between rows. A shallow groove at each leg tip sits on the wire.
//    The legs angle outward along the wires, so the stance (40 x 40 mm by
//    default) is wider than the cradle above it.
//    Each anode stands 2.54 mm to the +X side of its cathode wire, so each leg
//    sits mostly on the -X side of its wire: the groove is near the leg's +X
//    face, and that face stays clear of the anodes. The legs can then be wide
//    and still lean past the anode rows.
//    The weight lies in a cradle with its axis across the wires, low and
//    centred over the six legs. End walls stop it sliding out.
//    If spacer blades are under those mid-row points, the weight presses
//    straight down onto them.
//
//  AXES (build orientation, same as the layer template):
//    The cathode wires run along Y. The leg tips sit at x = 0, 20, 40 and
//    y = centre_y +/- stance_y / 2 (default 10 and 50: halfway between rows).
//    Z = 0 is the collar top of the layer being soldered. The wires sit at z = 2.75.
//
//  Printed upside down: the cradle top is on the bed and the legs point up.
// =====================================================================


// ---------------------------------------------------------------------
//  1. WEIGHT
// ---------------------------------------------------------------------
weight_d      = 30.5;
weight_len    = 36.0;
weight_gap    = 0.4;      // clearance around the weight
cradle_depth  = 10.0;     // how deep the weight sits in the cradle
cradle_floor  = 2.0;      // material under the weight
side_wall     = 2.5;      // material beside the cradle at its rim
end_wall      = 2.5;      // minimum end-wall thickness


// ---------------------------------------------------------------------
//  2. CUBE
// ---------------------------------------------------------------------
pitch         = 20.0;
lead_size     = 0.5;
wire_z        = 2.75;     // cathode wire centre, above the collar top
anode_top     = 28.0;     // anode length above the collar
clear_above   = 3.0;      // gap between the anode tips and the underside of the cradle


// ---------------------------------------------------------------------
//  3. LEGS
// ---------------------------------------------------------------------
wires         = 3;        // number of cathode wires the legs sit on
stance_y      = 40;       // tip-to-tip distance along the wires (36 also works)
centre_y      = 30;       // cradle centre along the wires (30 = halfway between rows)
cradle_y      = 34.2;     // cradle width across the wires (kept small; the legs splay out)
leg_x         = 4.5;      // leg width across the wire
anode_clear   = 0.7;      // gap between each leg's +X face and the anodes
anode_dx      = 2.54;     // anode offset from its cathode wire (+X)
leg_y         = 6.0;      // leg size along the wire
groove_w      = 0.65;     // groove that sits on the wire (same fit as the spacers)
groove_d      = 0.4;
groove_lead   = 0.3;

$fn = 96;


// =====================================================================
//  CALCULATED VALUES
// =====================================================================
span_x  = (wires - 1) * pitch;
centre  = [span_x / 2, centre_y];
leg_pts = [ for (i = [0 : wires - 1], s = [-1, 1]) [i * pitch, centre_y + s * stance_y / 2] ];
leg_xr  = anode_dx - lead_size / 2 - anode_clear;      // leg +X face, relative to its wire


r_pocket  = weight_d / 2 + weight_gap;
base_z    = anode_top + clear_above;               // underside of the cradle
axis_z    = base_z + cradle_floor + r_pocket;      // weight axis height
rim_z     = base_z + cradle_floor + cradle_depth;  // top of the cradle
chord     = 2 * sqrt(r_pocket * r_pocket - (r_pocket - cradle_depth) * (r_pocket - cradle_depth));

pocket_len = weight_len + 2 * weight_gap;
block_x    = max(pocket_len + 2 * end_wall, span_x + leg_x + 2);   // covers the outer legs
block_y    = max(chord + 2 * side_wall, cradle_y);
leg_z0     = wire_z + lead_size / 2 - groove_d;    // leg tip (groove floor rests on the wire)

// Leg tops sit just inside the cradle footprint; the tips splay out to the stance
top_dy     = block_y / 2 - (leg_y + 2) / 2;         // top centre, from the cradle centre (Y)
function leg_top(p) = [p[0], centre[1] + sign(p[1] - centre[1]) * min(top_dy, abs(p[1] - centre[1]))];
// Leg centre at height z (straight line from tip to top)
function leg_at(p, z) = let(t = (z - leg_z0) / (base_z - leg_z0), q = leg_top(p))
                        [p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1])];

eps = 0.01;


// =====================================================================
//  PARTS
// =====================================================================

// Cradle block with a half-round trough for the weight (axis along X)
module cradle() {
    difference() {
        translate([centre[0] - block_x / 2, centre[1] - block_y / 2, base_z])
            cube([block_x, block_y, rim_z - base_z]);
        // the weight's pocket
        translate([centre[0] - pocket_len / 2, centre[1], axis_z])
            rotate([0, 90, 0]) cylinder(r = r_pocket, h = pocket_len);
        // small chamfer along the trough rims
        for (s = [-1, 1])
            translate([centre[0] - pocket_len / 2, centre[1] + s * chord / 2, rim_z])
                rotate([45, 0, 0]) cube([pocket_len, 1.2, 1.2], center = false);
    }
}

// One leg: from its tip on the wire, angled up into the cradle.
// It sits mostly on the -X side of the wire, clear of the anodes on the +X side.
module leg(p) {
    q = leg_top(p);
    difference() {
        hull() {
            translate([p[0] + leg_xr - leg_x, p[1] - leg_y / 2, leg_z0]) cube([leg_x, leg_y, eps]);
            translate([q[0] + leg_xr - leg_x - 1, q[1] - leg_y / 2 - 1, base_z])   // widens away from the anodes
                cube([leg_x + 1, leg_y + 2, cradle_floor]);
        }
        // groove for the cathode wire (runs along Y)
        translate([p[0] - groove_w / 2, p[1] - leg_y, leg_z0 - 1])
            cube([groove_w, 2 * leg_y, groove_d + 1]);
        // lead-in chamfer on the groove
        translate([p[0], p[1] + leg_y, leg_z0]) rotate([90, 0, 0])
            linear_extrude(2 * leg_y)
                polygon([[-groove_w / 2 - groove_lead, -eps], [groove_w / 2 + groove_lead, -eps],
                         [groove_w / 2, groove_lead], [-groove_w / 2, groove_lead]]);
    }
}

// Braces between neighbouring legs, just under the cradle and above the anode tips
module braces() {
    z = anode_top + 0.5;          // above the anode tips, so braces can cross anode rows
    h = base_z - z + eps;
    for (a = leg_pts, b = leg_pts)
        if (norm(a - b) > 0 && (a[0] == b[0] || a[1] == b[1]) && norm(a - b) <= max(pitch, stance_y) + eps
            && (a[0] < b[0] || (a[0] == b[0] && a[1] < b[1])))
            let(pa = leg_at(a, z), pb = leg_at(b, z))
            hull() {
                translate([pa[0] + leg_xr - 1.5, pa[1], z]) cylinder(d = 3, h = h);
                translate([pb[0] + leg_xr - 1.5, pb[1], z]) cylinder(d = 3, h = h);
            }
}

module holder() {
    union() {
        cradle();
        for (p = leg_pts) leg(p);
        // braces, trimmed to the cradle footprint along X
        intersection() {
            braces();
            translate([centre[0] - block_x / 2, -100, -1]) cube([block_x, 300, 200]);
        }
    }
}


// Each tip should land on plain wire, away from the LED rows (y = 0, 20, ...)
for (p = leg_pts) {
    r = p[1] - pitch * floor(p[1] / pitch);
    if (r < 5 || r > pitch - 4) echo(str("WARNING: leg tip at y = ", p[1], " is close to an LED row"));
}

// =====================================================================
//  OUTPUT: upside down for printing (cradle rim on the bed)
// =====================================================================
translate([0, 0, rim_z]) mirror([0, 0, 1]) holder();
