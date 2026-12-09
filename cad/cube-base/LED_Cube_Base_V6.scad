// =====================================================================
//  LED_Cube_Base_V6.scad
//  Base for the 8x8x8 LED cube, with ribbon-cable lock headers.
//
//  THE CUBE ON THE BASE
//    The finished cube stands on its bottom layer's cathode wires, with all
//    64 anode columns pushed fully into the anode holes. The anode jogs
//    point to the REAR. The unused cathode tails are at the front.
//    8 cathode-layer wires (1 mm magnet wire) drop into holes directly
//    behind the back-row LEDs, so they hide behind the LEDs from the front.
//
//  UNDERNEATH
//    Each row of 8 anode holes runs through a rib. Each anode is bent 90 deg
//    toward the FRONT and pinched under that row's bar (6 mm screws). The
//    back bar also pinches the 8 cathode-layer wires, which bend toward the
//    REAR. Ribbon wires are soldered to the lead ends.
//    Both ribbon cables come in through slots in the rear wall and are
//    clamped together under one plate against the ribbon ledge.
//
//  REAR WALL (outside)
//    34-pin lock header on top, 40-pin below. Each ribbon leaves its header
//    pointing down and turns into the slot 1 mm below it.
//
//  SCREWS (M2.5 pan-head self-tappers, all pilots 2.2 mm)
//    12 mm: lock headers (4), ribbon clamp (2), cover (7)
//     6 mm: pinch bars (36)
//
//  AXES (top view, from the front)
//    x = 0 is the cathode-wire side of the LEFT column's anode; y = 0 is the
//    FRONT row. Rows and columns are 20 mm apart. z = 0 is the top surface.
//    LED (i, j): body centre (20i + 1.27, 20j); anode hole at (20i, 20j + 2.2);
//    cathode wire on the surface at x = 20i + 2.54.
//
//  PARTS  (each one is ready to print, flat, no supports)
//    part = "base"      -> the main body, printed upside down (top surface on the bed)
//    part = "bar"       -> pinch bar for rows 1-7 (print 7)
//    part = "back_bar"  -> pinch bar for the back row + cathode-layer wires (print 1)
//    part = "clamp"     -> ribbon clamp plate (print 1)
//    part = "cover"     -> bottom cover, printed outside face up (print 1)
//    part = "test_leds" -> test coupon: 6 LEDs (back two rows, left three
//                          columns) with their cathode-layer holes, ribs and bars
//    part = "test_rear" -> test coupon: rear wall with both header mounts,
//                          ribbon slots, ledge and clamp plate
//    part = "enforcer"  -> support enforcers for the two ribbon slots. Same
//                          coordinates as "base" and "test_rear", so load it
//                          together with either one as a multi-part object.
//    part = "test_recess" -> test coupon: one corner of the acrylic-box groove
//    part = "groove_enforcer"      -> support enforcer for the acrylic groove (load with "base")
//    part = "groove_enforcer_test" -> the same, clipped to the "test_recess" coupon
//    part = "check"     -> everything in place, for checking
// =====================================================================

part = "check";


// ---------------------------------------------------------------------
//  1. CUBE  (must match the cube as built)
// ---------------------------------------------------------------------
leds          = 8;
pitch         = 20.0;
lead_pitch    = 2.54;      // anode to cathode wire, in X
led_width     = 5.02;
collar_thick  = 3.0;
anode_jog     = 2.2;       // the anode's straight part is this far behind the LED (toward the rear)

anode_hole    = 3.0;       // plain round hole, big enough to take the anode's jog
anode_hole_y  = 1.45;      // hole centre, behind the LED centreline: midway between where the
                           // jog crosses the surface (0.7) and the straight part (2.2)
cath_wire     = 1.0;       // cathode-layer magnet wire
cath_hole     = 1.8;       // 1 mm magnet wire, with room for enamel and print shrinkage
cath_behind   = 5.5;       // cathode-layer holes: this far behind the back-row centreline


