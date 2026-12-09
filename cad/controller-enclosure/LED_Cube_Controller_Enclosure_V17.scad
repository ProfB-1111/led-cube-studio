// =====================================================================
//  LED_Cube_Controller_Enclosure_V17.scad
//  Enclosure for the kit controller PCB. Same footprint and height as
//  LED_Cube_Base_V6; the cube base's feet sit in four pockets on top.
//
//  Orientation (matches the PCB convention):
//    front = PCB edge A, back = C, left = B, right = D.
//    Origin at the enclosure's front-left-bottom corner, x right, y back, z up.
//
//  V17: the TTL wires are now one 3 mm cable: a single groove in the clamp block
//       (0.4 mm squeeze) with three toothed ridges across it (0.8 mm squeeze at the
//       teeth), and a longer entry slot for the bend. Clamp cap unchanged (flat).
//  V16: power extender prints lying flat: its flange has no bottom side, so the
//       rod and flange share one flat face (the U-slot opens onto the bed).
//  V15: print outputs are flipped with rotate([180,0,0]) instead of mirror([0,0,1]).
//       A mirror makes the mirror image of the part: lettering read backwards and
//       every off-centre feature landed on the wrong side.
//  V14: closed the gap under the dock: the 45 deg sill cut through the 6 mm wall;
//       a sloped backing (parallel to the sill, 3 mm behind it) now closes it.
//  V13: dock length final (60 mm includes the Dupont housings); USB-A plug ~15 mm,
//       lip stays 14 mm. Print orientations set for every part.
//  V12: dock finger notch replaced by a 45 deg chamfer along the top edge of the
//       opening (mirrors the sill); the top surface is no longer cut.
//  V11: USB-TTL dock sized from measurements (module 60 x 17 x 9, magnet 10 x 5),
//       with a 2 mm raised lip at the USB-A end holding the magnet flush, so the
//       thinner USB-A plug rests on the magnet and the body sits deeper.
//  V10: J1 box placed from measurement: J1 is 69-79 mm from the PCB's left edge
//       (72-82 from the right), reaching 9 mm in from the back edge.
//  V9: support-free printing. Jaw is a 45 deg wedge (no ledge). Each insert
//      piece has ONE flat face (printed on the bed) and all channels, ridges,
//      grooves and screw recesses on the other face: the 34-pin and DC grip
//      moved into the mid piece's underside, the 40-pin grip into the jaw.
//  V8: the insert's top piece is now part of the body (a jaw hanging inside the
//      back wall). The mid piece screws UP INTO THE BODY (2 x M2.5x6), the
//      lower piece screws into the mid. No tongues, no shoulders needed.
//  V7: "TTL" lettering beside the dock; insert reworked: every piece prints
//      flat (recesses on the bed side, ridges on top, wave grip on both
//      ribbons and the DC cable), pieces screw together pairwise (4 x M2.5x6),
//      shoulders behind the back wall take any pull on the cables.
//  V6: wire clamp moved to the UNDERSIDE of the floor plate (beside the PCB),
//      so the plate prints upside down with the screw recesses facing up and
//      the clamp screws are reachable from below with only the cover off.
//  V5: round reset button (keyed inside the sleeve), PWR / RST lettering,
//      floor plate on 3 screws with broad half-oval tabs, cover posts
//      blended into the walls.
//  V4: wire pocket runs to the back wall (J1 boxed off); guide sleeves on both
//      switch extenders plus a cradle for the long power extender.
//  V3: PCB moved 15 mm toward the front: more room behind the DC jack for the
//      plug and its cable bend. Pocket and dock move with it.
//  V2: wire pocket made snag-free: plate screws moved outside the pocket walls,
//      standoff blended into the back wall, cover post moved out of the pocket,
//      rounded inner corners, flat dock back with tapered ends, funnelled exit.
//
//  Parts
//    body          one piece, printed upside down (top on the bed)
//    cover         inset bottom plate with feet (M2.5 x 12 into posts)
//    floor_plate   floor of the USB-TTL wire pocket, with the wire clamp
//    clamp_cap     cap for the wire clamp
//    insert_lower / insert_mid   (the upper jaw is part of the body)
//                  ribbon + DC-cable insert, slides up into the back wall
//    ext_power / ext_reset
//                  switch extenders
//    assembly / section_x / section_y / layout : renders for checking
//
//  Measured: USB-TTL module 60 x 17 x 9 mm, magnet 10 x 5 mm disc,
//  J1 69-79 mm from the PCB's left edge, 9 mm in from the back edge.
// =====================================================================

part = "assembly";

// ---------------------------------------------------------------------
//  1. OUTSIDE (from LED_Cube_Base_V6)
// ---------------------------------------------------------------------
S           = 225.02;     // square outline
H           = 40.0;       // overall height, cover included
wall        = 6.0;
corner_r    = 5.0;
top_thick   = 3.0;

cover_thick = 3.5;
cover_gap   = 0.2;
post_d      = 11.0;       // cover posts, same places as the base
post_in     = 11.0;
post_blend  = 4.0;        // posts blend into the wall(s) over this much extra length
head_d      = 5.6;        // M2.5 pan head counterbore
head_h      = 2.0;
foot_d      = 12.0;       // feet on this enclosure's own cover
foot_h      = 2.0;
foot_in     = 25.0;

// Pockets for the cube base's feet (base feet: 12 dia x 2, 25 mm in)
foot_pocket_d     = 12.8;
foot_pocket_depth = 2.5;
foot_boss_d       = 20.0;   // thickens the top under each pocket
foot_boss_h       = 3.0;

pilot    = 2.2;
clear    = 2.8;
pilot_12 = 11.0;
pilot_6  = 5.0;

