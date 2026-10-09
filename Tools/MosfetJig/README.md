# MOSFET and transistor soldering jig

A small alignment jig for soldering through-hole [`TO-92`](https://en.wikipedia.org/wiki/TO-92) and [`TO-220`](https://en.wikipedia.org/wiki/TO-220) components to a standard 2.54 mm pitch breadboard or strip of 2.54 mm header pins.

The jig holds the component bodies and leads in consistent positions while soldering. This is particularly useful when fitting several MOSFETs or transistors in a row, where keeping every device at the same height and orientation is otherwise fiddly.

## What it does

- Provides repeated positions on a 2.54 mm grid.
- Supports TO-220 packages using slots for the metal tabs.
- Supports TO-92 packages using round body pockets.
- Keeps the components aligned while their leads are soldered into a breadboard.
- Allows multiple rows of components to be prepared at once.

This is an assembly aid, not an electrical test fixture. It does not provide electrical isolation, pin identification, or a substitute for checking the component datasheet.

## Design details

The current model is laid out around these nominal dimensions:

- 2.54 mm pin/row pitch.
- 10 component positions per row for TO-220 parts.
- 9 component positions per row for TO-92 parts.
- 6 parallel rows.
- Approximately 15.24 mm row width and 97 mm overall row length.
- TO-220 tab slots approximately 12.8 mm wide, 1.5 mm thick, and 7 mm deep.
- TO-92 pockets approximately 5 mm in diameter and 4.6 mm deep.

Component packages and manufacturers vary. Check that the body, tab, and lead spacing of the parts being used match the jig before committing to a full print.

## Use

1. Print the jig from [`mosfet-jig.scad`](mosfet-jig.scad), or use the supplied [`mosfet-jig.stl`](renders/mosfet-jig.stl).
2. Insert the TO-92 or TO-220 components into the matching pockets or slots, keeping their marked faces and pin order consistent.
3. Place the component leads into the breadboard holes or into a temporary 2.54 mm pitch header arrangement.
4. Use the jig to hold the bodies at a consistent height and alignment while soldering.
5. Remove the jig after the solder joints have cooled, then inspect every joint and verify the pinout against the datasheet.

For repeated builds, populate one row at a time and avoid pressing the soldering iron against the printed plastic. The jig is intended to position parts during soldering, not to act as a heat shield.

## Printing notes

- Print flat on the base with the pockets and slots facing upward.
- A 0.2 mm layer height and three or more perimeters should be suitable for a typical FDM print.
- Use a material with a reasonable heat margin, such as PETG or ABS/ASA, if the jig will be close to recently soldered joints. PLA is suitable only when kept clear of the heat source.
- Supports should not be required for the simple pocket-and-slot geometry, but the exact result depends on the slicer and printer.
- Clean any stringing or first-layer elephant's foot from the pockets before inserting components.

## Customisation

The dimensions and counts are defined near the top of [`mosfet-jig.scad`](mosfet-jig.scad). Adjust the number of rows, number of component positions, package clearances, or overall size if a different component body or board layout is required. Keep the 2.54 mm pitch unchanged when the jig is being used directly with a standard breadboard.

## Status

This is a practical workshop jig intended for personal use and may require minor clearance adjustments for particular component brands, print settings, or breadboards. Always test-fit one component before printing a large batch or soldering valuable parts.
