/**
 * Hand Jigger (pump trolley) - dimensions, for 3.5" gauge or G scale (45 mm)
 *
 * Pick the track with scale_mode below. The 3.5" gauge design is the master:
 * the G scale variant scales it by k = 45 / 88.9. Hardware (bolts, nuts, grub
 * screws, axle rod) and printing clearances stay full size. Where fixed-size
 * hardware won't fit in a scaled part, that part is held at the minimum the
 * hardware needs: these lines use max(..., minimum) and say why. A few values
 * that don't scale sensibly are picked per mode with g_scale ? G : 3.5".
 * Author: AntzCode Ltd
 * License: GPLv3
 *
 * All dimensions in mm.
 *
 * Coordinate system (assembly):
 *   X = along the track, Z = up, Y = across the track (axis of every pivot).
 *   Y = 0 is the inner face of frame upright A (the upright that carries the crank).
 *   The crank axle is at X = 0.
 *
 * Mechanism (a four-bar crank-rocker, viewed along Y):
 *   ground link  = beam pivot -> crank axle (both in the frame)
 *   crank        = crank radius on the flywheel
 *   coupler      = connecting bar
 *   rocker       = handle beam, pivot -> connecting bar pin
 *
 * Hardware: every bolted pivot uses an M4 bolt with a nyloc nut, adjusted
 * for free play. Holes that lie horizontal in their print orientation are
 * teardrop shaped: run a 4 mm drill through them after printing.
 */

// ---------------------------------------------------------------- track
scale_mode = "3.5in";         // ["3.5in", "G"] which track the jigger is built for
g_scale    = scale_mode == "G";
assert(scale_mode == "3.5in" || scale_mode == "G", "scale_mode must be \"3.5in\" or \"G\"");
gauge = g_scale ? 45 : 88.9;  // G scale 45 mm, or 3.5"
k     = gauge / 88.9;         // scale from the 3.5" gauge design (1 for 3.5")

// ---------------------------------------------------------------- hardware
bolt_d          = 4.0;        // M4
bolt_clear_d    = 4.4;        // free-running clearance hole
bolt_tap_d      = 3.4;        // hole an M4 screw threads into (self-tapping in plastic)
bolt_head_d     = 7.0;        // M4 socket head cap screw
bolt_head_h     = 4.0;
nut_af          = 7.0;        // M4 nut, across flats
washer_d        = 9.0;        // M4 washer, outside diameter
retainer_washer_d = 12.0;     // M4 fender washer over the crank pin
nyloc_h         = 5.0;        // M4 nyloc nut height
retainer_len    = g_scale ? 10 : 12;         // crank pin retainer screw length
washer_h        = 0.8;

// Steel nuts pressed into the flywheel as weights (M6).
// 3.5": a full ring of 8 around the rim.
// G scale: the flywheel is too small for a full ring, so they sit in an arc on
// the side away from the crank pin, where they also counterbalance the crank
// pin and connecting bar.
weight_nut_af    = 10.0;
weight_nut_h     = 5.2;
weight_nut_count = g_scale ? -1 : 8;   // G scale: -1 = as many as fit in the arc
weight_wall      = 0.8;       // minimum plastic around the weight nut pockets (2 perimeters)

// ---------------------------------------------------------------- clearances
fit_clear   = 0.4;            // diametral clearance for printed pin in printed bore
side_gap    = 0.5;            // axial running gap between moving parts

// ---------------------------------------------------------------- linkage
// The crank pin must clear the axle bolt head counterbore, which holds crank_r
// at 8 mm; the whole linkage scales by k_link to keep the same motion.
k_link      = max(k, 0.8);
crank_r     = 10 * k_link;    // crank radius (crank axle -> crank pin)
beam_arm    = 28 * k_link;             // handle pivot -> connecting bar pin
rod_len     = 70 * k_link;             // connecting bar, center to center
pivot_rise  = 70 * k_link;             // handle pivot height above the crank axle
// The pivot sits beam_arm behind the axle, so the connecting bar is
// vertical when the handle is level. Shift with axle_x_trim to re-center the swing.
axle_x_trim = 0;
pivot_x     = -beam_arm + axle_x_trim;