// ---------------------------------------------------------------------
//  2. PCB
// ---------------------------------------------------------------------
pcb_w        = 151.0;     // left-right (along edge A)
pcb_d        = 150.0;     // front-back
pcb_t        = 1.9;       // measured 1.75-1.9
pcb_shift_y  = -15.0;     // + moves the PCB toward the back (V3: forward, room for the DC plug)
pcb_x0       = (S - pcb_w) / 2;
pcb_y0       = (S - pcb_d) / 2 + pcb_shift_y;
pcb_holes    = [[14.75, 14.75], [134.25, 14.75], [14.75, 135.25], [134.25, 135.25]];
tallest_part = 13.0;      // DC jack
above_gap    = tallest_part + 1.0;           // PCB top to the underside of the top
pcb_top_z    = H - top_thick - above_gap;     // 23.0
standoff_d   = 12.0;      // "beefy"
standoff_flare_d = 18.0;  // flares into the top
standoff_flare_h = 4.0;

// Switches (positions on the PCB, from the left edge B / front edge A)
pwr_x        = 118.0;     // power (latching), back edge: centre from PCB left edge
pwr_h        = 6.0;       // post centre above the PCB top
pwr_tip      = 8.0;       // post tip past the PCB edge, released
pwr_travel   = 4.0;       // full press (latches at 2)
rst_y        = 44.75;     // reset, right edge: centre from PCB front edge
rst_h        = 4.0;
rst_tip      = 6.0;
rst_travel   = 1.0;
post_w       = 3.5;       // both posts (power square, reset round)

// ---------------------------------------------------------------------
//  3. SWITCH EXTENDERS
// ---------------------------------------------------------------------
ext_w        = 6.0;       // square rod
ext_hole     = 6.4;       // guide hole in the wall
socket_w     = post_w + 0.15;  // U-slot, open downward: the post drops in as the PCB goes up
pwr_socket   = 4.0;       // how much of the post the extender covers
rst_socket   = 3.0;
pwr_proud    = 3.0;       // button face past the wall when released (latched: 1 mm, pressed: -1)
rst_proud    = 2.0;
flange       = 9.0;       // keeps the extender from falling out
flange_t     = 1.5;
flange_gap   = 0.4;       // flange to the sleeve end when released
sleeve_len   = 6.0;       // guide sleeve inside the wall (guide length = wall + sleeve)
sleeve_wall  = 2.0;
cradle_t     = 4.0;
key_w        = 1.2;       // anti-rotation key under the round reset rod (inside the sleeve only)
key_h        = 0.8;

// Lettering, engraved beside each button (reads from outside)
label_size   = 5.0;
label_depth  = 0.6;
label_gap    = 3.0;       // from the guide hole
label_font   = "Liberation Sans:style=Bold";       // mid-length cradle for the power extender, open at the bottom

// ---------------------------------------------------------------------
//  4. USB-TTL WIRE POCKET (above the PCB, from the photo)
// ---------------------------------------------------------------------
pocket_x2    = pcb_x0 + 90.0;     // PCB left edge to the pocket's right side
pocket_y1    = pcb_y0 + 60.0;     // just behind the U8-U12 column
pocket_y2    = S - wall;           // V4: all the way to the back wall
pocket_wall  = 2.0;
plate_gap    = 1.0;               // floor plate above the PCB top
plate_t      = 3.0;               // thick enough to counterbore pan heads
plate_z0     = pcb_top_z + plate_gap;
plate_z1     = plate_z0 + plate_t;
ear          = 5.0;           // screw centre outside the pocket wall
// (no ears along the front: the U7-U15 chips sit just in front of the pocket)
plate_screws = [[20, pocket_y1 - ear], [pocket_x2 + ear, pocket_y1 + 40]];   // tabs outside the walls
back_screws  = [[40, pocket_y2 - 5]];      // low bump blended into the back wall
tab_base     = 22.0;                       // half-oval tabs: length along the plate edge

// J1 (USB-TTL header) sits under the pocket now: boxed off so the stored coil
// can't reach it. Wires leave J1 backward and drop through the plate behind the PCB.
j1_pos       = [69, 79];      // measured: J1 from the PCB's left edge (72-82 mm from the right edge)
j1_depth     = 9;             // measured: J1 reaches this far in from the back edge
j1_box       = [[pcb_x0 + j1_pos[0] - 6, pocket_x2], [pcb_y0 + pcb_d - j1_depth - 6, pcb_y0 + pcb_d + 20]];   // x, y ranges (outer)
j1_drop      = [[pcb_x0 + j1_pos[0] - 4, pocket_x2 - 2], [pcb_y0 + pcb_d - j1_depth - 4, pcb_y0 + pcb_d + 18]]; // opening in the plate over J1 and behind it
bl_post      = [post_in, S - post_in];    // back-left cover post, inside the pocket corner
corner_fill  = 8.0;           // 45 deg fill in the pocket's inner corners
boss_d       = 6.5;

// Wire clamp UNDER the floor plate (front-left, in the strip beside the PCB),
// one 3 mm cable (V17). It runs forward under the plate, through the clamp,
// then curls up through the entry slot just in front of it into the pocket.
cable_d      = 3.0;
clamp_x      = [15, 35];          // block x range (PCB starts at x = 37)
clamp_y0     = pocket_y1 + 11.5;  // block starts here, runs toward the back
clamp_l      = 12;                // along y
clamp_h      = 6;                 // hangs this far below the plate
groove_x     = 25.0;              // centre of the cable groove
groove_w     = cable_d + 0.1;
groove_depth = cable_d - 0.4;     // 0.4 mm squeeze against the flat cap
tooth_h      = 0.4;               // teeth across the groove: 0.8 mm squeeze there
tooth_w      = 1.2;               // tooth base width (along the cable)
tooth_y      = [3, 6, 9];         // tooth positions along the block (0 .. clamp_l)
cap_t        = 3.0;
clamp_screw_x = [18.5, 31.5];
entry_slot   = [[20, 30], [pocket_y1 + 3.0, pocket_y1 + 11.0]];   // longer in V17: room for the 3 mm cable to bend up

