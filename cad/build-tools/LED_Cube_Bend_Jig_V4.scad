// =====================================================================
//  LED_Cube_Bend_Jig_V4.scad
//  Cathode bending + trimming jig for the 8x8x8 LED cube
//
//  HOW IT WORKS
//    1. Lay the LED on its side in the pocket: cathode on top, anode below
//       it in the groove. Push it forward until the collar touches the
//       pocket's front wall.
//    2. Hold the LED body down with your thumb.
//    3. Sweep the cathode sideways around the rounded corner of the bend
//       block until it stops against the block's side face.
//    4. Flush-cut the cathode along the bottom edge of the plate.
//
//  AXES (looking down on the jig)
//    X = along the leads (the leads point toward +X)
//    Y = across the jig (the cathode bends toward -Y)
//    Z = up. The top surface of the plate is z = 0.
//    The front face of the LED collar sits at x = 0.
// =====================================================================


// ---------------------------------------------------------------------
//  1. LED DIMENSIONS  (measured LED with collar)
// ---------------------------------------------------------------------
//  Side view of the LED:
//
//          |<2>|
//          +---+  ---
//          |   |   |
//          |   |   6   body
//          |   |   |
//        +-------+ ---
//        |       | 1   collar (at the lead end)
//        +-------+ ---
//        |<--3-->|
//         |    |
//        leads

body_thick    = 2.0;    // body thickness (side view)
body_len      = 6.0;    // body length, collar to tip
collar_thick  = 3.0;    // collar thickness (side view)
collar_len    = 1.0;    // collar length
led_width     = 5.02;   // width across the leads (front view). MEASURE: collar may differ

lead_size     = 0.5;    // square lead
lead_root     = 0.6;    // lead size right at the body (datasheet)
lead_pitch    = 2.54;   // centre-to-centre of the two leads


// ---------------------------------------------------------------------
//  2. BEND AND TRIM SETTINGS
// ---------------------------------------------------------------------
bend_distance = 2.0;    // collar face to start of the bend
bend_radius   = 0.5;    // inside radius of the bend
bend_angle    = 92;     // degrees. Over 90 to allow for springback
trim_length   = 22.0;   // centre of the straight lead segment to the cut edge


// ---------------------------------------------------------------------
//  3. CLEARANCES  (tune these after a test print)
// ---------------------------------------------------------------------
pocket_gap    = 0.15;   // gap on each side of the body and collar
pocket_extra  = 0.5;    // extra pocket length behind the LED tip
floor_drop    = 0.10;   // floors sit this much lower, so the cathode
                        // (resting on the plate) sets the LED height
anode_gap     = 0.20;   // anode groove = lead_root + anode_gap wide
cathode_gap   = 0.05;   // gap between cathode and bend block


// ---------------------------------------------------------------------
//  4. JIG BODY SIZES
// ---------------------------------------------------------------------
plate_thick   = 5.0;
plate_margin  = 2.0;    // plate border around the pocket walls
plate_runout  = 24;     // plate length past the bend (for the anode groove)
corner_radius = 2.0;

block_height  = 2.0;    // bend block height above the plate

wall_thick    = 2.0;    // raised walls beside the LED body
wall_height   = 1.0;    // keep below the body top so your thumb reaches it

notch_len     = 2.5;    // finger/tweezer notch through the walls
notch_depth   = 2.0;    // notch depth below the plate surface

mirror_jig    = false;  // true = cathode bends toward +Y instead

$fn = 64;               // smoothness of curves


// =====================================================================
//  CALCULATED VALUES  (no need to edit below here)
// =====================================================================

// --- Heights of the LED in the jig ---
// The cathode rests on the plate. The anode sits one lead pitch below it.
// The LED is centred between the two leads.
cathode_z   = lead_size / 2;
anode_z     = cathode_z - lead_pitch;
led_mid_z   = cathode_z - lead_pitch / 2;
led_bottom  = led_mid_z - led_width / 2;      // lowest point of the LED

// --- Pocket ---
pocket_floor  = led_bottom - floor_drop;
pocket_back   = -(collar_len + body_len + pocket_extra);
body_slot_w   = body_thick   + 2 * pocket_gap;
collar_slot_w = collar_thick + 2 * pocket_gap;
collar_slot_x = -(collar_len + pocket_gap);   // where the wider collar slot starts

// --- Anode groove ---
anode_groove_w     = lead_root + anode_gap;
anode_groove_floor = anode_z - lead_root / 2 - floor_drop;

