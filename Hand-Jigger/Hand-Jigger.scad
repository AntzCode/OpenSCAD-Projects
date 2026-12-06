/**
 * Hand Jigger (pump trolley) for 3.5" gauge or G scale (45 mm) track
 * Set scale_mode in Hand-Jigger-Dimensions.scad ("3.5in" or "G"). The G scale
 * variant is the 3.5" design scaled down; hardware stays full size.
 * Author: AntzCode Ltd
 * Version: 0.1.0
 * URL: https://github.com/AntzCode/OpenSCAD-Projects/Hand-Jigger
 * License: GPLv3
 *
 * Stage 1 prototype: the handle swing driving a crank/flywheel.
 * Printed parts: handle, connecting bar, crank/flywheel, frame, axle pulley, wheels.
 * The flywheel drives the axle pulley with a rubber band.
 *
 * Usage:
 *   part = "assembly"  - animated assembly (View > Animate, or set crank_angle)
 *   part = "handle" | "rod" | "flywheel" | "frame" | "pulley" | "wheel"  - single part laid flat for printing
 *   part = "wheel_inner" | "wheel_outer"  - one wheel half ("wheel" lays out both)
 *   part = "wheelset"  - two wheels on an axle between rails (display only)
 *
 * Hardware: see BOM.md. The BOM is also echoed on every render, with bolt
 * lengths calculated from the dimensions.
 */

include <Hand-Jigger-Dimensions.scad>

part = "assembly";      // [assembly, handle, rod, flywheel, frame, pulley, wheel, wheel_inner, wheel_outer, wheelset, check]
crank_angle = -1;       // degrees; -1 = animate from $t
show_hardware = true;   // gray bolts in the assembly
check_a = "rod";        // part = "check": renders intersection of these two
check_b = "handle";     // placed parts, at crank_angle (should be empty)

$fn = $preview ? 48 : 96;
eps = 0.01;

// ================================================================ kinematics

phi = crank_angle < 0 ? $t * 360 : crank_angle;

P_pivot = [pivot_x, pivot_z];
function crank_pin(a) = [crank_r * cos(a), axle_z + crank_r * sin(a)];

// beam pin = intersection of circle(pivot, beam_arm) and circle(crank pin, rod_len),
// taking the branch ahead of the pivot (+X)
function beam_pin(a) =
    let(
        C = crank_pin(a),
        dv = C - P_pivot,
        d = norm(dv),
        u = dv / d,
        n = [-u[1], u[0]],
        along = (beam_arm * beam_arm - rod_len * rod_len + d * d) / (2 * d),
        h = sqrt(max(0, beam_arm * beam_arm - along * along)),
        B1 = P_pivot + along * u + h * n,
        B2 = P_pivot + along * u - h * n
    )
    B1[0] > B2[0] ? B1 : B2;

function beam_angle(a) = let(B = beam_pin(a)) atan2(B[1] - P_pivot[1], B[0] - P_pivot[0]);
function rod_angle(a)  = let(B = beam_pin(a), C = crank_pin(a)) atan2(B[1] - C[1], B[0] - C[0]);

// angle between connecting bar and handle arm at the beam pin
function transmission(a) =
    let(B = beam_pin(a), C = crank_pin(a), v1 = C - B, v2 = P_pivot - B)
    acos((v1 * v2) / (norm(v1) * norm(v2)));

// ---------------------------------------------------------------- linkage checks
ground_len = norm([pivot_x, pivot_z - axle_z]);
links = [crank_r, rod_len, beam_arm, ground_len];
assert(min(links) == crank_r, "crank must be the shortest link");
assert(crank_r + max(links) <= sum_list(links) - crank_r - max(links),
       "Grashof condition fails: crank cannot make a full turn");
function sum_list(v) = [for (x = v) 1] * v;

samples = [for (a = [0 : 5 : 355]) a];
swing  = [for (a = samples) beam_angle(a)];
trans  = [for (a = samples) transmission(a)];
assert(min(trans) > 30 && max(trans) < 150, "transmission angle out of range");

echo(str("Links: crank ", crank_r, ", rod ", rod_len, ", beam arm ", beam_arm,
         ", ground ", ground_len));