// ---------------------------------------------------------------------
//  5. USB-TTL MODULE DOCK (left wall, outside)
// ---------------------------------------------------------------------
module_l     = 60;          // measured, USB-A tip to the end of the Dupont housings
module_w     = 17;          // measured (stands on edge in the dock)
module_t     = 9;           // measured
conn_allow   = 0;           // 60 mm already includes the Dupont housings
dock_len     = module_l + 2 + conn_allow;
dock_h       = module_w + 1.5;
dock_depth   = module_t + 1;
lip_h        = 2.0;         // raised floor under the USB-A plug (from the sketch)
lip_len      = 14.0;        // along the dock, from the USB-A end
dock_back    = 1.5;         // wall around the dock (top, bottom, ends)
dock_taper   = 8.0;         // bulge ends taper at 45 deg into the wall
dock_y1      = pocket_y1 + 23.5;   // moves with the pocket
dock_zc      = 24.0;
dock_sill    = 10.0;        // 45 deg sill under the opening (prints without supports)
magnet_d     = 10.0;        // measured
magnet_t     = 5.0;         // measured
magnet_y     = dock_y1 + 1 + lip_len / 2;   // centred in the lip, under the USB-A plug
exit_slot    = [10, 4];     // wire exit: length (y) x height (z), at the back end
top_skin     = 2.5;         // material kept under the top surface above the dock chamfer

// ---------------------------------------------------------------------
//  6. RIBBON + DC INSERT (back wall, centre)
// ---------------------------------------------------------------------
ix           = S / 2;       // ribbon centreline
ribbon34_w   = 43.0;
ribbon40_w   = 51.0;
ribbon_t     = 1.0;
// Grip (V9): each ribbon runs in a channel cut into ONE face, pressed against a
// flat face opposite; ridges across the channel bite into the ribbon.
chan_depth   = 0.9;         // 1.0 mm ribbon: 0.1 mm overall squeeze ...
ridge_w      = 1.0;
ridge_h      = 0.25;        // ... and 0.35 mm at each ridge
ridge34_y    = [-3, 4, 10]; // ridge positions from the inner face of the back wall (negative = inside the wall)
ridge40_y    = [-3, 1.5, 5.5];
dc_ridge_w   = 1.0;         // DC groove: ring ridges, 0.3 mm high
dc_ridge_h   = 0.3;
jaw_ext      = 4.0;         // body jaw: extra width each side of the insert
jaw_depth    = 7.5;         // jaw reaches this far in from the wall (V9: 45 deg wedge under the pocket plate)
jaw_top_gap  = 0.5;         // wedge top at the wall stays this far under the floor plate
dc_d         = 4.0;
dc_squeeze   = 0.6;
dc_x         = ix - 37;
ins_x1       = ix - 49.5;
ins_x2       = ix + 36.5;
ins_inner    = 14.0;        // depth inside the wall
ins_z        = [0, 7, 13];  // lower 0-7 (flat top), mid 7-13 (34-pin + DC under it, flat top), body jaw from 13 (40-pin channel)
// Pairwise screws, all M2.5 x 6, driven up from underneath:
//   A: lower -> mid (clamps the 34-pin + DC), heads in the lower piece
//   B: mid -> BODY JAW (clamps the 40-pin and mounts the insert), heads in deep counterbores in the mid piece
ins_screws_A = [[ix - 44, S - wall - 10.5], [ix + 31, S - wall - 10.5]];
ins_screws_B = [[ix - 31, S - wall - 3.5],  [ix + 31, S - wall - 3.5]];
cb_B_depth   = 3.5;         // leaves 2.5 mm under the head, ~3.5 mm thread in the body jaw
ins_gap      = 0.3;         // insert to notch, each side

$fn = 40;
eps = 0.01;

// =====================================================================
//  CALCULATED
// =====================================================================
function hole(i) = [pcb_x0 + pcb_holes[i][0], pcb_y0 + pcb_holes[i][1]];
posts = [[post_in, post_in], [S - post_in, post_in], [post_in, S - post_in], [S - post_in, S - post_in],
         [S / 2, post_in], [post_in, pocket_y1 - 15], [S - post_in, S / 2]];   // left post moved in front of the pocket
feet  = [[foot_in, foot_in], [S - foot_in, foot_in], [foot_in, S - foot_in], [S - foot_in, S - foot_in]];

pwr_cx = pcb_x0 + pwr_x;
pwr_cz = pcb_top_z + pwr_h;
pwr_y_in  = pcb_y0 + pcb_d + pwr_tip - pwr_socket;     // extender inner end
pwr_y_out = S + pwr_proud;
rst_cy = pcb_y0 + rst_y;
rst_cz = pcb_top_z + rst_h;
rst_x_in  = pcb_x0 + pcb_w + rst_tip - rst_socket;
rst_x_out = S + rst_proud;

