// =====================================================================
//  LED_Cube_Corner_Tower_V8.scad
//  Corner alignment towers for building the cube on LED_Cube_Layer_Template_V2
//
//  BUILD ORIENTATION: the cube is built upside down on the template
//  (bodies down, anodes up) and flipped onto the PCB at the end.
//
//  V7: the four separate feet are replaced by one TOWER BASE. The layer
//  template drops into it like the ejector, and the four tower pillars are
//  part of its side walls, so their position is set by the base itself.
//
//  PARTS
//    base   - 1: a tray that the layer template drops into, with a tower
//             pillar fused into each side wall at the four corner rows.
//    module - 7 per corner (28 total): one per layer above layer 1. Each is
//             a 20 mm pillar section with an arm ending in a cup that holds
//             that layer's corner LED. All 28 are identical (the right-hand
//             towers use the same part turned 180 degrees). Unchanged from V6.
//    base_test - a corner of the base only, to test the template fit first.
//    skeleton - 1: a removable square frame that drops onto the pegs on top
//             of the current layer's four modules. It ties the four towers
//             together at the top so they are square and parallel while you
//             tack the layer. Its rails run outside the cube, clear of the anodes.
//
//  HOW IT WORKS
//    1. Drop the template (with layer 1 in it) into the base.
//    2. Press a layer-2 module onto each base pillar (peg into socket).
//    3. Lower layer 2 so its four corner LED bodies drop into the cups.
//       Each collar rests on its cup rim: that sets the corner's X, Y and height.
//    4. Drop the skeleton onto the four module pegs. Tack a few joints
//       spread over the layer (corners and middle), then lift the skeleton off.
//    5. Solder the rest of the joints.
//    6. Press on the next modules and repeat from step 3 up to layer 8.
//    7. Pull the modules off, then lift the template out with the finger notches.
//
//  AXES: the same as the layer template.
//    The first cathode lead is at x = 0, y = 0. Rows are 20 mm apart in Y.
//    Z is up, and the template top is z = 0.
//
//  part = "module"     -> one module, ready to print (print 28)
//  part = "base"       -> the tower base, ready to print (flat on its floor, no supports)
//  part = "base_test"  -> front-left corner of the base, for a fit test
//  part = "skeleton"   -> the skeleton frame, ready to print (top face down, no supports)
//  part = "check"      -> everything in place, for checking
// =====================================================================

part = "check";


// ---------------------------------------------------------------------
//  1. CUBE AND TEMPLATE  (must match LED_Cube_Layer_Template_V2)
// ---------------------------------------------------------------------
leds          = 8;
pitch         = 20.0;      // LED spacing and layer spacing
lead_pitch    = 2.54;      // the body centre is lead_pitch / 2 from the cathode
led_width     = 5.02;
body_thick    = 2.0;
body_len      = 6.0;       // body below the collar
collar_thick  = 3.0;
collar_len    = 1.0;

plate_thick   = 3.0;       // template plate
rim_height    = 4.0;       // template rim underneath
plate_margin  = 8.0;
t_corner_r    = 3.0;       // template corner radius (corner_radius in the template)
pocket_gap    = 0.15;
tail_len      = 22.0;
tail_cover    = 4.0;


// ---------------------------------------------------------------------
//  2. MODULE
// ---------------------------------------------------------------------
cup_gap      = 0.15;       // gap around the LED body in the cup (same as the template)
arm_thick    = 3.0;        // arm and cup thickness. The cup is a through-hole:
                           // it grips the top of the body and the rest hangs below
cup_wall     = 1.5;
cup_lead_in  = 0.4;        // chamfer around the cup mouth

notch_w      = 1.2;        // notches for the anodes of the LED below
notch_from   = 1.9;        // the notch starts this far from the body centre (Y)

arm_w        = 5.0;
pillar       = 8.0;        // pillar diameter (round)
pillar_gap   = 0.6;        // pillar inner face to the template edge

peg_w        = 2.5;        // single oval (stadium) peg: width ...
peg_l        = 5.0;        // ... and length (along Y). The oval stops rotation
peg_h        = 4.0;
peg_chamfer  = 0.5;
socket_gap   = 0.15;       // socket = peg + socket_gap in each direction (friction fit)
socket_extra = 0.5;        // socket deeper than the peg