// ---------------------------------------------------------------- frame
upright_t       = 8 * k;          // thickness of each upright (Y)
base_t          = 6 * k;          // base plate thickness
thrust_washer_h = 1.5 * k;        // raised washer on upright A that the flywheel runs on
thrust_washer_d = max(12 * k, bolt_clear_d + 4);   // min: wall round the M4 bolt
frame_boss_r    = 11 * k;         // upright material radius around pivot / axle
base_x_front    = 50 * k;         // base plate extends this far ahead of the axle (+X)
base_x_rear     = 50 * k;         // ... and this far behind the handle pivot (-X)
base_y          = gauge;      // base plate width across the track
base_mount_d    = bolt_clear_d;
base_mount_inset = 8 * k;     // mounting hole center from the base plate edges
frame_tail      = 20 * k;     // upright foot extends this far behind the pivot

// ---------------------------------------------------------------- crank / flywheel
flywheel_r      = 35 * k;
flywheel_t      = max(12 * k, 7.5);   // min: axle bolt head recess + crank pin retainer thread
crank_pin_d     = 8;          // printed crank pin, integral with the flywheel (holds the M4 retainer, not scaled)
crank_tap_depth = g_scale ? flywheel_t - 1.2 : 8;   // retainer tap hole depth into the flywheel
// V-groove around the rim for a rubber band drive to the axle.
// 45 deg flanks so it prints face up without support.
groove_depth    = 3 * k;
groove_bottom_w = 2 * k;          // flat at the bottom of the V
groove_wall     = 1.2;        // minimum plastic between groove and weight nut pockets
// Weight nut pockets sit midway between the axle bolt head recess and the groove.
// The pockets have flats facing the axle and the rim, so the inner limit is a flat
// (af / 2 from the center) and the outer limit is the two corners at +-30 deg.
weight_nut_pocket_af = weight_nut_af + 0.3;   // press fit
weight_nut_pocket_r  = weight_nut_pocket_af / cos(30) / 2;    // pocket corner radius
weight_nut_r_min = (bolt_head_d + 0.8) / 2 + weight_wall + weight_nut_pocket_af / 2;
weight_nut_r_max = sqrt(pow(flywheel_r - groove_depth - weight_wall, 2) - pow(weight_nut_pocket_r / 2, 2))
                   - weight_nut_pocket_af / 2;
weight_nut_pcd_r = g_scale
    ? (weight_nut_r_min + weight_nut_r_max) / 2
    : flywheel_r - groove_depth - groove_wall - weight_nut_pocket_r;   // 3.5": as far out as the groove allows

// ---------------------------------------------------------------- axle pulley
// Driven by a rubber band from the flywheel groove. Same V-groove profile.
axle_d          = 2;          // axle rod diameter (wheels and pulley)
axle_bore_d     = axle_d + 0.2;
pulley_ratio    = 2;          // axle turns per flywheel turn (per full handle cycle)
pulley_t        = flywheel_t;
pulley_r        = (flywheel_r - groove_depth) / pulley_ratio + groove_depth;
pulley_hub_d    = max(22 * k, 14);   // min: M3 grub screw + captive nut
pulley_hub_h    = max(10 * k, 9);    // min: M3 captive nut slot
// M3 grub screw locks the pulley to the axle, with a captive nut in the hub
grub_clear_d    = 3.4;
grub_nut_af     = 5.5;
grub_nut_h      = 2.4;
grub_len        = 6;          // M3 grub screw length, sits recessed in the hub