echo(str("Handle swing: ", min(swing), " to ", max(swing), " deg (",
         max(swing) - min(swing), " total)"));
echo(str("Transmission angle: ", min(trans), " to ", max(trans), " deg"));
echo(str("Grip travel at each end: ",
         beam_half_len * (sin(max(swing)) - sin(min(swing))), " mm vertical"));

// ================================================================ helpers

// V-groove cutter about the Z axis for a disc of radius r and thickness t (z = 0..t).
// 45 deg flanks, centered on the thickness.
module vgroove_cut(r, t) {
    rotate_extrude($fn = $fn * 2)
        polygon([
            [r + 1, t / 2 - groove_bottom_w / 2 - groove_depth - 1],
            [r - groove_depth, t / 2 - groove_bottom_w / 2],
            [r - groove_depth, t / 2 + groove_bottom_w / 2],
            [r + 1, t / 2 + groove_bottom_w / 2 + groove_depth + 1]
        ]);
}

// 2D teardrop in the XY plane, tip pointing +Y; for holes printed horizontally
module teardrop2d(d) {
    r = d / 2;
    union() {
        circle(d = d);
        polygon([[-r * cos(45), r * sin(45)], [0, r * sqrt(2)], [r * cos(45), r * sin(45)], [0, 0]]);
    }
}

// hole along +Y from y0 to y1 at (x, z), tip pointing +Z
module y_teardrop(x, z, d, y0, y1) {
    translate([x, y1, z]) rotate([90, 0, 0])
        linear_extrude(y1 - y0) teardrop2d(d);
}

// cylinder along +Y from y0 to y1 at (x, z)
module y_cyl(x, z, d, y0, y1) {
    translate([x, y0, z]) rotate([-90, 0, 0]) cylinder(d = d, h = y1 - y0);
}

module hex_prism(af, h) {
    cylinder(d = af / cos(30), h = h, $fn = 6);
}

// ================================================================ parts

// ---------------------------------------------------------------- frame
// Two uprights on a base plate. Upright A carries the cantilevered crank axle
// and both uprights carry the handle pivot. Printed base down.
module upright_profile() {
    hull() {
        translate([0, axle_z]) circle(r = frame_boss_r);
        translate([pivot_x, pivot_z]) circle(r = frame_boss_r);
        translate([pivot_x - frame_tail, 0]) square([frame_tail - pivot_x + frame_boss_r + frame_tail / 2, base_t]);
    }
}

module upright(y0) {
    translate([0, y0 + upright_t, 0]) rotate([90, 0, 0])
        linear_extrude(upright_t) upright_profile();
}

module frame() {
    difference() {
        union() {
            upright(-upright_t);
            upright(frame_inner);
            // base plate
            translate([pivot_x - base_x_rear, y_center - base_y / 2, 0])
                cube([base_x_rear - pivot_x + base_x_front, base_y, base_t]);
            // raised thrust washer for the flywheel
            y_cyl(0, axle_z, thrust_washer_d, -eps, thrust_washer_h);
        }
        // handle pivot through both uprights
        y_teardrop(pivot_x, pivot_z, bolt_clear_d, -upright_t - 1, frame_inner + upright_t + 1);
        // crank axle through upright A
        y_teardrop(0, axle_z, bolt_clear_d, -upright_t - 1, thrust_washer_h + 1);
        // base mounting holes
        for (x = [pivot_x - base_x_rear + base_mount_inset, base_x_front - base_mount_inset],
             y = [y_center - base_y / 2 + base_mount_inset, y_center + base_y / 2 - base_mount_inset])
            translate([x, y, -1]) cylinder(d = base_mount_d, h = base_t + 2);
    }
}

// ---------------------------------------------------------------- flywheel
// Local frame: axle at origin, crank pin on +X, axis along Y (absolute Y).
// Printed back face down, crank pin and weight pockets up.
crank_pin_len = side_gap + rod_t + 0.3;
crank_collar_d = crank_pin_d + 2;
// The weight nuts fill an arc centered opposite the crank pin, starting where
// they clear the crank pin collar by weight_wall.
weight_clear_d = crank_collar_d / 2 + weight_nut_pocket_r + weight_wall;   // pocket center <-> crank pin center
weight_arc_start = acos(min(1, max(-1,
    (weight_nut_pcd_r * weight_nut_pcd_r + crank_r * crank_r - weight_clear_d * weight_clear_d)
    / (2 * weight_nut_pcd_r * crank_r))));
