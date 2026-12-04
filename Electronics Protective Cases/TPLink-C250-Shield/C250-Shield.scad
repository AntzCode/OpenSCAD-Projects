// Shield for the TP-Link C250 dome camera.
// Two parts:
//   1. Base plate - screw it on first, then mount the camera on it.
//   2. Shell - a 2mm skin that covers the camera and clicks over the ring on
//      the base plate (held by friction + a small detent bead).
// The shell is printed as a full cover; cut away the part you don't need
// (e.g. the front, to leave a hood) and file it to shape.
// @license GPL-3.0
// @author Anthony Gallon
// @url https://www.github.com/AntzCode/OpenSCAD-Projects

/* [Parts] */
show_base_plate = false;
show_shell = true;
show_camera_ghost = true;   // preview only (not rendered)
show_fit_test = false;      // print only the ring + bottom of the skirt to tune the fit
explode = 30;               // vertical gap between parts in the preview; set 0 to see assembled

/* [Camera] */
cam_base_dia = 120;         // outer diameter of the camera base
cam_base_height = 48;       // tallest point of the sloped base (45-48mm)
cam_dome_dia = 80;          // diameter of the dome
cam_dome_center_z = 48;     // height of the dome's centre above the plate (dome sits on top of the base)

/* [Shell] */
shell_thickness = 2;
shell_base_clearance = 2;   // gap above the top of the camera base
shell_dome_clearance = 3;   // radial gap around the dome

/* [Lens window] */
// C250 spec: FOV 88deg H x 46deg V (105deg diagonal); mechanical pan 340deg, tilt 70deg.
// Angles are measured from the dome centre: azimuth around the dome axis (0 = +X),
// elevation from the base plane towards the tip of the dome.
cut_lens_window = true;
lens_fov_h = 88;
lens_fov_v = 46;
lens_az = 0;                // direction the lens faces
lens_pan_swing = 15;        // +/- pan allowance around lens_az
lens_tilt_min = 0;          // lowest elevation the lens will be set to
lens_tilt_max = 50;         // highest elevation the lens will be set to
lens_fov_margin = 5;        // extra degrees on every edge of the view
lens_aperture = 16;         // size of the lens opening on the dome face
keep_band_height = 12;      // never cut below this, so the skirt keeps its grip

/* [Base plate] */
plate_thickness = 4;
plate_flange = 5;           // how far the plate sticks out past the shell
ring_height = 8;            // the upstand the shell clips over
ring_wall = 2.4;
ring_cam_clearance = 1;     // radial gap between camera base and ring
ring_slots = 8;             // relief slots so the ring can flex (0 = none)
ring_slot_width = 2;

/* [Fit] */
fit_clearance = 0.2;        // radial gap between ring and shell skirt
detent_bead = 0.6;          // how far the bead stands proud of the ring
detent_z = 4;               // height of the bead above the plate top
detent_count = 4;           // short bead arcs, so the skirt ovalises instead of stretching
detent_arc = 18;            // degrees per arc
fit_test_height = 10;

/* [Mounting holes] */
// screws that fix the plate to the wall (countersunk, under the camera)
plate_screw_count = 3;
plate_screw_pcd = 70;       // pitch circle diameter
plate_screw_dia = 4.5;
plate_screw_head_dia = 9;
// holes for the camera's own fixing screws (measured: 3 holes, 84.5mm apart centre to centre)
cam_screw_count = 3;
cam_screw_spacing = 84.5;   // centre-to-centre distance between neighbouring holes
cam_screw_angle = 60;       // rotation offset so they miss the plate screws
cam_screw_dia = 6;
// cable entry
cable_hole_dia = 25;

$fn = 160;

// ---- derived ----
ring_id = cam_base_dia + 2 * ring_cam_clearance;
ring_od = ring_id + 2 * ring_wall;
skirt_r = ring_od / 2 + fit_clearance;          // shell inner radius at the skirt
skirt_h = cam_base_height + shell_base_clearance;
cap_r = cam_dome_dia / 2 + shell_dome_clearance; // shell inner radius over the dome
shell_od = 2 * (skirt_r + shell_thickness);
plate_dia = shell_od + 2 * plate_flange;
// pitch circle for evenly spaced holes with a given chord spacing
cam_screw_pcd = cam_screw_spacing / sin(180 / cam_screw_count);

echo(str("Shell OD = ", shell_od, "mm, plate OD = ", plate_dia, "mm, camera screw PCD = ", cam_screw_pcd, "mm"));

// ---- shell ----
module shell_inner_2d() {
    // camera envelope: base cylinder hulled with the dome sphere
    intersection() {
        hull() {
            square([skirt_r, skirt_h]);
            translate([0, cam_dome_center_z]) circle(r = cap_r);
        }
        square([skirt_r + 50, 500]);
    }
}

module shell_2d() {
    intersection() {
        difference() {
            offset(r = shell_thickness) shell_inner_2d();
            shell_inner_2d();
            // keep the skirt bottom open to the full inner radius
            translate([0, -10]) square([skirt_r, 10]);
        }
        square([skirt_r + 50, 500]); // r >= 0, z >= 0
    }
}