// ---------------------------------------------------------------------
//  3. BASE
// ---------------------------------------------------------------------
base_gap     = 0.25;       // gap between the template edge and the base wall
base_wall    = 3.0;        // side wall thickness
base_floor   = 2.5;        // floor under the template
wall_top     = 0.0;        // wall top height (0 = flush with the template top)
lead_in      = 1.0;        // 45-degree chamfer on the wall's top inner edge
foot_relief  = 0.5;        // 45-degree relief where wall meets floor (clears the
                           // template's elephant foot)
grip_radius  = 9.0;        // half-circle finger notch in the middle of each wall
boss_extra   = 2.5;        // pillar boss is this much wider (radius) than the pillar
boss_taper   = 2.5;        // boss tapers to the pillar over this height above the wall


// ---------------------------------------------------------------------
//  4. SKELETON
// ---------------------------------------------------------------------
sk_rail_w    = 10.0;       // rail width
sk_thick     = 7.0;        // frame thickness
sk_rail_out  = 12.0;       // front/back rails run this far outside the corner rows (Y),
                           // clear of the corner anodes (they stand at y = +2.2)
sk_gusset    = 8.0;        // triangular gusset in each inside corner (leg length)
sk_corner_r  = 6.0;        // outside corner radius
sk_sock_gap  = 0.30;       // socket = peg + this, total (module sockets use 0.15).
                           // A slip fit, so lifting the frame off does not pull the
                           // modules off their pegs; locates each tower to +/-0.15
sk_sock_lead = 0.6;        // 45-degree chamfer around each socket mouth

$fn = 40;


// =====================================================================
//  CALCULATED VALUES
// =====================================================================
body_x  = lead_pitch / 2;                       // body centre X, relative to its cathode
hole_x  = led_width    + 2 * pocket_gap;
recess_y = collar_thick + 2 * pocket_gap;

// Template outline (same formulas as the template)
tx1 = body_x - hole_x / 2 - plate_margin;
tx2 = (leds - 1) * pitch + body_x + hole_x / 2 + plate_margin;
ty1 = min(-recess_y / 2 - plate_margin, -tail_len - tail_cover);
ty2 = (leds - 1) * pitch + recess_y / 2 + plate_margin;
t_bottom = -(plate_thick + rim_height);         // table level
x_mid = (tx1 + tx2) / 2;                        // left/right mirror line

// Cup
cup_x = led_width  + 2 * cup_gap;
cup_y = body_thick + 2 * cup_gap;

// Layer heights: collar bottom of layer L (layer 1 is in the template)
function rim_z(L) = -collar_len + (L - 1) * pitch;
mod_drop = arm_thick;                           // module bottom is this far below the cup rim
function mod_bottom(L) = rim_z(L) - mod_drop;

// Pillar centre X, relative to the left-corner LED's body centre
pillar_dx = (tx1 - pillar_gap - pillar / 2) - body_x;

eps = 0.01;


// =====================================================================
//  MODULE  (local: origin at the LED body centre, z = 0 at the cup rim)
//  Left version. The right version is mirrored in X.
// =====================================================================
// Stadium (oval) outline, w wide in X and l long in Y
module stadium(w, l)
    hull() for (s = [-1, 1]) translate([0, s * (l - w) / 2]) circle(d = w);

// The peg: straight oval with a chamfered tip
module peg() {
    linear_extrude(peg_h - peg_chamfer) stadium(peg_w, peg_l);
    translate([0, 0, peg_h - peg_chamfer])
        hull() {
            linear_extrude(eps) stadium(peg_w, peg_l);
            translate([0, 0, peg_chamfer - eps])
                linear_extrude(eps) stadium(peg_w - 2 * peg_chamfer, peg_l - 2 * peg_chamfer);
        }
}

// The socket that the peg below presses into
module socket(z)
    translate([pillar_dx, 0, z])
        linear_extrude(peg_h + socket_extra) stadium(peg_w + socket_gap, peg_l + socket_gap);