// smallest angle between neighbors so their pockets keep weight_wall apart
weight_step_min = 2 * asin(min(1, (2 * weight_nut_pocket_r + weight_wall) / (2 * weight_nut_pcd_r)));
weight_nuts = weight_nut_count >= 0 ? weight_nut_count
    : weight_nut_r_min > weight_nut_r_max ? 0
    : floor((360 - 2 * weight_arc_start) / weight_step_min) + 1;
function weight_nut_angle(i) =
    !g_scale ? i * 360 / weight_nuts + 180 / weight_nuts        // 3.5": evenly spaced ring
    : weight_nuts == 1 ? 180
    : weight_arc_start + i * (360 - 2 * weight_arc_start) / (weight_nuts - 1);

module flywheel() {
    y_front = y_flywheel + flywheel_t;
    difference() {
        union() {
            y_cyl(0, 0, 2 * flywheel_r, y_flywheel, y_front);
            // collar holds the connecting bar off the flywheel face
            y_cyl(crank_r, 0, crank_collar_d, y_front - eps, y_front + side_gap);
            // integral crank pin
            y_cyl(crank_r, 0, crank_pin_d, y_front - eps, y_front + crank_pin_len);
        }
        // rubber band V-groove around the rim, centered on the thickness
        translate([0, y_flywheel, 0]) rotate([-90, 0, 0])
            vgroove_cut(flywheel_r, flywheel_t);
        // axle bolt clearance + head counterbore on the front face
        y_cyl(0, 0, bolt_clear_d, y_flywheel - 1, y_front + 1);
        y_cyl(0, 0, bolt_head_d + 0.8, y_front - bolt_head_h - 0.3, y_front + 1);
        // crank pin retainer screw
        y_cyl(crank_r, 0, bolt_tap_d, y_front - crank_tap_depth, y_front + crank_pin_len + 1);
        // weight nut pockets open on the front (connecting bar) face, so they
        // print face up without support; nuts sit flush, clear of the bar
        if (weight_nuts > 0) for (i = [0 : weight_nuts - 1])
            rotate([0, weight_nut_angle(i), 0])
                translate([weight_nut_pcd_r, y_front - weight_nut_h - 0.2, 0])
                    rotate([-90, 30, 0]) hex_prism(weight_nut_pocket_af, weight_nut_h + 0.2 + 1);
    }
}

// ---------------------------------------------------------------- connecting bar
// Local frame: big end (crank pin) at origin, small end on +X. Printed flat.
module rod() {
    big_r = (crank_pin_d + fit_clear) / 2 + rod_big_wall;
    small_r = bolt_clear_d / 2 + rod_small_wall;
    difference() {
        union() {
            y_cyl(0, 0, 2 * big_r, y_rod, y_rod + rod_t);
            y_cyl(rod_len, 0, 2 * small_r, y_rod, y_rod + rod_t);
            translate([0, y_rod, -rod_w / 2]) cube([rod_len, rod_t, rod_w]);
        }
        y_cyl(0, 0, crank_pin_d + fit_clear, y_rod - 1, y_rod + rod_t + 1);
        y_cyl(rod_len, 0, bolt_clear_d, y_rod - 1, y_rod + rod_t + 1);
    }
}

// ---------------------------------------------------------------- axle pulley
// Local frame: axis along Z, groove disc z = 0..pulley_t, hub on top.
// Printed as modeled (groove disc down); the 45 deg groove needs no support.
module pulley() {
    hub_top = pulley_t + pulley_hub_h;
    screw_z = pulley_t + pulley_hub_h / 2;
    nut_r0  = axle_bore_d / 2 + 1.2;                  // nut slot inner face (radial)
    difference() {
        union() {
            cylinder(r = pulley_r, h = pulley_t);
            cylinder(d = pulley_hub_d, h = hub_top);
        }
        vgroove_cut(pulley_r, pulley_t);
        translate([0, 0, -1]) cylinder(d = axle_bore_d, h = hub_top + 2);
        grub_lock_cut(screw_z, pulley_hub_d, hub_top);
    }
}

