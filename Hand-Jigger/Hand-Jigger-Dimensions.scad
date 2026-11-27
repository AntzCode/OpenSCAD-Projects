/**
 * Hand Jigger (pump trolley) - dimensions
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
gauge = 88.9;                 // 3.5" gauge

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
retainer_len    = 12;         // crank pin retainer screw length
washer_h        = 0.8;

// steel nuts pressed into the flywheel rim as weights (M6)
weight_nut_af    = 10.0;
weight_nut_h     = 5.2;
weight_nut_count = 8;

// ---------------------------------------------------------------- clearances
fit_clear   = 0.4;            // diametral clearance for printed pin in printed bore
side_gap    = 0.5;            // axial running gap between moving parts

// ---------------------------------------------------------------- linkage
crank_r     = 10;             // crank radius (crank axle -> crank pin)
beam_arm    = 28;             // handle pivot -> connecting bar pin
rod_len     = 70;             // connecting bar, center to center
pivot_rise  = 70;             // handle pivot height above the crank axle
// The pivot sits beam_arm behind the axle, so the connecting bar is
// vertical when the handle is level. Shift with axle_x_trim to re-center the swing.
axle_x_trim = 0;
pivot_x     = -beam_arm + axle_x_trim;

// ---------------------------------------------------------------- frame
upright_t       = 8;          // thickness of each upright (Y)
base_t          = 6;          // base plate thickness
thrust_washer_h = 1.5;        // raised washer on upright A that the flywheel runs on
thrust_washer_d = 12;
frame_boss_r    = 11;         // upright material radius around pivot / axle
base_x_front    = 50;         // base plate extends this far ahead of the axle (+X)
base_x_rear     = 50;         // ... and this far behind the handle pivot (-X)
base_y          = gauge;      // base plate width across the track
base_mount_d    = bolt_clear_d;

// ---------------------------------------------------------------- crank / flywheel
flywheel_r      = 35;
flywheel_t      = 12;
crank_pin_d     = 8;          // printed crank pin, integral with the flywheel
// V-groove around the rim for a rubber band drive to the axle.
// 45 deg flanks so it prints face up without support.
groove_depth    = 3;
groove_bottom_w = 2;          // flat at the bottom of the V
groove_wall     = 1.2;        // minimum plastic between groove and weight nut pockets
// weight nut pockets sit as far out as the groove allows
weight_nut_pocket_af = weight_nut_af + 0.3;   // press fit
weight_nut_pcd_r = flywheel_r - groove_depth - groove_wall - weight_nut_pocket_af / cos(30) / 2;

// ---------------------------------------------------------------- axle pulley
// Driven by a rubber band from the flywheel groove. Same V-groove profile.
axle_d          = 8;          // axle rod diameter
axle_bore_d     = axle_d + 0.2;
pulley_ratio    = 2;          // axle turns per flywheel turn (per full handle cycle)
pulley_t        = flywheel_t;
pulley_r        = (flywheel_r - groove_depth) / pulley_ratio + groove_depth;
pulley_hub_d    = 22;
pulley_hub_h    = 10;
// M3 grub screw locks the pulley to the axle, with a captive nut in the hub
grub_clear_d    = 3.4;
grub_nut_af     = 5.5;
grub_nut_h      = 2.4;
grub_len        = 6;          // M3 grub screw length, sits recessed in the hub

// ---------------------------------------------------------------- connecting bar
rod_t           = 5;          // thickness (Y)
rod_w           = 8;          // body width
rod_big_wall    = 4;          // wall around the big end (crank pin) bore
rod_small_wall  = 4;          // wall around the small end (bolt) bore

// ---------------------------------------------------------------- handle
beam_t          = 8;          // web thickness (Y)
beam_h          = 12;         // web depth (Z)
beam_half_len   = 75;         // pivot -> handle grip center, each side
pivot_boss_r    = 8;
beam_pin_boss_r = 6.5;
grip_len        = gauge * 1.25;   // cross-grip length (Y)
grip_d          = 14;

// ---------------------------------------------------------------- Y stack-up
// upright A | thrust washer | flywheel | gap | connecting bar | gap | handle web | ... | upright B
y_flywheel  = thrust_washer_h;                       // flywheel back face
y_rod       = y_flywheel + flywheel_t + side_gap;    // connecting bar near face
y_beam      = y_rod + rod_t + side_gap;              // handle web near face
frame_inner = y_beam + beam_t + 4;                   // inner gap between uprights
y_center    = frame_inner / 2;

// ---------------------------------------------------------------- heights
axle_z      = base_t + flywheel_r + 6;               // crank axle above the bed
pivot_z     = axle_z + pivot_rise;

// ---------------------------------------------------------------- printer
bed_x = 220;
bed_y = 220;
bed_z = 250;
