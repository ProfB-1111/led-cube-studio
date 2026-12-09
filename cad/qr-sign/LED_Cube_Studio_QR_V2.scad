// =====================================================================
//  LED_Cube_Studio_QR_V2.scad
//  Two-colour QR code sign for LED Cube Studio
//    https://profb-1111.github.io/led-cube-studio/start/   (start page)
//  QR version 4 (33 x 33 modules), error correction M (15 % can be damaged)
//
//  PRINTING (one extruder, colour swap):
//    Print "sign" as one object. The base is the light colour; the dark
//    modules and the label stand {raise} mm proud of it. In PrusaSlicer, add a
//    colour change (M600) at the first layer above z = base_t (right-click the
//    + on the layer slider at {base_t} mm). Black on white scans best.
//  PRINTING (MMU / two extruders): export "base" and "dark" separately and
//    load them as one multi-part object, one filament each.
// =====================================================================

part    = "sign";     // "sign" | "base" | "dark"

width     = 100;      // overall sign width, mm (the QR squares scale to fit)
quiet     = 4;        // light border around the code, in modules (4 = QR standard)
base_t    = 3.0;      // light base plate thickness
raise     = 1.0;      // dark modules + label height above the base
corner_r  = 3;        // rounded plate corners
label     = "LED CUBE STUDIO";   // "" for no label
label_size = 6;       // cap height of the label, mm
label_font = "Liberation Sans:style=Bold";
label_band = 12;      // extra plate length below the code for the label
hang_hole  = 0;       // diameter of a hanging hole at the top centre, 0 = none

// ---- QR modules: "#" = dark, "." = light (row 0 = top) ----
QR = [
    "#######....#....#..##..##.#######",
    "#.....#...#.#..##.#.#.#.#.#.....#",
    "#.###.#.#.#.#.#.#....####.#.###.#",
    "#.###.#.#.#.......##..#.#.#.###.#",
    "#.###.#.##...####...#.###.#.###.#",
    "#.....#.#.###.#....#.##...#.....#",
    "#######.#.#.#.#.#.#.#.#.#.#######",
    "........#####...#.######.........",
    "#.#####......##..#.#...##.#####..",
    "..####..##..##...#######..##.##.#",
    "#.##.##..#########..#...#...#.##.",
    "#...#..###.###..########.##.####.",
    "..#.#.#..##.#.#.#.....#.##..##.##",
    "..##.#.#...##..#.##..###.##...###",
    "#...#.###.....###.#.##...##..#.#.",
    "###.#..#..######..#####.###.###..",
    "#.##..#..#....##.#.#...###.###..#",
    ".#.###.#.##.###.#..#####.###.##.#",
    "#.....##...#..###.#..##..#.##.#..",
    ".......#.#..#..#...###.#...####..",
    "###...#.######....##..####.###.#.",
    "###.##..##..#####..#.#.#.###.##.#",
    "#...#.##.....##......#..#....###.",
    "#........#..###.#...###......####",
    "#...#.####....#..#......#####....",
    "........###.....####.##.#...#.#.#",
    "#######..##.#..#.#..##.##.#.#.##.",
    "#.....#.##.#.##.###..####...####.",
    "#.###.#.##.#.#..#...#.#.######.#.",
    "#.###.#.##.#...#..#####..#..#.###",
    "#.###.#.#..##.#####..#..####.....",
    "#.....#..##....#..##.##..#..###..",
    "#######.#.....##.##.#..###.#...#."
];
N = len(QR);
module_mm = width / (N + 2 * quiet);             // size of one QR square

side   = width;                                  // plate width
plate_h = side + (label == "" ? 0 : label_band); // plate height (y)
code_x0 = quiet * module_mm;
code_y0 = plate_h - side + quiet * module_mm;    // code sits at the top, label below

module rounded_plate(w, h, r, t)
    linear_extrude(t) offset(r) offset(-r) square([w, h]);

// dark modules, merged into horizontal runs (fewer, cleaner shapes)
module dark_2d() {
    for (r = [0 : N - 1]) {
        row = QR[r];
        for (c = [0 : N - 1])
            if (row[c] == "#" && (c == 0 || row[c - 1] != "#")) {
                len_run = run_length(row, c);
                translate([code_x0 + c * module_mm, code_y0 + (N - 1 - r) * module_mm])
                    square([len_run * module_mm, module_mm + 0.001]);   // tiny overlap joins rows
            }
    }
    if (label != "")
        translate([side / 2, label_band / 2 + 1])            // centred in the band, clear of the quiet zone
            text(label, size = label_size, font = label_font, halign = "center", valign = "center");
}
function run_length(row, c) = (c < len(row) && row[c] == "#") ? 1 + run_length(row, c + 1) : 0;

module base() difference() {
    rounded_plate(side, plate_h, corner_r, base_t);
    if (hang_hole > 0)
        translate([side / 2, plate_h - quiet * module_mm / 2, -1]) cylinder(d = hang_hole, h = base_t + 2, $fn = 48);
}
module dark() translate([0, 0, base_t]) linear_extrude(raise) dark_2d();

if (part == "sign") { base(); dark(); }
else if (part == "base") base();
else if (part == "dark") dark();