// Radial M3 grub screw (along +X) with a captive nut slot open at top_z.
// Teardrop hole, so it prints horizontally without support.
module grub_lock_cut(screw_z, hub_d, top_z) {
    nut_r0 = axle_bore_d / 2 + 1.2;                   // nut slot inner face (radial)
    nut_z0 = screw_z - (grub_nut_af + 0.3) / cos(30) / 2;
    translate([0, 0, screw_z]) rotate([0, 90, 0])
        linear_extrude(hub_d) rotate([0, 0, 90]) teardrop2d(grub_clear_d);
    translate([nut_r0, -(grub_nut_af + 0.3) / 2, nut_z0])
        cube([grub_nut_h + 0.3, grub_nut_af + 0.3, top_z - nut_z0 + 1]);
}

// ---------------------------------------------------------------- wheel
// Local frame: axis along Z, back (flange) face at z = 0, front face at wheel_w.
// The hub boss is on the inside: it runs from the front face to wheel_hub_boss
// past the flange face (z < 0), toward the middle of the axle.
// Printed as two halves split through the middle of the spokes (wheel_half),
// each split face down: the spokes sit on the bed and the tread taper, 45 deg
// flange flank and chamfers all slope the right way, so no support is needed.
wheel_tread_r = wheel_tread_d / 2;
wheel_rim_in  = wheel_tread_r - wheel_w * tread_taper - rim_t;
wheel_spoke_z = (wheel_w - spoke_t) / 2;

module wheel_profile() {
    fr = wheel_tread_r + flange_h;                   // flange tip radius
    tip_z = flange_t - flange_h / 2;                 // end of the flat flange tip
    tread_z0 = tip_z + flange_h;                     // 45 deg flank meets the tread;
                                                     // flange is flange_t thick at mid depth
    polygon([
        [wheel_rim_in, 0],
        [fr - wheel_chamfer, 0],
        [fr, wheel_chamfer],
        [fr, tip_z],
        [wheel_tread_r, tread_z0],                   // flange flank
        [wheel_tread_r - (wheel_w - wheel_chamfer - tread_z0) * tread_taper, wheel_w - wheel_chamfer],
        [wheel_tread_r - (wheel_w - wheel_chamfer - tread_z0) * tread_taper - wheel_chamfer, wheel_w],
        [wheel_rim_in, wheel_w]
    ]);
}

// Straight-sided spoke, hub end first. Extended past the hub end by `ext` along the
// same taper (used to cut the opening cleanly through to the hub).
module wheel_spoke_solid2d(ext = 0) {
    hub_r = wheel_hub_d / 2;
    x0 = hub_r - 1;                                   // starts inside the hub
    x1 = wheel_rim_in + 1;                            // ends inside the rim
    hw0 = spoke_w_hub / 2;
    hw1 = spoke_w_rim / 2;
    hwe = hw0 + (hw0 - hw1) * ext / (x1 - x0);
    polygon([[x0 - ext, -hwe], [x0 - ext, hwe], [x1, hw1], [x1, -hw1]]);
}

// open triangle: the two legs run from the hub to the rim and meet at the rim.
// There is no bar across the hub end: the opening runs straight into the hub.
module wheel_spoke2d() {
    hub_r = wheel_hub_d / 2;
    difference() {
        wheel_spoke_solid2d();
        if (spoke_leg_w > 0)
            intersection() {
                offset(delta = -spoke_leg_w) wheel_spoke_solid2d(ext = 2 * spoke_w_hub);
                translate([hub_r - 2, -spoke_w_hub])
                    square([wheel_rim_in - hub_r + 2 - spoke_leg_w, 2 * spoke_w_hub]);
            }
    }
}