dock_z1 = dock_zc - dock_h / 2;
dock_back_x = dock_depth - lip_h + magnet_t + 0.2 + 1.5;   // flat inner face of the dock bulge (magnet fits inside)
dock_z2 = dock_zc + dock_h / 2;
dock_y2 = dock_y1 + dock_len;
// sill surface: from (x = -1, z = dock_z1 - dock_sill) to (x = dock_depth, z = dock_z1)
function sill_z(x) = dock_z1 - dock_sill + (x + 1) * dock_sill / (dock_depth + 1);
sill_backing_t = 3.0;     // vertical thickness behind the sill
function sill_backing_pts() = let(
    xb = (dock_z1 - dock_back + sill_backing_t - (dock_z1 - dock_sill)) * (dock_depth + 1) / dock_sill - 1)   // where it meets the bulge
    [[wall - eps, sill_z(wall) - sill_backing_t], [xb, dock_z1 - dock_back], [wall - eps, dock_z1 - dock_back + 1]];

module rounded_rect(x1, y1, x2, y2, r)
    translate([x1 + r, y1 + r]) offset(r = r) square([x2 - x1 - 2 * r, y2 - y1 - 2 * r]);
module outline() rounded_rect(0, 0, S, S, corner_r);
module inside()  offset(delta = -wall) outline();
module pilot_up(x, y, z, depth) translate([x, y, z - eps]) cylinder(d = pilot, h = depth + eps);

// =====================================================================
//  BODY
// =====================================================================
module body() {
    difference() {
        union() {
            // shell
            difference() {
                linear_extrude(H) outline();
                translate([0, 0, -1]) linear_extrude(H - top_thick + 1) inside();
            }
            // cover posts
            for (p = posts) translate([0, 0, cover_thick]) linear_extrude(H - cover_thick - top_thick + eps) post_2d(p);
            // bosses under the foot pockets
            for (f = feet) translate([f[0], f[1], H - top_thick - foot_boss_h]) cylinder(d1 = foot_boss_d - 2 * foot_boss_h, d2 = foot_boss_d, h = foot_boss_h + eps);
            // PCB standoffs, hanging from the top
            for (i = [0 : 3]) translate([hole(i)[0], hole(i)[1], pcb_top_z]) {
                cylinder(d = standoff_d, h = above_gap + eps);
                translate([0, 0, above_gap - standoff_flare_h]) cylinder(d1 = standoff_d, d2 = standoff_flare_d, h = standoff_flare_h + eps);
            }
            // switch extender guides: sleeves inside the wall, cradle for the long power rod
            translate([pwr_cx - ext_hole / 2 - sleeve_wall, S - wall - sleeve_len, pwr_cz - ext_hole / 2 - sleeve_wall])
                cube([ext_hole + 2 * sleeve_wall, sleeve_len + eps, H - top_thick - pwr_cz + ext_hole / 2 + sleeve_wall]);
            translate([S - wall - sleeve_len, rst_cy - ext_hole / 2 - sleeve_wall, rst_cz - ext_hole / 2 - sleeve_wall])
                cube([sleeve_len + eps, ext_hole + 2 * sleeve_wall, H - top_thick - rst_cz + ext_hole / 2 + sleeve_wall]);
            translate([pwr_cx - ext_hole / 2 - sleeve_wall, (pwr_y_in + pwr_socket + S - wall - sleeve_len) / 2 - cradle_t / 2, pwr_cz - ext_hole / 2])
                cube([ext_hole + 2 * sleeve_wall, cradle_t, H - top_thick - pwr_cz + ext_hole / 2 + eps]);
            // insert jaw (top piece of the cable insert, part of the body)
            insert_jaw();
            // wire pocket walls and floor-plate bosses
            pocket_walls();
            // dock bulge (inside the left wall)
            hull() {     // runs up to the top, so there is no ledge to print over
                translate([wall - eps, dock_y1 - dock_back - dock_taper, dock_z1 - dock_back])
                    cube([eps, dock_len + 2 * dock_back + 2 * dock_taper, H - top_thick - dock_z1 + dock_back + eps]);
                translate([wall - eps, dock_y1 - dock_back, dock_z1 - dock_back])
                    cube([dock_back_x - wall + eps, dock_len + 2 * dock_back, H - top_thick - dock_z1 + dock_back + eps]);
            }
            // backing behind the 45 deg sill (V14): the sill runs deeper than the wall,
            // so this sloped block keeps it closed. Its underside is parallel to the sill.
            translate([0, dock_y1 - dock_back + dock_len + 2 * dock_back, 0]) rotate([90, 0, 0])
                linear_extrude(dock_len + 2 * dock_back) polygon(sill_backing_pts());
        }
        // foot pockets on top
        for (f = feet) translate([f[0], f[1], H - foot_pocket_depth]) cylinder(d = foot_pocket_d, h = foot_pocket_depth + 1);
        // switch extender guides
        translate([pwr_cx - ext_hole / 2, S - wall - sleeve_len - 1, pwr_cz - ext_hole / 2]) cube([ext_hole, wall + sleeve_len + 2, ext_hole]);
        translate([S - wall - sleeve_len - 1, rst_cy, rst_cz]) rotate([0, 90, 0]) cylinder(d = ext_hole, h = wall + sleeve_len + 2);
        translate([S - wall - sleeve_len - 1, rst_cy - (key_w + 0.4) / 2, rst_cz - ext_hole / 2 - key_h - 0.2])
            cube([sleeve_len + 1, key_w + 0.4, key_h + 0.4]);
        // lettering
        labels();
        // cradle slot, open at the bottom (the rod drops in during assembly)
        translate([pwr_cx - ext_hole / 2, (pwr_y_in + pwr_socket + S - wall - sleeve_len) / 2 - cradle_t / 2 - 1, pwr_cz - ext_hole / 2 - 1])
            cube([ext_hole, cradle_t + 2, ext_hole + 1]);
        // dock
        dock_cut();
        // ribbon insert notch, open at the bottom
        insert_notch();
        // pilots, driven from below
        for (p = posts) pilot_up(p[0], p[1], cover_thick, pilot_12);
        for (i = [0 : 3]) pilot_up(hole(i)[0], hole(i)[1], pcb_top_z, pilot_12);
        for (p = concat(plate_screws, back_screws)) pilot_up(p[0], p[1], plate_z1, pilot_6);
    }
}