// ---------------------------------------------------------------------
//  2. BASE BODY
// ---------------------------------------------------------------------
margin        = 40.0;      // LED body edge to the base edge, all four sides
height        = 40.0;      // overall height, cover included
top_thick     = 3.0;
wall          = 6.0;
corner_r      = 5.0;

rib_h         = 6.0;       // ribs under each anode row
rib_front     = 7.0;       // rib reaches this far in front of the anode holes ...
rib_back      = 2.0;       // ... and this far behind them
rib_end       = 6.0;       // rib runs this far past the outer anode holes in X
back_rib_past = 7.5;       // back rib runs this far behind the cathode-layer holes


// ---------------------------------------------------------------------
//  3. PINCH BARS
// ---------------------------------------------------------------------
bar_thick     = 3.0;
anode_groove  = [0.6, 0.3];   // width, depth: locates each anode on the bar
cath_groove   = [1.1, 0.5];   // same for the cathode-layer wires
bar_screw_dx  = 10.0;      // screws sit midway between anodes, every second gap


// ---------------------------------------------------------------------
//  4. REAR WALL: HEADERS, SLOTS, RIBBON LEDGE
// ---------------------------------------------------------------------
// z ranges (top surface = 0)
hdr34_z       = [-17, -9];
slot34_z      = [-20, -18];
hdr40_z       = [-29, -21];
slot40_z      = [-32, -30];
hdr34_holes   = 67.0;      // mounting-slot spacing
hdr40_holes   = 75.0;
ribbon34_w    = 43.0;
ribbon40_w    = 51.0;
slot_extra    = 2.0;       // slot is this much wider than the ribbon
ribbon_t      = 1.0;       // measured ribbon thickness

ledge_w       = 70.0;      // ribbon ledge, hangs from the top plate
ledge_d       = 16.0;      // depth from the rear wall
pad40         = [10, 5, 7];   // pads behind the 40-pin screws: x, depth, full-depth height
pad40_taper   = 5.0;       // pad tapers to the wall over this height above, so it prints
                           // upside down without supports
clamp_thick   = 5.0;       // solid plate, thick enough not to flex
clamp_squeeze = 0.3;       // the two stacked ribbons are pressed this much in total
flange_gap    = 2.0;       // space between the flanges = 40-pin ribbon width + this
clamp_d       = 10.0;      // clamp plate depth (Y)
clamp_screw_dx = 31.0;     // clamp screws, each side of centre (outside both ribbons)


// ---------------------------------------------------------------------
//  5. COVER
// ---------------------------------------------------------------------
cover_thick   = 3.5;
cover_gap     = 0.2;       // all round, inside the walls
post_d        = 11.0;      // cover posts, joined to the walls
post_in       = 11.0;      // post centre from the outside face
head_d        = 5.6;       // counterbore for M2.5 pan heads (5.0 x 1.75)
head_h        = 2.0;
bar_head_h    = 1.8;       // counterbore depth in the pinch bars
foot_d        = 12.0;
foot_h        = 2.0;
foot_in       = 25.0;

// Screws
pilot         = 2.2;
clear         = 2.8;
pilot_12      = 11.0;      // pilot depth for 12 mm screws
pilot_6       = 5.0;       // pilot depth for 6 mm screws

// ---------------------------------------------------------------------
//  6. ACRYLIC COVER RECESS
//  아크릴집 3 mm open-top box, 20 x 20 x 20 cm. The shop confirmed 20 cm is
//  the OUTSIDE size (wall included), so the inside is 194 mm.
// ---------------------------------------------------------------------
acrylic_recess = true;
acrylic_outer  = 200.0;    // box outside size (square)
acrylic_wall   = 3.0;      // box wall thickness
recess_gap     = 0.5;      // clearance each side of the wall (hand-made box, allow for tolerance)
recess_depth   = 5.0;
recess_floor   = 3.0;      // plastic left under the groove
recess_ring_w  = 10.0;     // ring under the top plate, only where the groove is, so the
                           // rest of the top stays 3 mm (lead lengths are unchanged)