// one view frustum from the lens face, pointing along +X then aimed
module lens_frustum(az, el) {
    L = 150;
    h = lens_fov_h / 2 + lens_fov_margin;
    v = lens_fov_v / 2 + lens_fov_margin;
    translate([0, 0, cam_dome_center_z]) rotate([0, -el, az])
        hull() {
            translate([cam_dome_dia / 2 - 5, 0, 0]) cube([0.01, lens_aperture, lens_aperture], center = true);
            translate([cam_dome_dia / 2 + L, 0, 0]) cube([0.01, 2 * L * tan(h), 2 * L * tan(v)], center = true);
        }
}

// everything the lens can see across its pan/tilt range
module lens_window() {
    difference() {
        hull()
            for (a = [lens_az - lens_pan_swing, lens_az + lens_pan_swing])
                for (e = [lens_tilt_min, lens_tilt_max])
                    lens_frustum(a, e);
        translate([0, 0, -50]) cylinder(r = 500, h = 50 + keep_band_height);
    }
}

module shell() {
    difference() {
        if (cut_lens_window) difference() { shell_body(); lens_window(); }
        else shell_body();
    }
}

module shell_body() {
    difference() {
        rotate_extrude() shell_2d();
        // detent groove that the bead clicks into
        translate([0, 0, detent_z])
            rotate_extrude() translate([skirt_r, 0]) circle(r = detent_bead + 0.1, $fn = 24);
        // lead-in chamfer on the skirt bottom
        cylinder(r1 = skirt_r + 1, r2 = skirt_r, h = 1);
    }
}

// ---- base plate ----
module base_plate() {
    difference() {
        union() {
            translate([0, 0, -plate_thickness]) cylinder(d = plate_dia, h = plate_thickness);
            // clip ring
            difference() {
                cylinder(d = ring_od, h = ring_height);
                translate([0, 0, -1]) cylinder(d = ring_id, h = ring_height + 2);
                // chamfer the top outside edge so the shell slides on
                translate([0, 0, ring_height - 1.2])
                    difference() {
                        cylinder(d = ring_od + 2, h = 2);
                        cylinder(d1 = ring_od, d2 = ring_od - 2.4, h = 1.2);
                    }
            }
            // detent bead arcs (placed midway between the relief slots)
            for (i = [0 : detent_count - 1])
                rotate([0, 0, i * 360 / detent_count - detent_arc / 2])
                    translate([0, 0, detent_z])
                        rotate_extrude(angle = detent_arc) translate([ring_od / 2, 0]) circle(r = detent_bead, $fn = 24);
        }
        // relief slots in the ring
        if (ring_slots > 0)
            for (i = [0 : ring_slots - 1])
                rotate([0, 0, i * 360 / ring_slots + 180 / ring_slots])
                    translate([ring_id / 2 - 1, -ring_slot_width / 2, 1.5])
                        cube([ring_wall + detent_bead + 2, ring_slot_width, ring_height]);
        // cable hole
        translate([0, 0, -plate_thickness - 1]) cylinder(d = cable_hole_dia, h = plate_thickness + 2);
        // plate fixing screws (countersunk from the top)
        for (i = [0 : plate_screw_count - 1])
            rotate([0, 0, i * 360 / plate_screw_count])
                translate([plate_screw_pcd / 2, 0, 0]) {
                    translate([0, 0, -plate_thickness - 1]) cylinder(d = plate_screw_dia, h = plate_thickness + 2, $fn = 32);
                    translate([0, 0, -(plate_screw_head_dia - plate_screw_dia) / 2])
                        cylinder(d1 = plate_screw_dia, d2 = plate_screw_head_dia, h = (plate_screw_head_dia - plate_screw_dia) / 2 + 0.01, $fn = 32);
                }
        // camera fixing screws
        for (i = [0 : cam_screw_count - 1])
            rotate([0, 0, cam_screw_angle + i * 360 / cam_screw_count])
                translate([cam_screw_pcd / 2, 0, -plate_thickness - 1])
                    cylinder(d = cam_screw_dia, h = plate_thickness + 2, $fn = 32);
    }
}

module camera_ghost() {
    cylinder(d1 = cam_base_dia, d2 = cam_base_dia - 10, h = cam_base_height);
    translate([0, 0, cam_dome_center_z]) sphere(d = cam_dome_dia);
}

// ---- output ----
if (show_fit_test) {
    if(show_base_plate) {
        // ring with a thin plate, and the bottom band of the skirt beside it
        intersection() {
            base_plate();
            difference() {
                translate([0, 0, -1.2]) cylinder(d = plate_dia, h = 50);
                translate([0, 0, -2]) cylinder(d = ring_id - 6, h = 60);
            }
        }
    }
    if(show_shell) {
        translate([plate_dia + 5, 0, 0])
            intersection() { shell(); cylinder(d = plate_dia, h = fit_test_height); }
    }
} else {
    if (show_base_plate) base_plate();
    if (show_camera_ghost) %camera_ghost();
    if (show_shell) translate([0, 0, explode]) shell();
}