// cover post blended into the nearest wall(s)
module post_2d(p) hull() {
    translate(p) circle(d = post_d);
    b = post_d / 2 + post_blend;
    if (p[0] < wall + post_d)     translate([wall - eps, p[1] - b]) square([eps, 2 * b]);
    if (p[0] > S - wall - post_d) translate([S - wall, p[1] - b]) square([eps, 2 * b]);
    if (p[1] < wall + post_d)     translate([p[0] - b, wall - eps]) square([2 * b, eps]);
    if (p[1] > S - wall - post_d) translate([p[0] - b, S - wall]) square([2 * b, eps]);
}
// half-oval tab footprint: circle at the screw, broad base along the pocket edge
module tab_2d(p, d) hull() {
    translate(p) circle(d = d);
    if (p[0] > pocket_x2)      translate([pocket_x2 - 2, p[1] - tab_base / 2]) square([2, tab_base]);
    else if (p[1] < pocket_y1) translate([p[0] - tab_base / 2, pocket_y1]) square([tab_base, 2]);
    else                       translate([p[0] - tab_base / 2, pocket_y2 - 2]) square([tab_base, 2]);
}

module pocket_walls() {
    zb = plate_z1;
    h  = H - top_thick - zb + eps;
    translate([wall - eps, pocket_y1, zb]) cube([pocket_x2 - wall, pocket_wall, h]);                      // front
    translate([pocket_x2 - pocket_wall, pocket_y1, zb]) cube([pocket_wall, pocket_y2 - pocket_y1 + eps, h]); // right, to the back wall
    // screw bosses outside the walls, joined to them
    for (p = plate_screws) translate([0, 0, zb]) linear_extrude(h) tab_2d(p, boss_d + 1);
    // back-wall bosses: low rounded bumps blended into the wall
    for (p = back_screws) translate([0, 0, zb]) linear_extrude(h) tab_2d(p, boss_d);
    // J1 box: walls on the pocket side, 45 deg corners
    translate([0, 0, zb]) linear_extrude(h) difference() {
        j1_box_2d(0);
        j1_box_2d(-pocket_wall);
    }
    // 45 deg fills in the inner corners, so the coil slides round them
    for (c = [[dock_back_x, pocket_y1 + pocket_wall, 1, 1], [pocket_x2 - pocket_wall, pocket_y1 + pocket_wall, -1, 1]])
        translate([c[0], c[1], zb]) linear_extrude(h)
            polygon([[0, 0], [c[2] * corner_fill, 0], [0, c[3] * corner_fill]]);
    // back-left corner: the cover post blended into both walls
    translate([0, 0, zb]) linear_extrude(h) hull() {
        translate(bl_post) circle(d = post_d);
        translate([wall - eps, pocket_y2 - post_d - 8]) square([eps, post_d + 8]);
        translate([wall, pocket_y2 - eps]) square([post_d + 8, eps]);
    }
}
module j1_box_2d(d) offset(delta = d) polygon([
    [j1_box[0][0] + 6, j1_box[1][0]], [j1_box[0][1], j1_box[1][0]], [j1_box[0][1], j1_box[1][1] + 5],
    [j1_box[0][0] + 6, j1_box[1][1] + 5], [j1_box[0][0], j1_box[1][1] - 1], [j1_box[0][0], j1_box[1][0] + 6]]);
module standoff_blend_2d() translate([hole(2)[0], hole(2)[1]]) circle(d = standoff_d);

module labels() {
    // TTL: left wall, behind the dock (to its left as seen from the left side)
    translate([label_depth, dock_y2 + label_gap, dock_zc]) rotate([90, 0, -90])
        linear_extrude(label_depth + 1) text("TTL", size = label_size, font = label_font, halign = "right", valign = "center");
    // PWR: back wall, to the left of the button as seen from behind
    translate([pwr_cx + ext_hole / 2 + label_gap, S - label_depth, pwr_cz]) rotate([90, 0, 180])
        linear_extrude(label_depth + 1) text("PWR", size = label_size, font = label_font, halign = "right", valign = "center");
    // RST: right wall, to the left of the button as seen from the right
    translate([S - label_depth, rst_cy - ext_hole / 2 - label_gap, rst_cz]) rotate([90, 0, 90])
        linear_extrude(label_depth + 1) text("RST", size = label_size, font = label_font, halign = "right", valign = "center");
}