recess_ring_h  = recess_depth + recess_floor - top_thick;

$fn = 32;


// =====================================================================
//  CALCULATED VALUES
// =====================================================================
last = (leds - 1) * pitch;
body_x  = lead_pitch / 2;                          // body centre, from the anode
cube_x1 = body_x - led_width / 2;                  // LED body edges
cube_x2 = last + body_x + led_width / 2;
cube_y1 = -collar_thick / 2;
cube_y2 = last + collar_thick / 2;
cx = (cube_x1 + cube_x2) / 2;                      // base centre = cube centre
cy = (cube_y1 + cube_y2) / 2;
side = max(cube_x2 - cube_x1, cube_y2 - cube_y1) + 2 * margin;   // square
X1 = cx - side / 2;  X2 = cx + side / 2;
Y1 = cy - side / 2;  Y2 = cy + side / 2;
H  = height;                                       // body bottom is z = -H (cover flush)

rib_bot  = -top_thick - rib_h;
cath_y   = last + cath_behind;
function anode_y(j) = j * pitch + anode_jog;
function rib_y1(j)  = anode_y(j) - rib_front;
function rib_y2(j)  = j == leds - 1 ? cath_y + back_rib_past : anode_y(j) + rib_back;
rib_x1 = -rib_end;
rib_x2 = last + rib_end;
bar_screw_xs = [for (i = [0 : 2 : leds - 2]) i * pitch + bar_screw_dx];

ledge_y1 = Y2 - wall - ledge_d;
ledge_bot = slot34_z[1];                           // ledge underside = top of the 34-pin slot
flange_h  = 2 * ribbon_t - clamp_squeeze;          // flanges on the ledge, one each side of the ribbons
flange_in = (ribbon40_w + flange_gap) / 2;         // flange inner face, from the centreline
clamp_top = ledge_bot - flange_h;                  // clamp seats on the flanges
clamp_y   = ledge_y1 + clamp_d / 2;

posts = [[X1 + post_in, Y1 + post_in], [X2 - post_in, Y1 + post_in],
         [X1 + post_in, Y2 - post_in], [X2 - post_in, Y2 - post_in],
         [cx, Y1 + post_in], [X1 + post_in, cy], [X2 - post_in, cy]];

eps = 0.01;


// =====================================================================
//  HELPERS
// =====================================================================
module rounded_rect(x1, y1, x2, y2, r)
    offset(r = r) offset(delta = -r) translate([x1, y1]) square([x2 - x1, y2 - y1]);
module outline() rounded_rect(X1, Y1, X2, Y2, corner_r);
module inside()  offset(delta = -wall) outline();

// Pilot hole straight up from z (for screws driven from below)
module pilot_up(x, y, z, depth) translate([x, y, z - eps]) cylinder(d = pilot, h = depth + eps);


// =====================================================================
//  HOLES THROUGH THE TOP
// =====================================================================
module anode_hole(i, j)
    translate([i * pitch, j * pitch + anode_hole_y, rib_bot - 1])
        cylinder(d = anode_hole, h = -rib_bot + 2);

module cath_hole(i)
    translate([i * pitch + body_x, cath_y, rib_bot - 1]) cylinder(d = cath_hole, h = -rib_bot + 2);


