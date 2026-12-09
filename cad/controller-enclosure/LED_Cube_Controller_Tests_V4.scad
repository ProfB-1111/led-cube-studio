// =====================================================================
//  LED_Cube_Controller_Tests_V4.scad
//  Fit-test coupons cut from LED_Cube_Controller_Enclosure_V17.scad.
//  Each body coupon prints the same way the body does (its top face on the
//  bed), so overhangs and bridges behave like the real print.
//    test = "insert_wall"  back-wall section with the notch and the jaw
//    test = "dock"         left-wall section with the USB-TTL dock + magnet seat
//    test = "reset_guide"  right-wall section with the reset guide + RST
//    test = "power_guide"  back-wall section with the power guide, cradle + PWR
//  The matching parts are the current print files (inserts V15, extenders V15/V16).
//  V4: includes Enclosure V17 (V3 included V15; the coupons are unchanged).
// =====================================================================
include <LED_Cube_Controller_Enclosure_V17.scad>
part = "none";
test = "dock";

// [x1, x2], [y1, y2], [z1, z2]
box_insert = [[ins_x1 - jaw_ext - 6, ins_x2 + jaw_ext + 6], [S - wall - jaw_depth - 3, S], [0, plate_z0 + 1]];   // stops below the power guide hole
box_dock   = [[0, dock_back_x + 4], [dock_y1 - dock_back - dock_taper - 3, dock_y2 + 22], [0, H]];
box_reset  = [[S - wall - sleeve_len - 3, S], [rst_cy - 34, rst_cy + 12], [rst_cz - 12, H]];
box_power  = [[pwr_cx - 14, pwr_cx + 34], [(pwr_y_in + pwr_socket + S - wall - sleeve_len) / 2 - cradle_t / 2 - 3, S], [pwr_cz - 12, H]];

module cut(b) intersection() {
    body();
    translate([b[0][0], b[1][0], b[2][0]]) cube([b[0][1] - b[0][0], b[1][1] - b[1][0], b[2][1] - b[2][0]]);
}
// flip so the highest face of the coupon lies on the bed (same as the body print)
module print_flip(b) translate([0, b[1][0] + b[1][1], b[2][1]]) rotate([180, 0, 0]) cut(b);   // V3: rotate, not mirror

if (test == "insert_wall") print_flip(box_insert);
if (test == "dock")        print_flip(box_dock);
if (test == "reset_guide") print_flip(box_reset);
if (test == "power_guide") print_flip(box_power);