// hubcap with a chamfered top edge, and raised hex wheel nuts around it, on the front face
module wheel_hubcap() {
    r = hubcap_d / 2;
    rotate_extrude($fn = $fn * 2)
        polygon([[0, wheel_w - eps], [r, wheel_w - eps], [r, wheel_w + hubcap_h - hubcap_chamfer],
                 [r - hubcap_chamfer, wheel_w + hubcap_h], [0, wheel_w + hubcap_h]]);
    for (i = [0 : wheel_nut_count - 1])
        rotate(90 + i * 360 / wheel_nut_count)
            translate([wheel_nut_r, 0, wheel_w - eps])
                cylinder(d = wheel_nut_af / cos(30), h = wheel_nut_h + eps, $fn = 6);
}

module wheel() {
    difference() {
        union() {
            rotate_extrude($fn = $fn * 2) wheel_profile();
            translate([0, 0, -wheel_hub_boss]) cylinder(d = wheel_hub_d, h = wheel_hub_boss + wheel_w);
            wheel_hubcap();
            translate([0, 0, wheel_spoke_z]) linear_extrude(spoke_t)
                for (i = [0 : spoke_count - 1]) rotate(i * 360 / spoke_count) wheel_spoke2d();
        }
        // blind bore: the hubcap covers the axle end, flush with the front face
        translate([0, 0, -wheel_hub_boss - 1]) cylinder(d = axle_bore_d, h = wheel_hub_boss + wheel_w + 1);
        // grub screw in the inboard boss, nut slot open at the inner end of the hub
        mirror([0, 0, 1])
            grub_lock_cut(wheel_hub_boss / 2, wheel_hub_d, wheel_hub_boss);
    }
}

// side = "inner": flange face + hub boss; "outer": front face.
// Two filament dowel holes in the hub align the halves when gluing.
// They sit at 90/270 deg, multiples of the spoke spacing, so the spokes line up.
wheel_split_z = wheel_w / 2;
module wheel_half(side) {
    big = 4 * wheel_tread_d;
    difference() {
        intersection() {
            wheel();
            if (side == "inner")
                translate([-big / 2, -big / 2, -wheel_hub_boss - 1]) cube([big, big, wheel_hub_boss + 1 + wheel_split_z]);
            else
                translate([-big / 2, -big / 2, wheel_split_z]) cube([big, big, wheel_w + hubcap_h + wheel_nut_h]);
        }
        for (a = [90, 270]) rotate(a)
            translate([dowel_r, 0, wheel_split_z - dowel_depth - 0.3])
                cylinder(d = dowel_hole_d, h = 2 * (dowel_depth + 0.3), $fn = 24);
    }
}

// two wheels on an axle sitting on a pair of rails (display only)
module wheelset() {
    axle_len = back_to_back + 2 * wheel_w;   // ends flush with the front faces, under the hubcaps
    color("DimGray") for (s = [-1, 1])
        translate([s * (gauge / 2 + 2.5 * k) - 2.5 * k, -40 * k, -12 * k]) cube([5 * k, 80 * k, 12 * k]);
    translate([0, 0, wheel_tread_r]) rotate([0, 90, 0]) {
        color("Silver") translate([0, 0, -axle_len / 2]) cylinder(d = axle_d, h = axle_len);
        for (s = [-1, 1])
            color("DarkSlateGray") translate([0, 0, s * back_to_back / 2])
                mirror([0, 0, s < 0 ? 1 : 0]) wheel();
    }
}

// ---------------------------------------------------------------- handle
// Local frame: pivot at origin, beam along X, connecting bar pin at +beam_arm.
// Grips cross the track at each end. Printed upright (bottom flat on the bed).
module handle() {
    y_web = y_beam;
    hub_y0 = side_gap;
    hub_y1 = frame_inner - side_gap;
    grip_y0 = y_center - grip_len / 2;
    intersection() {
        difference() {
            union() {
                // web
                translate([-beam_half_len, y_web, -beam_h / 2])
                    cube([2 * beam_half_len, beam_t, beam_h]);
                // pivot hub spans the frame to locate the handle sideways
                y_cyl(0, 0, 2 * pivot_boss_r, hub_y0, hub_y1);
                // connecting bar pin boss
                y_cyl(beam_arm, 0, 2 * beam_pin_boss_r, y_web, y_web + beam_t);
                // grips
                for (s = [-1, 1])
                    y_cyl(s * beam_half_len, 0, grip_d, grip_y0, grip_y0 + grip_len);
            }
            y_teardrop(0, 0, bolt_clear_d, hub_y0 - 1, hub_y1 + 1);
            y_teardrop(beam_arm, 0, bolt_clear_d, y_web - 1, y_web + beam_t + 1);
        }
        // flat bottom for printing
        translate([-beam_half_len - grip_d, -grip_len, -beam_h / 2]) cube([2 * (beam_half_len + grip_d), 3 * grip_len, beam_h + 2 * pivot_boss_r]);
    }
}