module dock_cut() {
    // pocket for the module, with a 45 degree sill below the opening
    difference() {
        hull() {
            translate([-1, dock_y1, dock_z1]) cube([dock_depth + 1, dock_len, dock_h]);
            translate([-1, dock_y1, dock_z1 - dock_sill]) cube([1 + eps, dock_len, dock_h + dock_sill]);   // 45 deg sill below
        }
        // (lip is cut back in below; chamfer above is added after the difference)
        // raised lip at the USB-A (front) end
        translate([dock_depth - lip_h, dock_y1 - 1, dock_z1 - dock_sill - 1]) cube([lip_h + 1, lip_len + 1, dock_h + dock_sill + 2]);
    }
    // 45 deg chamfer along the top edge of the opening (finger access), stops top_skin under the top surface
    chamfer = H - top_skin - dock_z2;
    hull() {
        translate([-1, dock_y1, dock_z2 - eps]) cube([chamfer + 1, dock_len, eps]);
        translate([-1, dock_y1, dock_z2 - eps]) cube([1 + eps, dock_len, chamfer + eps]);
    }
    // wire exit from the pocket into the dock (back end)
    exit_y = dock_y2 - 3 - exit_slot[0] / 2;
    exit_z = dock_z2 - 1 - exit_slot[1] / 2;
    hull() {      // slot at the dock, funnel opening toward the pocket
        for (dy = [-1, 1]) translate([dock_depth - 1, exit_y + dy * (exit_slot[0] - exit_slot[1]) / 2, exit_z])
            rotate([0, 90, 0]) cylinder(d = exit_slot[1], h = 1.5);
        for (dy = [-1, 1]) translate([dock_back_x - 0.5, exit_y + dy * (exit_slot[0] - exit_slot[1]) / 2 + dy * 2, exit_z])
            rotate([0, 90, 0]) cylinder(d = exit_slot[1] + 3, h = 1);
    }
    // magnet seat, glued in from the dock side
    translate([dock_depth - lip_h - eps, magnet_y, dock_zc]) rotate([0, 90, 0]) cylinder(d = magnet_d + 0.2, h = magnet_t + 0.2);
}

module insert_notch() {
    // opening in the back wall for the lower + mid pieces, up to the jaw face
    translate([ins_x1 - ins_gap, S - wall - 1, -1]) cube([ins_x2 - ins_x1 + 2 * ins_gap, wall + 2, ins_z[2] + 1]);
    // 40-pin channel in the jaw face (through the wall to the outside), with ridges
    difference() {
        translate([ix - (ribbon40_w + 1) / 2, S - wall - jaw_depth - 1, ins_z[2] - 1]) cube([ribbon40_w + 1, jaw_depth + wall + 2, chan_depth + 1]);
        for (ry = ridge40_y) translate([ix - (ribbon40_w + 1) / 2 - 1, S - wall - ry - ridge_w / 2, ins_z[2] + chan_depth - ridge_h]) cube([ribbon40_w + 3, ridge_w, ridge_h + 1]);
    }
    for (p = ins_screws_B) pilot_up(p[0], p[1], ins_z[2], 4);
}
// jaw: hangs inside the back wall. Its upper face is a 45 deg slope (prints
// without supports, upside down) that stays under the pocket floor plate.
module insert_jaw() {
    zt = plate_z0 - jaw_top_gap;              // top at the wall
    translate([ins_x1 - jaw_ext, 0, 0]) rotate([90, 0, 90]) linear_extrude(ins_x2 - ins_x1 + 2 * jaw_ext)
        polygon([[S - wall + eps, ins_z[2]], [S - wall + eps, zt], [S - wall - jaw_depth, zt - jaw_depth], [S - wall - jaw_depth, ins_z[2]]]);
}

// =====================================================================
//  COVER
// =====================================================================
module cover() {
    difference() {
        union() {
            linear_extrude(cover_thick) offset(delta = -cover_gap) inside();
            for (f = feet) translate([f[0], f[1], -foot_h]) cylinder(d = foot_d, h = foot_h + eps);
        }
        for (p = posts) {
            translate([p[0], p[1], -1]) cylinder(d = clear, h = cover_thick + 2);
            translate([p[0], p[1], -foot_h - 1]) cylinder(d = head_d, h = head_h + foot_h + 1);
        }
    }
}

// =====================================================================
//  WIRE POCKET FLOOR PLATE + CLAMP
// =====================================================================
module floor_plate() {
    difference() {
        union() {
            translate([0, 0, plate_z0]) linear_extrude(plate_t) plate_outline();
            // clamp block, hanging under the plate
            translate([clamp_x[0], clamp_y0, plate_z0 - clamp_h]) cube([clamp_x[1] - clamp_x[0], clamp_l, clamp_h + eps]);
        }
        for (p = concat(plate_screws, back_screws)) {
            translate([p[0], p[1], plate_z0 - 1]) cylinder(d = clear, h = plate_t + 2);
            translate([p[0], p[1], plate_z0 - 1]) cylinder(d = head_d, h = head_h + 1);
        }
        // the blended standoff passes through
        translate([0, 0, plate_z0 - 1]) linear_extrude(plate_t + 2) offset(delta = 0.4) standoff_blend_2d();
        // wire entry slot, wire grooves, clamp screw pilots
        translate([entry_slot[0][0], entry_slot[1][0], plate_z0 - 1]) cube([entry_slot[0][1] - entry_slot[0][0], entry_slot[1][1] - entry_slot[1][0], plate_t + 2]);
        // cable groove, open toward the cap
        translate([groove_x - groove_w / 2, clamp_y0 - 1, plate_z0 - clamp_h - 1]) cube([groove_w, clamp_l + 2, groove_depth + 1]);
        for (cxs = clamp_screw_x) pilot_up(cxs, clamp_y0 + clamp_l / 2, plate_z0 - clamp_h, pilot_6);
    }
    // grip teeth across the groove floor (triangular, so they bite without cutting)
    for (ry = tooth_y)
        translate([groove_x - groove_w / 2, clamp_y0 + ry, plate_z0 - clamp_h + groove_depth])
            rotate([90, 0, 90]) linear_extrude(groove_w)
                polygon([[-tooth_w / 2, eps], [tooth_w / 2, eps], [0, -tooth_h]]);
}
module plate_outline() {
    difference() {
        union() {
            translate([wall + 0.3, pocket_y1]) square([pocket_x2 - wall - 0.3, pocket_y2 - pocket_y1 - 0.3]);
            for (p = plate_screws) tab_2d(p, boss_d + 3);     // half-oval tabs under the bosses
        }
        // J1 drop-through and the back-left post
        translate([j1_drop[0][0], j1_drop[1][0]]) square([j1_drop[0][1] - j1_drop[0][0], j1_drop[1][1] - j1_drop[1][0]]);
        offset(delta = 0.4) post_2d(bl_post);
        // along the dock bulge (with its tapered ends)
        hull() {
            translate([wall, dock_y1 - dock_back - dock_taper - 0.3]) square([eps, dock_len + 2 * dock_back + 2 * dock_taper + 0.6]);
            translate([wall, dock_y1 - dock_back - 0.3]) square([dock_back_x - wall + 0.3, dock_len + 2 * dock_back + 0.6]);
        }
    }
}
module clamp_cap() {        // screwed up into the block from below
    z = plate_z0 - clamp_h - cap_t;
    difference() {
        translate([clamp_x[0], clamp_y0, z]) cube([clamp_x[1] - clamp_x[0], clamp_l, cap_t]);
        for (cxs = clamp_screw_x) {
            translate([cxs, clamp_y0 + clamp_l / 2, z - 1]) cylinder(d = clear, h = cap_t + 2);
            translate([cxs, clamp_y0 + clamp_l / 2, z - 1]) cylinder(d = head_d, h = 1.8 + 1);
        }
    }
}