// =====================================================================
//  MAIN BODY  (built right way up; printed upside down)
// =====================================================================
module base_body() {
    difference() {
        union() {
            // Top plate
            translate([0, 0, -top_thick]) linear_extrude(top_thick) outline();
            // Walls
            translate([0, 0, -H]) linear_extrude(H) difference() { outline(); inside(); }
            // Anode-row ribs (the back one is deeper, for the cathode-layer wires)
            for (j = [0 : leds - 1])
                translate([rib_x1, rib_y1(j), rib_bot])
                    cube([rib_x2 - rib_x1, rib_y2(j) - rib_y1(j), rib_h + eps]);
            // Ribbon ledge, hanging from the top plate
            translate([cx - ledge_w / 2, ledge_y1, ledge_bot])
                cube([ledge_w, ledge_d + eps, -top_thick - ledge_bot + eps]);
            // Flanges under the ledge, either side of the ribbons: the clamp seats on these
            for (s = [-1, 1])
                translate([s > 0 ? cx + flange_in : cx - ledge_w / 2, ledge_y1, clamp_top])
                    cube([ledge_w / 2 - flange_in, ledge_d + eps, flange_h + eps]);
            // Pads behind the 40-pin header screws
            for (s = [-1, 1])
                translate([cx + s * hdr40_holes / 2 - pad40[0] / 2, Y2 - wall, (hdr40_z[0] + hdr40_z[1]) / 2 - 6])
                    hull() {
                        translate([0, -pad40[1], 0]) cube([pad40[0], pad40[1] + eps, pad40[2]]);
                        translate([0, 0, pad40[2] + pad40_taper]) cube([pad40[0], eps, eps]);
                    }
            // Ring under the acrylic groove
            if (acrylic_recess)
                translate([0, 0, -top_thick - recess_ring_h]) linear_extrude(recess_ring_h + eps) difference() {
                    translate([cx, cy]) square(acrylic_outer - acrylic_wall + recess_ring_w, center = true);
                    translate([cx, cy]) square(acrylic_outer - acrylic_wall - recess_ring_w, center = true);
                }
            // Cover posts
            for (p = posts)
                translate([p[0], p[1], -H + cover_thick]) cylinder(d = post_d, h = H - cover_thick - top_thick + eps);
        }
        // Recess for the acrylic cover
        if (acrylic_recess)
            translate([0, 0, -recess_depth]) linear_extrude(recess_depth + 1) difference() {
                translate([cx, cy]) square(acrylic_outer + 2 * recess_gap, center = true);
                translate([cx, cy]) square(acrylic_outer - 2 * acrylic_wall - 2 * recess_gap, center = true);
            }
        // Anode and cathode-layer holes
        for (i = [0 : leds - 1], j = [0 : leds - 1]) anode_hole(i, j);
        for (i = [0 : leds - 1]) cath_hole(i);
        // Pinch-bar pilots: one row per rib, plus a second row on the back rib
        for (j = [0 : leds - 1], x = bar_screw_xs)
            pilot_up(x, anode_y(j) - (rib_front - rib_back) / 2, rib_bot, pilot_6);
        for (x = bar_screw_xs)
            pilot_up(x, cath_y + back_rib_past / 2, rib_bot, pilot_6);
        // Ribbon slots through the rear wall
        translate([cx - (ribbon34_w + slot_extra) / 2, Y2 - wall - 1, slot34_z[0]])
            cube([ribbon34_w + slot_extra, wall + 2, slot34_z[1] - slot34_z[0]]);
        translate([cx - (ribbon40_w + slot_extra) / 2, Y2 - wall - 1, slot40_z[0]])
            cube([ribbon40_w + slot_extra, wall + 2, slot40_z[1] - slot40_z[0]]);
        // Header pilots, from the outside face in
        for (s = [-1, 1]) {
            translate([cx + s * hdr34_holes / 2, Y2 + eps, (hdr34_z[0] + hdr34_z[1]) / 2])
                rotate([90, 0, 0]) cylinder(d = pilot, h = pilot_12 - 5 + wall);
            translate([cx + s * hdr40_holes / 2, Y2 + eps, (hdr40_z[0] + hdr40_z[1]) / 2])
                rotate([90, 0, 0]) cylinder(d = pilot, h = wall + pad40[1] - 0.5);
        }
        // Ribbon-clamp pilots, up into the ledge
        for (s = [-1, 1]) pilot_up(cx + s * clamp_screw_dx, clamp_y, clamp_top, pilot_12 - 1);
        // Cover pilots, up into the posts
        for (p = posts) pilot_up(p[0], p[1], -H + cover_thick, pilot_12);
    }
}