// ================================================================ hardware

// shortest stock length that leaves room for washers + nyloc + 1.5 mm of thread
stock_lengths = [10, 12, 16, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70, 80];
function stock_len(grip, washers) =
    let(need = grip + washers * washer_h + nyloc_h + 1.5)
    [for (l = stock_lengths) if (l >= need) l][0];

len_pivot    = stock_len(frame_inner + 2 * upright_t, 2);
len_beam_pin = stock_len(rod_t + side_gap + beam_t, 2);
len_axle     = stock_len(flywheel_t - bolt_head_h - 0.3 + thrust_washer_h + upright_t, 1);
// retainer threads into the crank pin and the flywheel tap hole
retainer_room = washer_h + crank_pin_len + crank_tap_depth - 0.5;
assert(retainer_len <= retainer_room, "crank pin retainer screw too long");
assert(groove_bottom_w + 2 * groove_depth <= flywheel_t - 2, "rubber band groove too wide for the flywheel");
assert(g_scale || weight_nut_pcd_r - weight_nut_af / cos(30) / 2 >= crank_r + crank_collar_d / 2 + 1, "weight nut pockets clash with the crank pin");
assert(!g_scale || weight_nut_r_min <= weight_nut_r_max, "flywheel too small for the weight nuts");
assert(!g_scale || weight_nuts < 2 || (360 - 2 * weight_arc_start) / (weight_nuts - 1) >= weight_step_min - 0.001,
       "too many weight nuts for the arc: they overlap");
assert(weight_nuts == 0 || weight_nut_h + 0.2 <= flywheel_t - 1.5, "weight nuts too thick for the flywheel");
assert(retainer_washer_d >= crank_pin_d + fit_clear + 2, "retainer washer too small to hold the connecting bar");

assert(pulley_r - groove_depth >= pulley_hub_d / 2, "pulley groove cuts into the hub; reduce pulley_ratio or pulley_hub_d");
assert(pulley_hub_h >= (grub_nut_af + 0.3) / cos(30) + 2, "pulley hub too short for the grub screw nut");
assert(axle_bore_d / 2 + 1.2 + grub_nut_h + 0.3 + 1.5 <= pulley_hub_d / 2, "pulley hub too thin for the grub screw nut");
echo(str("Axle pulley: ", 2 * pulley_r, " mm OD, ratio ", pulley_ratio,
         ":1 (axle turns per full handle cycle), bore ", axle_bore_d, " mm"));
assert(wheel_tread_d >= 2 * pulley_r + 6, "wheels too small: the axle pulley would drag between the rails");
assert(wheel_rim_in - wheel_hub_d / 2 >= 6, "wheel too small for spokes between hub and rim");
assert(spoke_count * max(spoke_w_hub, spoke_w_rim) <= 2 * PI * wheel_hub_d / 2 * 1.05, "spokes too wide: they overlap at the hub");
assert(spoke_leg_w == 0 || spoke_w_hub - 2 * spoke_leg_w >= 2, "spoke legs too wide: no room for the open triangle");
assert(spoke_t < wheel_w, "spokes thicker than the rim");
assert(hubcap_d >= axle_bore_d + 4 && hubcap_chamfer < hubcap_h, "hubcap too small for the axle bore, or chamfer taller than the cap");
assert(wheel_nut_r - wheel_nut_af / cos(30) / 2 >= hubcap_d / 2 + 0.6 && wheel_nut_r + wheel_nut_af / cos(30) / 2 <= wheel_hub_d / 2 - 0.6,
       "wheel nuts do not fit in the ring between the hubcap and the edge of the hub");