// --- Bend block ---
block_top = -(lead_root / 2 + cathode_gap);   // Y of the face the cathode rests against

// --- Plate outline ---
plate_x1 = pocket_back - plate_margin;
plate_x2 = bend_distance + plate_runout;
plate_y1 = -trim_length;                      // bottom edge = trim line
plate_y2 = collar_slot_w / 2 + wall_thick + plate_margin;

eps = 0.01;   // tiny overlap so cuts go cleanly through faces


// =====================================================================
//  PARTS
// =====================================================================

// Flat base plate with rounded corners
module plate() {
    translate([0, 0, -plate_thick])
        linear_extrude(plate_thick)
            rounded_rect(plate_x1, plate_y1, plate_x2, plate_y2, corner_radius);
}

// Raised bend block.
// Its top face guides the cathode. Its rounded corner forms the bend.
// Its right-hand face is the stop, tilted to bend_angle.
module bend_block() {
    corner  = [bend_distance, block_top - bend_radius];   // centre of the rounded corner
    face_in = [ sin(bend_angle),  cos(bend_angle)];       // points out of the stop face
    face_dn = [ cos(bend_angle), -sin(bend_angle)];       // runs along the stop face
    touch   = corner + bend_radius * face_in;             // where the lead meets the stop face
    big     = 200;

    linear_extrude(block_height)
    intersection() {
        // Keep the block inside the plate outline
        rounded_rect(plate_x1, plate_y1, plate_x2, plate_y2, corner_radius);

        // Shrink-then-grow rounds every corner to bend_radius
        offset(r = bend_radius) offset(delta = -bend_radius)
        intersection() {
            // Everything below the cathode line, starting at the collar face
            translate([0, plate_y1 - 5])
                square([big, block_top - plate_y1 + 5]);
            // Everything on the near side of the tilted stop face
            polygon([ touch + big * face_dn,
                      touch - big * face_dn,
                      touch - big * face_dn - big * face_in,
                      touch + big * face_dn - big * face_in ]);
        }
    }
}

// Two raised walls along the sides of the body pocket
module side_walls() {
    y = collar_slot_w / 2;
    len = -pocket_back;
    linear_extrude(wall_height) {
        translate([pocket_back,  y])              square([len, wall_thick]);
        translate([pocket_back, -y - wall_thick]) square([len + eps, wall_thick]);
    }
}

// Pocket for the LED body plus a wider slot for the collar
module led_pocket() {
    height = -pocket_floor + wall_height + 1;    // cut all the way up through the walls
    // Body section (narrow)
    translate([pocket_back, -body_slot_w / 2, pocket_floor])
        cube([-pocket_back + eps, body_slot_w, height]);
    // Collar section (wide), right against the front wall
    translate([collar_slot_x, -collar_slot_w / 2, pocket_floor])
        cube([-collar_slot_x, collar_slot_w, height]);
}

// Groove for the anode, from the pocket to the end of the plate
module anode_groove() {
    translate([pocket_back, -anode_groove_w / 2, anode_groove_floor])
        cube([plate_x2 - pocket_back + 1, anode_groove_w, -anode_groove_floor + eps]);
}

// Notch through both walls so you can grip the LED
module grip_notch() {
    half = collar_slot_w / 2 + wall_thick + eps;
    translate([-notch_len, -half, -notch_depth])
        cube([notch_len, 2 * half, notch_depth + wall_height + 1]);
}

// Settings engraved on the underside (mirrored so it reads correctly)
module label() {
    translate([bend_distance + plate_runout / 2, plate_y1 + 6, -plate_thick - eps])
        linear_extrude(0.4) mirror([1, 0, 0])
            text(str("V4  ", bend_angle, "/", trim_length), size = 3,
                 halign = "center", valign = "center");
}

// Rounded rectangle from corner (x1,y1) to (x2,y2)
module rounded_rect(x1, y1, x2, y2, r) {
    offset(r = r) offset(delta = -r)
        translate([x1, y1]) square([x2 - x1, y2 - y1]);
}


// =====================================================================
//  ASSEMBLY
// =====================================================================
module jig() {
    difference() {
        union() {
            plate();
            bend_block();
            side_walls();
        }
        led_pocket();
        anode_groove();
        grip_notch();
        label();
    }
}

if (mirror_jig) mirror([0, 1, 0]) jig();
else jig();