module tower_module() {
    z0 = -mod_drop;
    difference() {
        union() {
            // Cup block
            translate([-cup_x / 2 - cup_wall, -cup_y / 2 - cup_wall, z0])
                cube([cup_x + 2 * cup_wall, cup_y + 2 * cup_wall, mod_drop]);
            // Arm from the pillar to the cup
            translate([pillar_dx, -arm_w / 2, z0])
                cube([-pillar_dx - cup_x / 2, arm_w, mod_drop]);
            // Pillar section, exactly one layer pitch tall
            translate([pillar_dx, 0, z0]) cylinder(d = pillar, h = pitch, $fn = 64);
            // Pegs on top, with a small chamfer
            translate([pillar_dx, 0, z0 + pitch - eps]) peg();
        }
        // Cup for the LED body: a through-hole; the collar rests on its rim
        translate([-cup_x / 2, -cup_y / 2, z0 - 1]) cube([cup_x, cup_y, mod_drop + 2]);
        // Lead-in chamfer around the cup mouth (top)
        hull() {
            translate([-cup_x / 2, -cup_y / 2, -cup_lead_in]) cube([cup_x, cup_y, eps]);
            translate([-cup_x / 2 - cup_lead_in, -cup_y / 2 - cup_lead_in, 0])
                cube([cup_x + 2 * cup_lead_in, cup_y + 2 * cup_lead_in, 1]);
        }
        // Notches: the anode of the LED below rises beside this body
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * body_x - notch_w / 2, sy > 0 ? notch_from : -notch_from - 10, z0 - 1])
                cube([notch_w, 10, mod_drop + 2]);
        // Sockets underneath
        socket(z0 - eps);
    }
}

// =====================================================================
//  TOWER BASE  (template coordinates)
// =====================================================================
// Rounded rectangle from corner (x1,y1) to (x2,y2)
module rounded_rect(x1, y1, x2, y2, r) {
    offset(r = r) offset(delta = -r)
        translate([x1, y1]) square([x2 - x1, y2 - y1]);
}

// The template outline, and the pocket it drops into (concentric rounded corners)
module template_2d() rounded_rect(tx1, ty1, tx2, ty2, t_corner_r);
module pocket_2d(grow = 0) offset(r = base_gap + grow) template_2d();
module outer_2d()          offset(r = base_gap + base_wall) template_2d();

// Pillar centres, template coordinates
function pillar_pos(right, front) = [
    right ? 2 * x_mid - (body_x + pillar_dx) : body_x + pillar_dx,
    front ? 0 : (leds - 1) * pitch ];
pillar_list = [for (r = [false, true], f = [true, false]) pillar_pos(r, f)];

// Boss around a pillar foot, outside the pocket
module boss_2d(p)
    difference() {
        hull() {
            translate(p) circle(r = pillar / 2 + boss_extra, $fn = 64);
            // run it into the wall
            translate([p[0] < x_mid ? tx1 - base_gap - eps : tx2 + base_gap - pillar,
                       p[1] - pillar / 2 - boss_extra])
                square([pillar, pillar + 2 * boss_extra]);
        }
        pocket_2d();
    }

module tower_base() {
    z_floor  = t_bottom - base_floor;
    wall_h   = wall_top - t_bottom;
    top_z    = mod_bottom(2);                         // meets the layer-2 module
    xm = x_mid;
    ym = (ty1 + ty2) / 2;
    o  = base_gap + base_wall;                         // wall outer face, from the template edge

    difference() {
        union() {
            // Floor
            translate([0, 0, z_floor]) linear_extrude(base_floor + eps) outer_2d();
            // Wall
            translate([0, 0, t_bottom]) linear_extrude(wall_h)
                difference() { outer_2d(); pocket_2d(); }
            for (p = pillar_list) {
                // Boss, up to the wall top, then a taper to the pillar
                translate([0, 0, z_floor]) linear_extrude(wall_top - z_floor) boss_2d(p);
                translate([p[0], p[1], wall_top - eps])
                    cylinder(r1 = pillar / 2 + boss_extra, r2 = pillar / 2,
                             h = boss_taper, $fn = 64);
                // Pillar from the floor up to the layer-2 module
                translate([p[0], p[1], z_floor])
                    cylinder(d = pillar, h = top_z - z_floor, $fn = 64);
                // Peg on top
                translate([p[0], p[1], top_z - eps]) peg();
            }
        }
        // Keep the taper cones out of the pocket
        translate([0, 0, t_bottom - eps]) linear_extrude(wall_h + boss_taper + 1) pocket_2d();
        // Lead-in chamfer on the top inner edge
        translate([0, 0, wall_top - lead_in])
            hull() {
                linear_extrude(eps) pocket_2d();
                translate([0, 0, lead_in]) linear_extrude(1) pocket_2d(lead_in);
            }
        // Relief at the bottom inner edge
        translate([0, 0, t_bottom - eps])
            hull() {
                linear_extrude(eps) pocket_2d(foot_relief);
                translate([0, 0, foot_relief]) linear_extrude(eps) pocket_2d();
            }
        // Half-circle finger notches, one in the middle of each wall.
        // They stop at the floor top, so the floor stays whole.
        intersection() {
            union() {
                for (y = [ty1 - o / 2, ty2 + o / 2])
                    translate([xm, y, wall_top]) rotate([90, 0, 0])
                        cylinder(r = grip_radius, h = o + 2, center = true);
                for (x = [tx1 - o / 2, tx2 + o / 2])
                    translate([x, ym, wall_top]) rotate([0, 90, 0])
                        cylinder(r = grip_radius, h = o + 2, center = true);
            }
            translate([tx1 - 50, ty1 - 50, t_bottom]) cube([tx2 - tx1 + 100, ty2 - ty1 + 100, 50]);
        }
    }
}