assert(wheel_nut_count < 2 || 2 * wheel_nut_r * sin(180 / wheel_nut_count) >= wheel_nut_af / cos(30) + 0.6, "wheel nuts overlap each other");
assert(flange_t - flange_h / 2 > wheel_chamfer, "flange tip shorter than the edge chamfer");
assert(wheel_hub_boss >= (grub_nut_af + 0.3) / cos(30) + 2, "wheel hub boss too short for the grub screw nut");
assert(dowel_r - dowel_hole_d / 2 - axle_bore_d / 2 >= 1.2 && wheel_hub_d / 2 - dowel_r - dowel_hole_d / 2 >= 1.2,
       "dowel holes too close to the bore or the outside of the hub");
assert(dowel_depth + 0.3 < wheel_split_z, "dowel holes too deep for the outer wheel half");
assert(spoke_count % 4 == 0, "dowels at 90/270 deg need a spoke count divisible by 4 to line the spokes up");
assert(grub_len <= (wheel_hub_d - axle_d) / 2, "grub screw sticks out of the wheel hub");
echo(str("Wheels: ", wheel_count, "x ", wheel_tread_d, " mm tread, ", 2 * (wheel_tread_r + flange_h),
         " mm over flange, back-to-back ", back_to_back, " mm, ", spoke_count, " spokes"));
echo(str("Spoke angle between the two legs: ", 2 * atan((spoke_w_hub - spoke_w_rim) / 2 / (wheel_rim_in - wheel_hub_d / 2)), " deg"));
echo(str("Axle rods: 2x ", axle_d, " mm, at least ", back_to_back + 2 * wheel_w, " mm long (plus bearings)"));
assert(back_to_back - 2 * wheel_hub_boss >= pulley_t + 10, "wheel hubs leave no room for the axle pulley");
if (g_scale && weight_nuts > 0) echo(str("Weight nuts: ", weight_nuts, " at ", weight_nut_pcd_r,
    " mm radius, from ", weight_arc_start, " to ", 360 - weight_arc_start, " deg (crank pin at 0)"));
if (!g_scale) echo(str("Weight nut pocket radius: ", weight_nut_pcd_r, " mm"));
echo(str("Scale: ", scale_mode, " (gauge ", gauge, " mm)"));
// grub screw must reach the axle through the nut, and stay inside the hub
assert(grub_len <= (pulley_hub_d - axle_d) / 2, "grub screw sticks out of the pulley hub");
assert(grub_len >= axle_bore_d / 2 + 1.2 + grub_nut_h + 0.3 - axle_d / 2, "grub screw too short to pass through the nut");

// ---------------------------------------------------------------- bill of materials
bom = [
    // [qty, item, where]
    [1, str("M4 x ", len_pivot, " socket head cap screw"), "handle pivot"],
    [1, str("M4 x ", len_beam_pin, " socket head cap screw"), "handle -> connecting bar pin"],
    [1, str("M4 x ", len_axle, " socket head cap screw"), "crank axle (head recessed in flywheel)"],
    [1, str("M4 x ", retainer_len, " socket head cap screw"), "crank pin retainer (threads into flywheel)"],
    [3, "M4 nyloc nut", "handle pivot, handle pin, crank axle"],
    [5, "M4 flat washer", "handle pivot x2, handle pin x2, crank axle x1"],
    [1, str("M4 fender washer, ", retainer_washer_d, " mm OD"), "crank pin retainer"],
    [1 + wheel_count, str("M3 x ", grub_len, " grub screw"), "axle pulley x1, wheels x4"],
    [1 + wheel_count, "M3 hex nut", "axle pulley x1, wheels x4 (captive in hub)"],
    [weight_nuts, str("M", weight_nut_af == 10 ? 6 : weight_nut_af == 8 ? 5 : weight_nut_af == 7 ? 4 : "?", " hex nut"), g_scale ? "flywheel weights / counterweight (optional, press fit)" : "flywheel weights (optional, press fit)"],
    [4, "M4 bolt + nut, length to suit", "base mounting (optional)"]
];
for (b = bom) if (b[0] > 0) echo(str("BOM: ", b[0], " x ", b[1], "  -  ", b[2]));

// display-only models

