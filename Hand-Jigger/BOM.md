# Hand Jigger - Bill of Materials

Stage 1 prototype (handle, connecting bar, crank/flywheel, frame, axle pulley, 4 wheels).

The jigger builds for 3.5" gauge or G scale (45 mm) track. Set `scale_mode` in
`Hand-Jigger-Dimensions.scad` to `"3.5in"` (default) or `"G"`, or override it on
the command line: `openscad -D 'scale_mode="G"' Hand-Jigger.scad`. STLs for both
are in `Renders/` (3.5") and `Renders/G-Scale/`.

Bolt lengths are calculated from `Hand-Jigger-Dimensions.scad`. If you change
the dimensions, render `Hand-Jigger.scad` and check the `BOM:` lines in the
console. They are the source of truth for this list.

## Hardware (same for both scales)

| Qty | Item | Where |
|----:|------|-------|
| 3 | M4 nyloc nut | Handle pivot, handle pin, crank axle |
| 5 | M4 flat washer | Handle pivot x2, handle pin x2, crank axle x1 |
| 1 | M4 fender washer, 12 mm OD | Crank pin retainer |
| 5 | M3 x 6 grub screw | Axle pulley x1, wheels x4 |
| 5 | M3 hex nut | Axle pulley x1, wheels x4 (captive in hub) |
| 4 | M4 bolt + nut, length to suit | Base mounting (optional) |

## Hardware that depends on the scale

| Item | 3.5" gauge | G scale |
|------|-----------:|--------:|
| M4 socket head cap screw, handle pivot | 1 x 60 mm | 1 x 35 mm |
| M4 socket head cap screw, handle pin and crank axle | 2 x 25 mm | 2 x 16 mm |
| M4 socket head cap screw, crank pin retainer | 1 x 12 mm | 1 x 10 mm |
| M6 hex nut, flywheel weights (optional, press fit) | 8 (ring) | 3 (arc) |
| Rubber band / O-ring belt (flywheel groove -> axle pulley) | ~3 mm section | ~1.5 mm section |
| 2 mm axle rod, one driven (with pulley), one free | at least 103 mm long | at least 52 mm long |
| 1.75 mm filament, wheel half alignment dowels (8) | 6 mm long | 3.5 mm long |

The G scale flywheel is too small for a full ring of weight nuts, so 3 M6 nuts
sit in an arc opposite the crank pin, where they also counterbalance it. The
walls around them are thin (0.85 mm): press the nuts in gently.

Axle rod lengths include only the wheels: add the bearings.

## Other

| Qty | Item | Notes |
|----:|------|-------|
| - | Glue (CA, or epoxy) | Wheel halves |

## Notes

- Nyloc nuts on the pivots are adjusted for free play, not tightened.
- Wheels print as two halves, split faces down. Glue them with the filament
  dowels in the hub holes; slide them onto the axle while the glue sets to keep them concentric.
- Holes printed horizontally (frame, handle, pulley and wheel grub screws) are teardrop
  shaped: run a 4 mm drill (3.5 mm for the grub screws) through them after printing.
- G scale track standards (NEM/LGB) use deeper wheel flanges than this design:
  check against your track.