// =====================================================================
//  PINCH BARS  (built in place: top face against the rib)
// =====================================================================
module pinch_bar(j) {
    y1 = rib_y1(j);  y2 = rib_y2(j);
    translate([0, 0, rib_bot - bar_thick])
    difference() {
        translate([rib_x1, y1, 0]) cube([rib_x2 - rib_x1, y2 - y1, bar_thick]);
        // anode grooves, along Y (each anode runs forward from its hole)
        for (i = [0 : leds - 1])
            translate([i * pitch - anode_groove[0] / 2, y1 - 1, bar_thick - anode_groove[1]])
                cube([anode_groove[0], anode_y(j) - y1 + 1 + anode_hole / 2, 1]);
        // cathode-layer grooves (back bar only), running toward the rear
        if (j == leds - 1)
            for (i = [0 : leds - 1])
                translate([i * pitch + body_x - cath_groove[0] / 2, cath_y - cath_hole / 2, bar_thick - cath_groove[1]])
                    cube([cath_groove[0], y2 - cath_y + 1, 1]);
        // screw holes + counterbores (head on the underside)
        ys = j == leds - 1 ? [anode_y(j) - (rib_front - rib_back) / 2, cath_y + back_rib_past / 2]
                           : [anode_y(j) - (rib_front - rib_back) / 2];
        for (x = bar_screw_xs, y = ys) translate([x, y, -1]) {
            cylinder(d = clear, h = bar_thick + 2);
            cylinder(d = head_d, h = 1 + bar_head_h);
        }
    }
}


// =====================================================================
//  RIBBON CLAMP  (built in place: top face presses the ribbons)
// =====================================================================
// A flat plate. It seats hard on the two flanges under the ledge, so the
// screws can be fully tightened and the ribbons are only pressed clamp_squeeze.
module ribbon_clamp()
    translate([cx - ledge_w / 2, ledge_y1, clamp_top - clamp_thick])
    difference() {
        cube([ledge_w, clamp_d, clamp_thick]);
        for (s = [-1, 1]) translate([ledge_w / 2 + s * clamp_screw_dx, clamp_d / 2, -1]) {
            cylinder(d = clear, h = clamp_thick + 2);
            cylinder(d = head_d, h = 1 + bar_head_h);
        }
    }


// =====================================================================
//  COVER  (built in place, flush with the bottom of the walls)
// =====================================================================
module cover() {
    translate([0, 0, -H])
    difference() {
        union() {
            linear_extrude(cover_thick) offset(delta = -cover_gap) inside();
            for (sx = [-1, 1], sy = [-1, 1])
                translate([cx + sx * (side / 2 - foot_in), cy + sy * (side / 2 - foot_in), -foot_h])
                    cylinder(d = foot_d, h = foot_h + eps);
        }
        for (p = posts) translate([p[0], p[1], -1]) {
            cylinder(d = clear, h = cover_thick + 2);
            cylinder(d = head_d, h = 1 + head_h);
        }
    }
}


// =====================================================================
//  TEST COUPONS
// =====================================================================
// 6 LEDs: columns 1-3, back two rows, with their cathode-layer holes
tl_x = [rib_x1 - 2, 2 * pitch + 18];
tl_y = [rib_y1(leds - 2) - 3, rib_y2(leds - 1) + 3];
module test_leds_body()
    intersection() {
        base_body();
        translate([tl_x[0], tl_y[0], -H - 1]) cube([tl_x[1] - tl_x[0], tl_y[1] - tl_y[0], H + 2]);
    }
module test_leds_bars()
    intersection() {
        union() { pinch_bar(leds - 2); pinch_bar(leds - 1); }
        translate([tl_x[0], tl_y[0], -H - 1]) cube([tl_x[1] - tl_x[0], tl_y[1] - tl_y[0], H + 2]);
    }