// =====================================================================
//  RIBBON + DC INSERT
// =====================================================================
// Each piece prints with its FLAT face on the bed (part outputs are flipped):
//   lower: flat top (bed), counterbores + step underneath face up
//   mid:   flat top (bed), 34-pin channel, DC groove, B counterbores, A pilots underneath face up
module insert_piece(n) {        // n = 0 lower, 1 mid
    z0 = ins_z[n];  z1 = ins_z[n + 1];
    zi = n == 0 ? cover_thick + 0.1 : z0;     // inner part of the lower piece sits on the cover
    yin = S - wall;                           // inner face of the back wall
    difference() {
        union() {
            translate([ins_x1, yin, z0]) cube([ins_x2 - ins_x1, wall, z1 - z0]);     // fills the wall opening
            translate([ins_x1, yin - ins_inner, zi]) cube([ins_x2 - ins_x1, ins_inner + eps, z1 - zi]);
        }
        if (n == 1) {
            // 34-pin channel in the underside, with ridges
            difference() {
                translate([ix - (ribbon34_w + 1) / 2, yin - ins_inner - 1, z0 - 1]) cube([ribbon34_w + 1, ins_inner + wall + 2, chan_depth + 1]);
                for (ry = ridge34_y) translate([ix - (ribbon34_w + 1) / 2 - 1, yin - ry - ridge_w / 2, z0 + chan_depth - ridge_h]) cube([ribbon34_w + 3, ridge_w, ridge_h + 1]);
            }
            // DC groove in the underside (U-shaped, round top), with ring ridges
            difference() {
                dc_groove(dc_d - dc_squeeze);
                for (ry = ridge34_y) intersection() {
                    translate([dc_x - 5, yin - ry - dc_ridge_w / 2, z0 - 1]) cube([10, dc_ridge_w, 10]);
                    difference() { dc_groove(dc_d - dc_squeeze); dc_groove(dc_d - dc_squeeze - 2 * dc_ridge_h); }
                }
            }
        }
        // screws
        for (p = ins_screws_A) {
            if (n == 0) { translate([p[0], p[1], zi - 1]) cylinder(d = head_d, h = 1.8 + 1);
                          translate([p[0], p[1], zi - 1]) cylinder(d = clear, h = z1 - zi + 2); }
            if (n == 1) pilot_up(p[0], p[1], z0, 5);
        }
        for (p = ins_screws_B) if (n == 1) {
            translate([p[0], p[1], z0 - 1]) cylinder(d = head_d, h = cb_B_depth + 1);
            translate([p[0], p[1], z0 - 1]) cylinder(d = clear, h = z1 - z0 + 2);
        }
    }
}
// U-shaped groove up from the mid piece's underside: flat sides, round top
module dc_groove(d) {
    y0 = S - wall - ins_inner - 1;  l = ins_inner + wall + 2;
    hull() {
        translate([dc_x, y0, ins_z[1] + d / 2]) rotate([-90, 0, 0]) cylinder(d = d, h = l);
        translate([dc_x - d / 2, y0, ins_z[1] - 1]) cube([d, l, 1]);
    }
}

// =====================================================================
//  SWITCH EXTENDERS (in place)
// =====================================================================
module ext_power() {
    difference() {
        union() {
            translate([pwr_cx - ext_w / 2, pwr_y_in, pwr_cz - ext_w / 2]) cube([ext_w, pwr_y_out - pwr_y_in, ext_w]);
            // flange on three sides only: flush with the bottom of the rod, so the part lies flat (V16)
            translate([pwr_cx - flange / 2, S - wall - sleeve_len - flange_gap - flange_t, pwr_cz - ext_w / 2])
                cube([flange, flange_t, flange / 2 + ext_w / 2]);
        }
        translate([pwr_cx - socket_w / 2, pwr_y_in - 1, pwr_cz - ext_w]) cube([socket_w, pwr_socket + 1, ext_w + socket_w / 2 + 0.1]);
    }
}
module ext_reset() {
    difference() {
        union() {
            translate([rst_x_in, rst_cy, rst_cz]) rotate([0, 90, 0]) cylinder(d = ext_w, h = rst_x_out - rst_x_in);
            translate([S - wall - sleeve_len - flange_gap - flange_t, rst_cy, rst_cz]) rotate([0, 90, 0]) cylinder(d = flange, h = flange_t);
            // key: rides in the sleeve's keyway, stops short of the wall so the button looks round outside
            translate([S - wall - sleeve_len - flange_gap, rst_cy - key_w / 2, rst_cz - ext_w / 2 - key_h])
                cube([sleeve_len + flange_gap - 0.5, key_w, key_h + 0.5]);
        }
        translate([rst_x_in - 1, rst_cy - socket_w / 2, rst_cz - ext_w]) cube([rst_socket + 1, socket_w, ext_w + socket_w / 2 + 0.1]);
    }
}

