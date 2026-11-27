# Hand Jigger - Bill of Materials

Stage 1 prototype (handle, connecting bar, crank/flywheel, frame, axle pulley).

Bolt lengths are calculated from `Hand-Jigger-Dimensions.scad`. If you change
the dimensions, render `Hand-Jigger.scad` and check the `BOM:` lines in the
console. They are the source of truth for this list.

## Nuts and bolts

| Qty | Item | Where |
|----:|------|-------|
| 1 | M4 x 60 socket head cap screw | Handle pivot |
| 2 | M4 x 25 socket head cap screw | Handle -> connecting bar pin; crank axle (head recessed in flywheel) |
| 1 | M4 x 12 socket head cap screw | Crank pin retainer (threads into flywheel) |
| 3 | M4 nyloc nut | Handle pivot, handle pin, crank axle |
| 5 | M4 flat washer | Handle pivot x2, handle pin x2, crank axle x1 |
| 1 | M4 fender washer, 12 mm OD | Crank pin retainer |
| 1 | M3 x 6 grub screw | Axle pulley |
| 1 | M3 hex nut | Axle pulley (captive in hub) |
| 8 | M6 hex nut | Flywheel weights (optional, press fit) |
| 4 | M4 bolt + nut, length to suit | Base mounting (optional) |

## Other

| Qty | Item | Notes |
|----:|------|-------|
| 1 | Rubber band / O-ring belt, ~3 mm section | Flywheel groove -> axle pulley |
| 1 | 8 mm axle rod | Length depends on the chassis |

## Notes

- Nyloc nuts on the pivots are adjusted for free play, not tightened.
- Holes printed horizontally (frame, handle, pulley grub screw) are teardrop
  shaped: run a 4 mm drill (3.5 mm for the grub screw) through them after printing.