// One corner of the acrylic groove (front-left)
trc = [cx - acrylic_outer / 2 - recess_gap, cy - acrylic_outer / 2 - recess_gap];
module test_recess_body()
    intersection() {
        base_body();
        translate([trc[0] - 6, trc[1] - 6, -top_thick - recess_ring_h - 1]) cube([40, 40, top_thick + recess_ring_h + 2]);
    }

// Rear wall: both header mounts, slots, ledge
tr_x = [cx - hdr40_holes / 2 - 10, cx + hdr40_holes / 2 + 10];
tr_y = [ledge_y1 - 4, Y2 + 1];
module test_rear_body()
    intersection() {
        base_body();
        translate([tr_x[0], tr_y[0], -H - 1]) cube([tr_x[1] - tr_x[0], tr_y[1] - tr_y[0], H + 2]);
    }


// =====================================================================
//  SUPPORT ENFORCERS FOR THE RIBBON SLOTS
//  Printed upside down, each slot's roof is the wall above it. The enforcer
//  fills the slot and reaches enforcer_into mm into the roof so the slicer
//  applies it (it must overlap the overhang, not just touch it).
// =====================================================================
enforcer_into = 1.0;
module slot_enforcer(w, z)
    translate([cx - w / 2, Y2 - wall - 0.5, z[0] - enforcer_into])
        cube([w, wall + 1, z[1] - z[0] + enforcer_into]);
// Printed upside down, the groove floor is a 4 mm-wide bridge. This fills the
// groove and reaches enforcer_into mm into its floor.
module groove_enforcer()
    translate([0, 0, -recess_depth - enforcer_into]) linear_extrude(recess_depth + enforcer_into) difference() {
        translate([cx, cy]) square(acrylic_outer + 2 * recess_gap, center = true);
        translate([cx, cy]) square(acrylic_outer - 2 * acrylic_wall - 2 * recess_gap, center = true);
    }

module slot_enforcers() {
    slot_enforcer(ribbon34_w + slot_extra, slot34_z);
    slot_enforcer(ribbon40_w + slot_extra, slot40_z);
}


// =====================================================================
//  PRINT ORIENTATION HELPERS
// =====================================================================
module upside_down() mirror([0, 0, 1]) children();          // top surface goes on the bed
module bar_flat(j) translate([0, 0, -(rib_bot - bar_thick)]) pinch_bar(j);


// =====================================================================
//  OUTPUT
// =====================================================================
if (part == "base")          upside_down() base_body();
else if (part == "bar")      translate([0, -rib_y1(0), 0]) bar_flat(0);
else if (part == "back_bar") translate([0, -rib_y1(leds - 1), 0]) bar_flat(leds - 1);
else if (part == "clamp")    translate([0, 0, -(clamp_top - clamp_thick)]) ribbon_clamp();
else if (part == "cover")    mirror([0, 0, 1]) translate([0, 0, H - cover_thick]) cover();   // outside face up
else if (part == "test_leds") {
    upside_down() test_leds_body();
    // bars beside it, flat
    translate([0, tl_y[0] - tl_y[1] - 5, 0]) translate([0, 0, -(rib_bot - bar_thick)]) test_leds_bars();
}
else if (part == "enforcer") upside_down() slot_enforcers();
else if (part == "groove_enforcer") upside_down() groove_enforcer();
else if (part == "groove_enforcer_test") upside_down() intersection() {
    groove_enforcer();
    translate([trc[0] - 6, trc[1] - 6, -top_thick - recess_ring_h - 1]) cube([40, 40, top_thick + recess_ring_h + 2]);
}
else if (part == "test_recess") upside_down() test_recess_body();
else if (part == "test_rear") {
    upside_down() test_rear_body();
    translate([0, tr_y[0] - ledge_y1 - clamp_d - 5, -(clamp_top - clamp_thick)]) ribbon_clamp();
}
else {
    color("darkorange") base_body();
    color("seagreen") for (j = [0 : leds - 1]) pinch_bar(j);
    color("seagreen") ribbon_clamp();
    color("tan") cover();
}