// =====================================================================
//  SKELETON  (template coordinates, placed on the layer-L modules)
// =====================================================================
function sk_z(L) = mod_bottom(L) + pitch;           // top face of the layer-L modules

module skeleton_2d() {
    xl = pillar_list[0][0];  xr = pillar_list[2][0];           // left / right pillar X
    yf = -sk_rail_out;       yb = (leds - 1) * pitch + sk_rail_out;   // rail centrelines
    h  = sk_rail_w / 2;
    difference() {
        rounded_rect(xl - h, yf - h, xr + h, yb + h, sk_corner_r);
        // Open middle, with a triangular gusset in each inside corner
        difference() {
            translate([xl + h, yf + h]) square([xr - xl - 2 * h, yb - yf - 2 * h]);
            for (cx = [xl + h, xr - h], cy = [yf + h, yb - h])
                translate([cx, cy])
                    polygon([[0, 0], [cx < x_mid ? sk_gusset : -sk_gusset, 0],
                             [0, cy < 0 ? sk_gusset : -sk_gusset]]);
        }
    }
}

// Built with its bottom face (the face that sits on the modules) at z = 0
module skeleton() {
    difference() {
        linear_extrude(sk_thick) skeleton_2d();
        for (p = pillar_list) translate([p[0], p[1], 0]) {
            // Socket for the module's peg
            translate([0, 0, -eps])
                linear_extrude(peg_h + socket_extra)
                    stadium(peg_w + sk_sock_gap, peg_l + sk_sock_gap);
            // Chamfer around the socket mouth
            hull() {
                translate([0, 0, -1])
                    linear_extrude(1 + eps)
                        stadium(peg_w + sk_sock_gap + 2 * sk_sock_lead,
                                peg_l + sk_sock_gap + 2 * sk_sock_lead);
                translate([0, 0, sk_sock_lead])
                    linear_extrude(eps) stadium(peg_w + sk_sock_gap, peg_l + sk_sock_gap);
            }
        }
    }
}

module skeleton_at(L) translate([0, 0, sk_z(L)]) skeleton();


// =====================================================================
//  PLACEMENT HELPERS  (template coordinates)
// =====================================================================
module module_at(right, front, L) {
    cx = right ? (leds - 1) * pitch : 0;
    cy = front ? 0 : (leds - 1) * pitch;
    translate([cx + body_x, cy, rim_z(L)])
        if (right) mirror([1, 0, 0]) tower_module(); else tower_module();
}

// =====================================================================
//  OUTPUT
// =====================================================================
if (part == "module")    translate([0, 0, mod_drop]) tower_module();
else if (part == "base") translate([0, 0, -(t_bottom - base_floor)]) tower_base();
else if (part == "base_test")
    translate([0, 0, -(t_bottom - base_floor)])
        intersection() {
            tower_base();
            translate([tx1 - 30, ty1 - 10, t_bottom - base_floor - 1]) cube([45, 45, 50]);
        }
else if (part == "skeleton")    // flipped: top face on the bed, sockets open upward
    translate([0, 0, sk_thick]) mirror([0, 0, 1]) skeleton();
else {
    // Base, modules for layers 2 and 3, and the skeleton on the layer-3 modules
    color("darkorange") tower_base();
    for (right = [false, true], front = [true, false])
        for (L = [2 : 3]) color("mediumseagreen") module_at(right, front, L);
    color("royalblue") skeleton_at(3);
}