// head_at_y = under-head face; dir = +1: shank runs toward +Y, -1: toward -Y
module bolt(len, head_at_y, dir) {
    color("silver") {
        y_cyl(0, 0, bolt_head_d, dir > 0 ? head_at_y - bolt_head_h : head_at_y, dir > 0 ? head_at_y : head_at_y + bolt_head_h);
        y_cyl(0, 0, bolt_d, dir > 0 ? head_at_y : head_at_y - len, dir > 0 ? head_at_y + len : head_at_y);
    }
}

module nut_y(y0, y1) {
    color("silver") translate([0, y0, 0]) rotate([-90, 0, 0]) hex_prism(nut_af, y1 - y0);
}

// ================================================================ placement

module placed(name) {
    C = crank_pin(phi);
    if (name == "frame")
        frame();
    else if (name == "flywheel")
        translate([0, 0, axle_z]) rotate([0, -phi, 0]) flywheel();
    else if (name == "rod")
        translate([C[0], 0, C[1]]) rotate([0, -rod_angle(phi), 0]) rod();
    else if (name == "handle")
        translate([pivot_x, 0, pivot_z]) rotate([0, -beam_angle(phi), 0]) handle();
    else if (name == "hardware")
        hardware();
}

module hardware() {
    B = beam_pin(phi);
    C = crank_pin(phi);
    y_front = y_flywheel + flywheel_t;
    // handle pivot: head outside upright B, nut outside upright A
    translate([pivot_x, 0, pivot_z]) {
        bolt(len_pivot, frame_inner + upright_t, -1);
        nut_y(-upright_t - 4, -upright_t);
    }
    // crank axle: head recessed in flywheel, nut outside upright A
    translate([0, 0, axle_z]) {
        bolt(len_axle, y_front - 0.3 - bolt_head_h, -1);
        nut_y(-upright_t - 4, -upright_t);
    }
    // crank pin retainer screw + washer
    translate([C[0], 0, C[1]]) {
        color("silver") y_cyl(0, 0, retainer_washer_d, y_front + crank_pin_len, y_front + crank_pin_len + washer_h);
        bolt(retainer_len, y_front + crank_pin_len + washer_h, -1);
    }
    // handle -> rod pin: head on the far side of the web, nut on the flywheel side
    translate([B[0], 0, B[1]]) {
        bolt(len_beam_pin, y_beam + beam_t, -1);
        nut_y(y_rod - 4, y_rod);
    }
}

module assembly() {
    color("SaddleBrown") placed("frame");
    color("Goldenrod")   placed("flywheel");
    color("SteelBlue")   placed("rod");
    color("Firebrick")   placed("handle");
    if (show_hardware) placed("hardware");
}

// ================================================================ print layout

module print_part(name) {
    if (name == "frame")
        frame();
    else if (name == "handle")
        translate([0, 0, beam_h / 2]) handle();
    else if (name == "rod")
        translate([0, 0, -y_rod]) rotate([90, 0, 0]) rod();
    else if (name == "flywheel")
        translate([0, 0, -y_flywheel]) rotate([90, 0, 0]) flywheel();
    else if (name == "pulley")
        pulley();
    else if (name == "wheel") {                                 // both halves, split faces down
        print_part("wheel_inner");
        translate([wheel_tread_d + 2 * flange_h + 5, 0, 0]) print_part("wheel_outer");
    }
    else if (name == "wheel_inner")
        translate([0, 0, wheel_split_z]) mirror([0, 0, 1]) wheel_half("inner");
    else if (name == "wheel_outer")
        translate([0, 0, -wheel_split_z]) wheel_half("outer");
}

// bed size checks
frame_len = base_x_rear - pivot_x + base_x_front;
assert(frame_len <= bed_x && base_y <= bed_y && pivot_z + frame_boss_r <= bed_z, "frame exceeds the print bed");
assert(2 * beam_half_len + grip_d <= bed_x && grip_len <= bed_y, "handle exceeds the print bed");

// ================================================================ output

if (part == "assembly")
    assembly();
else if (part == "wheelset")
    wheelset();
else if (part == "check")
    intersection() { placed(check_a); placed(check_b); }
else
    print_part(part);