// ---------------------------------------------------------------- wheels
// Flanged wheels with tapered (triangular) spokes, hub to rim. Each spoke is an
// open triangle: two legs from the hub that meet at the rim.
// Profile scaled from the 3.5" gauge wheel. G scale track standards (NEM/LGB)
// use deeper flanges than this: check against your track.
wheel_count     = 4;
wheel_tread_d   = 3.75 * 25.4 * k;   // tread diameter at the flange root (> axle pulley OD)
wheel_w         = 9.5 * k;        // rim width, back face to front face
flange_h        = 2.5 * k;        // flange depth above the tread
flange_t        = 2.4 * k;        // flange thickness at the back face
tread_taper     = 1 / 20;     // tread cone, 1:20
wheel_play      = 1.0 * k;        // total sideways play of a wheelset between the rails
back_to_back    = gauge - 2 * flange_t - wheel_play;
wheel_chamfer   = 0.6 * k;    // 45 deg chamfer on the flange tip and front edge
rim_t           = 3.5 * k;        // radial thickness of the rim under the tread
spoke_count     = 8;
spoke_t         = max(5 * k, 3);   // spoke thickness (axial), centered in the rim width (min: 1.5 mm per printed half)
spoke_w_rim     = 3 * k;          // spoke width where it meets the rim (triangle tip)
spoke_leg_w     = max(2 * k, 1.2); // width of each leg around the open triangle; 0 = solid spokes (min: 3 perimeters)
spoke_w_hub     = g_scale ? 8.5 : 12;   // spoke width where it meets the hub (triangle base) (min: room for the opening)
wheel_hub_d     = g_scale ? 24 : 34;                // big hub gives the spokes more angle (min: M3 grub screw + captive nut)
wheel_hub_boss  = max(9 * k, 9);   // hub extends this far inboard of the flange face, for the grub screw (min: M3 captive nut slot)
// Hubcap and wheel nuts on the outside (front) face. Cosmetic: the hubcap covers
// the axle end (the bore is blind), and the nuts are raised hex bosses.
hubcap_d        = g_scale ? 13 : 22;          // hubcap diameter
hubcap_h        = g_scale ? 1.4 : 2.4;         // hubcap height above the front face
hubcap_chamfer  = g_scale ? 0.6 : 1.0;          // 45 deg chamfer on the hubcap top edge
wheel_nut_count = 6;
wheel_nut_af    = g_scale ? 2.8 : 4.0;         // wheel nut across flats
wheel_nut_h     = g_scale ? 0.9 : 1.4;         // wheel nut height above the front face
wheel_nut_r     = (wheel_hub_d / 2 + hubcap_d / 2) / 2;   // bolt circle radius: midway across the hub face
// The wheel prints as two halves split through the middle of the spokes, glued
// together. Short pieces of 1.75 mm filament in the hub line up the spokes.
dowel_d         = 1.75;       // filament dowel
dowel_hole_d    = dowel_d + 0.2;
dowel_depth     = min(3, wheel_w / 2 - 0.6);   // hole depth in each half
dowel_r         = (wheel_hub_d / 2 + (axle_d + 0.2) / 2) / 2;   // midway through the hub wall

// ---------------------------------------------------------------- connecting bar
rod_t           = max(5 * k, 3);          // thickness (Y)
rod_w           = 8 * k;          // body width
rod_big_wall    = max(4 * k, 2);          // wall around the big end (crank pin) bore
rod_small_wall  = max(4 * k, 2);          // wall around the small end (bolt) bore

// ---------------------------------------------------------------- handle
beam_t          = max(8 * k, 4);          // web thickness (Y)
beam_h          = max(12 * k, bolt_clear_d + 3.2);   // web depth (Z) (min: 1.6 mm under the pivot hole after the flat print base)
beam_half_len   = 75 * k;         // pivot -> handle grip center, each side
pivot_boss_r    = max(8 * k, bolt_clear_d / 2 + 2);   // min: wall round the M4 bolt
beam_pin_boss_r = max(6.5 * k, bolt_clear_d / 2 + 2);
grip_len        = gauge * 1.25;   // cross-grip length (Y)
grip_d          = 14 * k;

// ---------------------------------------------------------------- Y stack-up
// upright A | thrust washer | flywheel | gap | connecting bar | gap | handle web | ... | upright B
y_flywheel  = thrust_washer_h;                       // flywheel back face
y_rod       = y_flywheel + flywheel_t + side_gap;    // connecting bar near face
y_beam      = y_rod + rod_t + side_gap;              // handle web near face
frame_inner = y_beam + beam_t + 4 * k;                   // inner gap between uprights
y_center    = frame_inner / 2;

// ---------------------------------------------------------------- heights
axle_z      = base_t + flywheel_r + 6 * k;               // crank axle above the bed
pivot_z     = axle_z + pivot_rise;

// ---------------------------------------------------------------- printer
bed_x = 220;
bed_y = 220;
bed_z = 250;