// =====================================================================
//  REFERENCE GEOMETRY (not printed)
// =====================================================================
module pcb_dummy() {
    color("darkgreen") translate([pcb_x0, pcb_y0, pcb_top_z - pcb_t]) cube([pcb_w, pcb_d, pcb_t]);
    color("silver") translate([pcb_x0 + pwr_x - 4, pcb_y0 + pcb_d - 8, pcb_top_z]) cube([8, 8, 9]);
    color("red") translate([pwr_cx - post_w / 2, pcb_y0 + pcb_d, pwr_cz - post_w / 2]) cube([post_w, pwr_tip, post_w]);
    color("silver") translate([pcb_x0 + pcb_w - 6, rst_cy - 3.75, pcb_top_z]) cube([6, 7.5, 7]);
    color("black") translate([pcb_x0 + pcb_w, rst_cy, rst_cz]) rotate([0, 90, 0]) cylinder(d = post_w, h = rst_tip);
    color("dimgray") translate([pcb_x0 + 92, pcb_y0 + pcb_d - 10, pcb_top_z]) cube([9, 13.3, 13]);       // DC jack
    color("gold") translate([pcb_x0 + j1_pos[0], pcb_y0 + pcb_d - j1_depth, pcb_top_z]) cube([j1_pos[1] - j1_pos[0], j1_depth + 2, 2.5]);   // J1
    color("black") translate([pcb_x0 + 40, pcb_y0 + 15, pcb_top_z]) cube([52, 15, 9]);               // STC
    color([0.6, 0.6, 0.6, 0.6]) translate([pcb_x0 + 5, pcb_y0 + 5, cover_thick + 0.5]) cube([pcb_w - 10, pcb_d - 10, pcb_top_z - pcb_t - cover_thick - 0.5]); // wire nest
}
module module_dummy() {
    color("silver")    translate([dock_depth - lip_h - 4.5, dock_y1 + 1, dock_zc - 6]) cube([4.5, lip_len, 12]);                 // USB-A plug on the magnet
    color("royalblue") translate([dock_depth - module_t, dock_y1 + 1 + lip_len, dock_zc - module_w / 2]) cube([module_t, module_l - lip_len - 13, module_w]);
    color("black")     translate([dock_depth - 5, dock_y1 + 1 + module_l - 13, dock_zc - 4]) cube([3, 13, 8]);                  // Dupont housings (within the 60 mm)
}
module ribbons() {
    color("lightgray") translate([ix - ribbon34_w / 2, S - wall - 40, ins_z[1]]) cube([ribbon34_w, 60, chan_depth]);
    color("silver")    translate([ix - ribbon40_w / 2, S - wall - 40, ins_z[2]]) cube([ribbon40_w, 60, chan_depth]);
    color("black")     translate([dc_x, S - wall - 40, ins_z[1] + (dc_d - dc_squeeze) / 2]) rotate([-90, 0, 0]) cylinder(d = dc_d - dc_squeeze, h = 60);
}
module inserts() for (n = [0 : 1]) color(["peru", "sandybrown"][n]) insert_piece(n);

module assembly(ghost = false) {
    if (ghost) %body(); else color("lightsteelblue") body();
    color("slategray") cover();
    color("khaki") floor_plate();
    color("orange") clamp_cap();
    inserts();
    color("tomato") ext_power();
    color("tomato") ext_reset();
    pcb_dummy();
    module_dummy();
    ribbons();
}

// =====================================================================
//  OUTPUT
// =====================================================================
// flip(z): turn a part over about the x axis (a real rotation, not a mirror) so that
// height z lands on the bed; y stays within 0..S
module flip(z) translate([0, S, 0]) rotate([180, 0, 0]) translate([0, 0, -z]) children();
if (part == "assembly")        assembly();
else if (part == "body")       flip(H) body();                      // top on the bed
else if (part == "cover")      flip(cover_thick) cover();           // flat top on the bed, feet up
else if (part == "floor_plate") flip(plate_z1) floor_plate();       // upside down: recesses + clamp up
else if (part == "clamp_cap")  flip(plate_z0 - clamp_h) clamp_cap();  // recesses up
else if (part == "insert_lower") flip(ins_z[1]) insert_piece(0);    // flat top on the bed
else if (part == "insert_mid")   flip(ins_z[2]) insert_piece(1);    // flat top on the bed
else if (part == "ext_power")  translate([-pwr_cx, -pwr_y_in, -(pwr_cz - ext_w / 2)]) ext_power();   // lying flat, U-slot down (V16)
else if (part == "ext_reset")  translate([0, -rst_cy, rst_x_out]) rotate([0, 90, 0]) ext_reset();   // button face on the bed
else if (part == "section_x")  intersection() { assembly(); translate([-10, -10, -10]) cube([S + 20, (pocket_y1 + pocket_y2) / 2 + 10, H + 20]); }
else if (part == "section_y")  intersection() { assembly(); translate([-10, -10, -10]) cube([pwr_cx + 10, S + 20, H + 20]); }
else if (part == "cutaway")    difference() { assembly(); translate([-10, -10, pcb_top_z + 6]) cube([S + 20, S + 20, H]); }
else if (part == "inside")     difference() { assembly(); translate([-10, -10, H - top_thick - 0.01]) cube([S + 20, S + 20, 20]); }
