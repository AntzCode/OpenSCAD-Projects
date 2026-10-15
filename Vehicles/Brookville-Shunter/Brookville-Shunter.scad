/**
 * 3D model of the Brookville Shunter
 * Author: AntzCode Ltd
 * Version: 2.0.0
 * URL: https://github.com/AntzCode/OpenSCAD-Projects/Vehicles/Brookville-Shunter
 * License: GPLv3
 * 
 * This file has been converted from BOSL1 to BOSL2 library.
 * Conversion notes:
 *   - Library includes changed from BOSL/ to BOSL2/
 *   - Parameter 'fillet=' changed to 'rounding='
 *   - polyRound() helper function wraps BOSL2 round_corners() with automatic radius clamping
 */

//include <./libraries/BOSL2/std.scad>

include <./libraries/BOSL2-2.0.743/std.scad>


/*
 * polyRound Compatibility Function for BOSL2
 * Converts polyRound format [x, y, radius] to round_corners format
 * Handles radius scaling that BOSL2 round_corners requires to avoid assertion errors
 */
function polyRound(points, defaultRadius=0) = 
    let(
        pts = [for (p = points) [p[0], p[1]]],
        raw_radii = [for (p = points) len(p) > 2 ? p[2] : defaultRadius],
        // Scale radii to be valid for the path
        radii = [for (i = [0:len(pts)-1]) 
            let(
                p1 = pts[(i-1+len(pts)) % len(pts)],
                p2 = pts[i],
                p3 = pts[(i+1) % len(pts)],
                // Calculate minimum edge length adjacent to this point
                e1 = norm(p2 - p1),
                e2 = norm(p3 - p2),
                minEdge = min(e1, e2),
                // Clamp radius to be at most 1/3 of the smallest adjacent edge
                maxAllowed = minEdge / 3,
                r = raw_radii[i]
            )
            min(r, maxAllowed)
        ]
    )
    round_corners(pts, radius=radii);

function isModelScale() = modelSize == SCALE_3D_PRINT || modelSize == SCALE_25;

include <./libraries/pschatzmann-spring/pschatzmann-spring.scad>

// number of facets used to generate an arc
$fn = $preview ? 20 : 120;
$fa = 12; // Minimum angle for a fragment
$fs = 2;  // Minimum size of a fragment (in mm)


// asterisk hides it
// this is used to compare the model to a known size (eg: 300mm)
*translate([ 150, 0, 0 ])
{
	color("red") sphere(d = 300);
}

// constants for configuration
SCALE_FULL = "";
SCALE_7_INCH = 0;
SCALE_3D_PRINT = 1;
SCALE_25 = 2;
SCALE_5_INCH = 3;
PRINT_MODE_NO_TOLERANCE = 0;
PRINT_MODE_PRINTING_PLA_TOLERANCE = 1;
PRINT_MODE_MILLING_MS_TOLERANCE = 2;

/** 
* Choose a print mode (affects tolerances)
*/
// no changes - accurate measurements
// printMode = PRINT_MODE_NO_TOLERANCE;

// adjust with loose tolerances for PLA printing
printMode = PRINT_MODE_PRINTING_PLA_TOLERANCE;

// adjust with tight tolerances for CNC machining
// printMode = PRINT_MODE_MILLING_MS_TOLERANCE;

/**
* Choose a scale size
*/


if(false) {
    // wheel hole gauge
    translate([0, 162, 0])
    cube([150, 84.7, 33.6]);

    // chassis length gauge
    translate([0, 31, 0])
    cube([10, 528, 100]);

    // chassis width gauge
    translate([31, 0, 0])
    cube([293, 10, 100]);
}




// 1:8.4 (5 inch gauge mini rail)
// modelSize = SCALE_5_INCH;

// 1:4.5 (7.25 inch gauge mini rail)
modelSize = SCALE_7_INCH;

// 1:50 (3D print small shelf model)
// modelSize = SCALE_3D_PRINT;

// 1:25 (3d print for wind-up train)
// modelSize = SCALE_25;

// 1:1 (real-life full size model)
// modelSize = SCALE_FULL;

// prints calculated sizes to the console
showReportSizes = true;

/**
* Visibility of parts
*/
showCab =           true;
showNose =          true;
showChassis =       true;
showChassisTop =    true;
showChassisCorners = true;
showChassisCornerJigs = false;
showJournalAssemblies = true;
showWheels =        true;
showAxles =         true;
showAxleBearings =  true;
showBearingCapPlate = true;
showBearingCapBolts = true;
showBearingCapBoltHoles = true;
showPedestals =     true;
showPedestalBoltHoles = true;
showPedestalMountBrackets = true;
showPedestalMountBracketBoltHoles = true;
showJournalBlocks = true;
showJournalBlockBoltHoles = true;
showSuspensionSprings = true;
showSuspensionSpringHoles = true;
showCabFrame =      false ;
showNoseFrame =     true;
showChassisFrame =  false;
showFrontHitch =    false;
showRearHitch =     false;
showHitchChains =   true;
showWheels_LF = true;
showWheels_LR = true;
showWheels_RF = true;
showWheels_RR = true;
showJournalAssembly_LF = true;
showJournalAssembly_LR = true;
showJournalAssembly_RF = true;
showJournalAssembly_RR = true;
showChassisCornerJig_LF = true;
showChassisCornerJig_LR = false;
showChassisCornerJig_RF = false;
showChassisCornerJig_RR = false;



// set the nose to be solid or hollow
hollowNose = true;
hollowCab = true;
hollowChassis = true;
solidNosePipes = true;
attachAxlesToJournalBlock = true;

include <./Brookville-Shunter-Dimensions.scad>
use <./Brookville-Shunter-Dimensions.scad>

include <./Brookville-Shunter-1_25-ChassisProfile.scad>
use <./Brookville-Shunter-1_25-ChassisProfile.scad>

// building materials

// frame timber = 2x2 dressed
frameTimberWidth = 45;
frameTimberHeight = 45;
frameTimberColor = "SaddleBrown";

reportSize("Scale Factor 1:x", modelScale());
reportSize("Overall Height", wheelDiameter()/2 + wheelFlangeHeight()*2 + chassisHeight() + cabHeightCenter());
reportSize("Overall Width", cabWidth() + cabRoofOverhangSide * 2);
reportSize("Overall Length", chassisLength() + hitchBlockLength * 2 + hitchPointLength * 2 + hitchMountPlateThickness * 2);

reportSize("Chassis Width (overall)", chassisWidth());
reportSize("Chassis Length (overall)", chassisLength());
reportSize("Chassis Width (wall piece)", chassisWidth() - chassisCornerRadius()*2);
reportSize("Chassis Length (wall piece)", chassisLength() - chassisCornerRadius()*2);
reportSize("Chassis Height", chassisHeight());
reportSize("Chassis Clearance", wheelDiameter() / 2);
reportSize("Chassis Steel Thickness", chassisSteelThickness());

reportSize("Chassis Wheel Hole Height", wheelHoleHeight);
reportSize("Chassis Wheel Hole Width", wheelHoleWidth);

reportSize("Chassis Corner Radius", chassisCornerRadius());
reportSize("Chassis Corner Outer Length", (chassisCornerLength() + chassisSteelThickness()) * 2 - chassisCornerRadius() + (((2 * PI) * chassisCornerRadius()) / 4));

rearWheelHoleOffsetBack = rearAxleOffset() - wheelHoleWidth / 2;
frontWheelHoleOffsetBack = frontAxleOffset() - wheelHoleWidth / 2;
reportSize("Rear Wheel Hole Offset Back", rearWheelHoleOffsetBack);
reportSize("Front Wheel Hole Offset Back", frontWheelHoleOffsetBack);

reportSize("Hitch Overall Length", hitchBlockLength + hitchPointLength + hitchMountPlateThickness);
reportSize("Hitch Block Length", hitchBlockLength);
reportSize("Hitch Block Width", hitchBlockWidth);
reportSize("Hitch Block Height", hitchBlockHeight);
reportSize("Hitch Point Length", hitchPointLength);
reportSize("Hitch Point Thin Diameter", hitchPointDiameterSmall);
reportSize("Hitch Point Wide Diameter", hitchPointDiameterBig);
reportSize("Hitch Block Mount Plate Thickness", hitchMountPlateThickness);
reportSize("Hitch Block Mount Plate Width", hitchMountPlateWidth);
reportSize("Hitch Block Mount Plate Height", hitchMountPlateHeight);

reportSize("Cab Width", cabWidth());
reportSize("Cab Length", cabLength());
reportSize("Cab Height Centre", cabHeightCenter());
reportSize("Cab Height Sides", cabHeightSides());
reportSize("Cab Steel Thickness", cabSteelThickness());

reportSize("Cab Door Width", doorWidth);
reportSize("Cab Door Height", doorHeight);
reportSize("Cab Door Offset Back", doorOffsetBack);
reportSize("Cab Door Offset Bottom", doorOffsetBottom);
reportSize("Cab Door Window Width", doorWindowWidth);
reportSize("Cab Door Window Height", doorWindowHeight);
reportSize("Cab Door Window Offset Bottom", doorWindowOffsetBottom);
reportSize("Cab Door Window Corner Radius", doorWindowCornerRadius);

reportSize("Cab Side Window Width", leftWindowWidth);
reportSize("Cab Side Window Height", leftWindowHeight);
reportSize("Cab Side Window Offset Bottom", leftWindowOffsetBottom);
reportSize("Cab Side Window Offset Front", leftWindowOffsetFront);
reportSize("Cab Side Window Corner Radius", leftWindowCornerRadius);

reportSize("Cab Front-Side Window Width", frontSideWindowWidth);
reportSize("Cab Front-Side Window Height Short Edge", frontSideWindowHeightShort);
reportSize("Cab Front-Side Window Height Long Edge", frontSideWindowHeightLong);
reportSize("Cab Front-Side Window Offset Side", frontSideWindowOffsetSide);
reportSize("Cab Front-Side Window Offset Bottom", frontSideWindowOffsetBottom);
reportSize("Cab Front-Side Window Corner Radius", frontSideWindowCornerRadius);
reportSize("Cab Front-Centre Window Width", frontCenterWindowWidth);
reportSize("Cab Front-Centre Window Height", frontCenterWindowHeight);
reportSize("Cab Front-Centre Window Offset Bottom", frontCenterWindowOffsetBottom);
reportSize("Cab Front-Centre Window Corner Radius", frontCenterWindowCornerRadius);

reportSize("Nose Width", noseWidth());
reportSize("Nose Length", noseLength());
reportSize("Nose Height Center", noseHeightCenter());
reportSize("Nose Height Sides", noseHeightSides());
reportSize("Nose Steel Thickness", noseSteelThickness());

reportSize("Nose Door Width", noseDoorWidth);
reportSize("Nose Door Height", noseDoorHeight);
reportSize("Nose Door Window Width", noseDoorWindowHeight);
reportSize("Nose Door Window Height", noseDoorWindowHeight);
reportSize("Nose Door Window Offset Bottom", noseDoorWindowOffsetBottom);

reportSize("Nose Air Intake Offset Front", noseAirIntakeOffsetFront);
reportSize("Nose Air Intake Offset Right", noseAirIntakeOffsetRight);
reportSize("Nose Air Intake External Diameter", noseAirIntakeDiameter);
reportSize("Nose Air Intake Internal Diameter", noseAirIntakeDiameter - noseAirIntakeThickness*2);
reportSize("Nose Air Intake Thickness", noseAirIntakeThickness);
reportSize("Nose Air Intake Length", noseAirIntakeLength);
reportSize("Nose Air Intake Filter Housing Diameter", noseAirIntakeFilterHousingDiameter);
reportSize("Nose Air Intake Filter Housing Thickness", noseAirIntakeFilterHousingThickness);
reportSize("Nose Air Intake Filter Housing Offset Bottom", noseAirIntakeFilterHousingOffsetBottom);

reportSize("Nose Fuel Input Offset Front", noseFuelInputOffsetFront);
reportSize("Nose Fuel Input Offset Right", noseFuelInputOffsetRight);
reportSize("Nose Fuel Input External Diameter", noseFuelInputDiameter);
reportSize("Nose Fuel Input Internal Diameter", noseFuelInputDiameter- noseFuelInputThickness*2);
reportSize("Nose Fuel Input Thickness", noseFuelInputThickness);
reportSize("Nose Fuel Input Length", noseFuelInputLength);

reportSize("Nose Exhaust Offset Back", noseExhaustOffsetBack);
reportSize("Nose Exhaust Offset Left", noseExhaustOffsetLeft);
reportSize("Nose Exhaust External Diameter", noseExhaustDiameter);
reportSize("Nose Exhaust Internal Diameter", noseExhaustDiameter - noseExhaustThickness*2);
reportSize("Nose Exhaust Thickness", noseExhaustThickness);
reportSize("Nose Exhaust Length", noseExhaustLength);

reportSize("Wheel Diameter", wheelDiameter());
reportSize("Wheel Width", wheelWidth());
reportSize("Wheel Flange Height", wheelFlangeHeight());
reportSize("Wheel Flange Width", wheelFlangeWidth());
reportSize("Wheel Overall Width", wheelWidth() + wheelFlangeWidth());
reportSize("Wheel Overall Diameter", wheelDiameter() + wheelFlangeHeight()*2);
reportSize("Axle Diameter", axleDiameter());
reportSize("Rear Axle Offset (from chassis rear edge)", rearAxleOffset());
reportSize("Front Axle Offset (from chassis rear edge)", frontAxleOffset());

reportSize("Wheelbase (center to center)", frontAxleOffset() - rearAxleOffset());

// draw a donut (used for making hitch chains)
module donut(width, height) {
    rotate_extrude(convexity = 10) {
        translate([width/2 - height/2, 0, 0]) circle(r = height/2);
    }
}

// draw a half-donut (used for making hitch chains)
module half_donut(width, height) {
    difference() {
        union() {
            donut(width, height);
        }
        union() {
            translate([-width/2, 0, -height/2 -0.1]) {
                cube([width, width/2, height + 0.2]);
            }
        }
    }
}

// draw a chain link
module chain_link(length, width, height) {
    union() {
        translate([0, -length/2 + width/2, 0]) half_donut(width, height);
        translate([0, length/2 - width/2, 0]) rotate([180, 0, 0]) half_donut(width, height);
        translate([-width/2 + height/2, (length-width)/2 + 0.1, 0]) rotate([90, 0, 0]) cylinder( r = height/2, h = length -width +0.2);
        translate([width/2 - height/2, (length-width)/2 + 0.1, 0]) rotate([90, 0, 0]) cylinder( r = height/2, h = length -width +0.2);
    }
}

// draw the hook for the end of a chain
module chain_hook(length, width, height, degrees){
    translate([-width/2+height/2, -height, -height/8]){
        minkowski(){
            rotate([90, 0, 0]) cylinder(0.1,height/4);
            linear_extrude(height/4) polygon(polyRound([
                [width * 0, length * 0, width],
                [width * 0.15, length * 0.3, length/2],
                [width * -0.5, length * 0.9, length/2],
                [width * 0.5, length * 0.95, width/2],
                [width * 0.85, length * 0.8, length/2],
                [width * 0.8, length * 0.6, width/2],
                [width * 0.95, length * 0.3, 0],
                [width * 0.5, length * 0.75, height],
                [width * 0.2, length * 0.65, height],
                [width * 0.1, length * 0.6, height],
                [width * 0.6, length * 0.2, height],
                [width * 0.75, length * 0, width],
            ]));
        }
    }
}

// draw a chain
module chain(numberOfLinks, linkWidth, linkLength, linkThickness, hookWidth, hookLength, hookThickness){
    translate([0, linkLength/2, 0]){
        for(i = [0:numberOfLinks]){
            translate([0, (linkLength*i) - ((i > 0) ? linkThickness*2 * i : 0 ), 0]){
                rotate([0, (i%2 > 0) ? 0 : 90, 0]){
                    chain_link(linkLength, linkWidth, linkThickness);
                }
            }
        }
        translate([0, (linkLength * numberOfLinks) - ((numberOfLinks > 0) ? linkThickness*2 * numberOfLinks : 0 ) + linkThickness*2, 0]){
            rotate([0, ((numberOfLinks-1)%2 > 0) ? 0 : 90, 0]){
                chain_hook(hookLength, hookWidth, hookThickness);
            }
        }
    }
}

// print the computed size to the console
module reportSize(title, value){
    if(showReportSizes){
        echo(concat(title, value));
    }
}

// draw a louvre grille
module louvreGrill(width, height, louvreWidth, louvreThickness, louvreDistance, louvreAngle)
{
    numberOfLouvres = ceil(height / louvreDistance);
    for(i=[0:numberOfLouvres]){
        translate([louvreDistance*i, 0, 0]){
            rotate([0,0,louvreAngle]){
                cuboid([louvreThickness, louvreWidth, width]);
            }
        }
    }
}

// draw a flanged wheel
module flangedWheel(diameter, flangeHeight, flangeWidth, centerHoleDiameter)
{
    difference(){
        union(){
            color(wheelFlangeColor)
            cylinder(flangeWidth, d = diameter + flangeHeight * 2, center = false)
            {
            }
            translate([ 0, 0, flangeWidth ])
            {
                color(wheelColor)
                cylinder(wheelWidth() - flangeWidth, d = diameter, center = false);
            }
        }
        color(wheelColor)
        cylinder(wheelWidth(), d = centerHoleDiameter, center = false);
    }
}

// draw the 2D outline shape of the cab when looking front-on
module cabPolygon()
{
	archHeight = (cabHeightCenter() - (cabHeightSides() - cabCornerRadius));
	cabCenterRadius = (((cabWidth() / 2) * (cabWidth() / 2)) / archHeight) + archHeight;
	polygon(polyRound(
	    [
		    [ 0, 0, 0 ],                                              // left bottom
		    [ cabWidth(), 0, 0 ],                                       // right bottom
		    [ cabWidth(), cabHeightSides(), cabCornerRadius ],            // right side top
		    [ (cabWidth() / 4) * 3, cabHeightCenter(), cabCenterRadius ], // roof center
		    [ (cabWidth() / 4), cabHeightCenter(), cabCenterRadius ],     // roof center
		    [ 0, cabHeightSides(), cabCornerRadius ]                    // left side top
	    ],
	    10));
}

// draw the 2D outline shape of the cab roof when looking front-on
module cabRoofPolygon()
{
	archHeight = (cabHeightCenter() - (cabHeightSides() - cabCornerRadius));
	cabCenterRadius = (((cabWidth() / 2) * (cabWidth() / 2)) / archHeight) + archHeight;
    translate([-cabRoofOverhangSide, -cabHeightSides(), 0]) union(){
        difference(){
            // create the cab shape with overhang sides width added
            polygon(polyRound(
                [
                    [ 0, 0, 0 ],                                              // left bottom
                    [ cabWidth()+cabRoofOverhangSide*2, 0, 0 ],                 // right bottom
                    [ cabWidth()+cabRoofOverhangSide*2, cabHeightSides(), cabCornerRadius*3 ], // right side top
                    [ (cabWidth() / 4) * 3, cabHeightCenter(), cabCenterRadius ], // roof center
                    [ (cabWidth() / 4), cabHeightCenter(), cabCenterRadius ],     // roof center
                    [ 0, cabHeightSides(), cabCornerRadius*3 ]                  // left side top
                ],
                10));
            
            // carve out the shape to the cab steel thickness
            offset(delta = -cabSteelThickness() * 2) polygon(polyRound(
                [
                    [ 0, 0, 0 ],                                              // left bottom
                    [ cabWidth()+cabRoofOverhangSide*2, 0, 0 ],                 // right bottom
                    [ cabWidth()+cabRoofOverhangSide*2, cabHeightSides(), cabCornerRadius*3 ], // right side top
                    [ (cabWidth() / 4) * 3, cabHeightCenter(), cabCenterRadius ], // roof center
                    [ (cabWidth() / 4), cabHeightCenter(), cabCenterRadius ],     // roof center
                    [ 0, cabHeightSides(), cabCornerRadius*3 ]                  // left side top
                ],
                10));

            // cut out the non-roof cab shape
            translate([-cabRoofOverhangSide, 0, 0]){
                    polygon(polyRound([
                        [0, 0, 0],
                        [cabWidth() + cabRoofOverhangSide * 4, 0, 0],
                        [cabWidth() + cabRoofOverhangSide * 4, cabHeightSides() - cabCornerRadius, 0],
                        [0, cabHeightSides() - cabCornerRadius, 0]
                    ]));
                    square([cabWidth() + cabRoofOverhangSide*2 + cabSteelThickness()*4, cabHeightSides() - cabCornerRadius], false);
            }   
        }
    }
}

// draw the 2D outline shape of the nose when looking front-on
module nosePolygon()
{
	archHeight = (noseHeightCenter() - (noseHeightSides() - noseCornerRadius));
	noseCenterRadius = (((noseWidth() / 2) * (noseWidth() / 2)) / archHeight) + archHeight;
	polygon(polyRound(
	    [
		    [ 0, 0, 0 ],                                           // left bottom
		    [ noseWidth(), 0, 0 ],                                   // right bottom
		    [ noseWidth(), noseHeightSides(), noseCornerRadius ],      // right side top
		    [ (noseWidth() / 2), noseHeightCenter(), noseApexRadius ], // nose center
		    [ 0, noseHeightSides(), noseCornerRadius ]               // left side top
	    ],
	    10));
}

// draw a door for the nose
module noseDoor(side)
{
    union(){
        difference()
        {
            // draw a door panel
            color(noseDoorColor) cuboid([ noseDoorWidth, noseDoorHeight, noseSteelThickness() ], anchor=[-1, -1, -1])
            {
            }
            // cut a window
            translate([ (noseDoorWidth - noseDoorWindowWidth) / 2, noseDoorWindowOffsetBottom, 0 ])
            {
                cuboid([ noseDoorWindowWidth, noseDoorWindowHeight, noseSteelThickness() ], anchor=[-1, -1, -1]);
            }
        }

        // draw window border
        translate([
            noseDoorWidth/2 - noseDoorWindowWidth/2,
            noseDoorWindowOffsetBottom,
            noseDoorWindowThickness-noseDoorWindowProtrusionFront
        ]){
            rotate([-90,0,0]){
                difference(){
                    color(noseDoorWindowColor) cuboid([noseDoorWindowWidth, noseDoorWindowThickness, noseDoorWindowHeight], anchor=[-1, -1, -1]);
                    translate([noseDoorWindowBorderWidth, 0, noseDoorWindowBorderWidth]){
                        cuboid([noseDoorWindowWidth - noseDoorWindowBorderWidth*2, noseDoorWindowThickness, noseDoorWindowHeight - noseDoorWindowBorderWidth*2], anchor=[-1, -1, -1]);
                    }
                }
            }
        }

        // draw a window louvre
        translate([
            noseDoorWidth/2,
            noseDoorWindowOffsetBottom + noseDoorWindowBorderWidth + noseDoorWindowLouvreDistance,
            noseDoorWindowThickness/2
        ]){
            rotate([90,0,90]){
                color(noseDoorWindowColor) louvreGrill(noseDoorWindowWidth - noseDoorWindowBorderWidth*2, noseDoorWindowHeight - noseDoorWindowBorderWidth*2, noseDoorWindowLouvreWidth, noseDoorWindowLouvreThickness, noseDoorWindowLouvreDistance, noseDoorWindowLouvreAngle);
            }
        }

    }
}

module hitchBlock(){

    union(){

        // draw the mounting plate
        translate([hitchChainTagWidth, 0, 0]){
            color(hitchBlockColor) cuboid([hitchMountPlateWidth, hitchMountPlateThickness, hitchMountPlateHeight], anchor=[-1, -1, -1], rounding=hitchMountPlateCornerRadius);
        }

        // hitch-block brace plate
        hitchBlockOuter_pts = [
            [0, 0],
            [0, hitchChainTagWidth*2 + hitchMountPlateWidth - hitchMountPlateCornerRadius*2],
            [hitchChainTagLength/2, hitchChainTagWidth*2 + hitchMountPlateWidth - hitchMountPlateCornerRadius*2],
            [hitchChainTagLength, hitchChainTagWidth + hitchMountPlateWidth - hitchMountPlateCornerRadius*2],
            [hitchBlockLength + hitchMountPlateThickness - hitchMountPlateCornerRadius*2, hitchChainTagWidth + hitchMountPlateWidth - hitchMountPlateCornerRadius*2],
            [hitchBlockLength + hitchMountPlateThickness - hitchMountPlateCornerRadius*2, hitchChainTagWidth - hitchMountPlateCornerRadius*2],
            [hitchChainTagLength, hitchChainTagWidth + hitchMountPlateThickness - hitchMountPlateCornerRadius*2],
            [hitchChainTagLength/2, 0]
        ];
        hitchBlockOuter_radii = [0, hitchMountPlateCornerRadius, hitchMountPlateCornerRadius, hitchMountPlateCornerRadius, hitchMountPlateCornerRadius, hitchMountPlateCornerRadius, hitchMountPlateCornerRadius, hitchMountPlateCornerRadius];
        translate([hitchMountPlateWidth + hitchChainTagWidth*2, hitchBlockLength + hitchMountPlateThickness, hitchMountPlateHeight]){
            rotate([0, 180, 90]){
                color(hitchBlockColor) minkowski(){
                    sphere(hitchMountPlateCornerRadius*2);
                    linear_extrude(hitchMountPlateThickness - hitchMountPlateCornerRadius*2) polygon(polyRound([
                        [0, 0, 0],                                                                                                                                                                              // zero, corner
                        [0, hitchChainTagWidth*2 + hitchMountPlateWidth - hitchMountPlateCornerRadius*2, hitchMountPlateCornerRadius],                                                                          // front right corner
                        [hitchChainTagLength/2, hitchChainTagWidth*2 + hitchMountPlateWidth - hitchMountPlateCornerRadius*2, hitchMountPlateCornerRadius],                                                      // half the tag, begin diag
                        [hitchChainTagLength, hitchChainTagWidth + hitchMountPlateWidth - hitchMountPlateCornerRadius*2, hitchMountPlateCornerRadius],                                                          // end diag, begin straight right edge
                        [hitchBlockLength + hitchMountPlateThickness - hitchMountPlateCornerRadius*2, hitchChainTagWidth + hitchMountPlateWidth - hitchMountPlateCornerRadius*2, hitchMountPlateCornerRadius],  // rear-right corner
                        [hitchBlockLength + hitchMountPlateThickness - hitchMountPlateCornerRadius*2, hitchChainTagWidth - hitchMountPlateCornerRadius*2, hitchMountPlateCornerRadius],                         // rear-left corner
                        [hitchChainTagLength, hitchChainTagWidth + hitchMountPlateThickness - hitchMountPlateCornerRadius*2, hitchMountPlateCornerRadius],                                                      // left side begin diag
                        [hitchChainTagLength/2, 0, hitchMountPlateCornerRadius]                                                                                                                                 // left-most tag
                    ]));
                }
            }
        }

        // draw the block
        translate([((hitchMountPlateWidth + hitchChainTagWidth*2) - hitchBlockWidth) / 2, hitchMountPlateThickness, hitchMountPlateHeight - hitchBlockHeight/2]){
            color(hitchBlockColor) cuboid([hitchBlockWidth, hitchBlockLength, hitchBlockHeight], anchor=[-1, -1, -1], rounding=hitchBlockCornerRadius);
        }

        // left angle support
        leftAngleSupport_pts = [
            [0, 0],
            [0, hitchMountPlateHeight - hitchBlockHeight/2 - hitchMountPlateCornerRadius*2],
            [hitchBlockLength - hitchMountPlateCornerRadius*2, hitchMountPlateHeight - hitchBlockHeight/2 - hitchMountPlateCornerRadius*2]
        ];
        translate([hitchChainTagWidth + hitchMountPlateWidth/2 - hitchBlockWidth/2 + hitchMountPlateCornerRadius*2, hitchMountPlateThickness, 0]){
            rotate([90, 0, 90]){
                color(hitchBlockColor) minkowski(){
                    sphere(hitchMountPlateCornerRadius*2);
                    linear_extrude(hitchMountPlateThickness - hitchMountPlateCornerRadius*2) polygon(polyRound([
                        [0, 0, 0], // zero, corner
                        [0, hitchMountPlateHeight - hitchBlockHeight/2 - hitchMountPlateCornerRadius*2, 0],
                        [hitchBlockLength - hitchMountPlateCornerRadius*2, hitchMountPlateHeight - hitchBlockHeight/2 - hitchMountPlateCornerRadius*2, 0]
                    ]));
                }
            }
        }

        // right angle support
        rightAngleSupport_pts = [
            [0, 0],
            [0, hitchMountPlateHeight - hitchBlockHeight/2 - hitchMountPlateCornerRadius*2],
            [hitchBlockLength - hitchMountPlateCornerRadius*2, hitchMountPlateHeight - hitchBlockHeight/2 - hitchMountPlateCornerRadius*2]
        ];
        translate([hitchChainTagWidth + hitchMountPlateWidth/2 + hitchBlockWidth/2 - hitchMountPlateThickness, hitchMountPlateThickness, 0]){
            rotate([90, 0, 90]){
                color(hitchBlockColor) minkowski(){
                    sphere(hitchMountPlateCornerRadius*2);
                    linear_extrude(hitchMountPlateThickness - hitchMountPlateCornerRadius*2) polygon(polyRound([
                        [0, 0, 0], // zero, corner
                        [0, hitchMountPlateHeight - hitchBlockHeight/2 - hitchMountPlateCornerRadius*2, 0],
                        [hitchBlockLength - hitchMountPlateCornerRadius*2, hitchMountPlateHeight - hitchBlockHeight/2 - hitchMountPlateCornerRadius*2, 0]
                    ]));
                }
            }
        }

        // draw the hitch

        // calculate the height of the arch for the spherical shape of the hitch point contact face
        // where chord diameter = spherical radius and the chord diameter is known as hitchPointDiameterBig
        c = hitchPointDiameterBig;
        a = hitchPointDiameterBig / 2;
        b = sqrt(c * c - a * a);
        archHeight = (hitchPointDiameterBig - b);

        translate([hitchMountPlateWidth/2 + hitchChainTagWidth, hitchBlockLength, hitchMountPlateHeight]){
            rotate([-90, 0, 0]){
                color(hitchBlockColor) difference(){
                    // draw the solid hitch point
                    hitchPointProfile_pts = [
                        [0, 0],
                        [0, hitchPointDiameterSmall/2],
                        [hitchPointLength/4 * 3, hitchPointDiameterSmall/2 + hitchPointDiameterBig/2 / 4],
                        [hitchPointLength, hitchPointDiameterBig/2],
                        [hitchPointLength + archHeight, 0],
                        [hitchPointLength + archHeight - archHeight/10, 0]
                    ];
                    hitchPointProfile_radii = [0, 0, 200, 5, hitchNotchCornerRadius, 0];
                    rotate_extrude(angle=360){
                        rotate([0, 0, 90]){
                            polygon(polyRound([
                                [0, 0, 0],
                                [0, hitchPointDiameterSmall/2, 0],
                                // create a curvature in the cylinder:
                                [hitchPointLength/4 * 3, hitchPointDiameterSmall/2 + hitchPointDiameterBig/2 / 4, 200],
                                [hitchPointLength, hitchPointDiameterBig/2, 5],
                                [hitchPointLength + archHeight, 0, hitchNotchCornerRadius],
                                [hitchPointLength + archHeight - archHeight/10, 0, 0]
                            ]));
                        }
                    }
                    // cut the slot
                    translate([-hitchNotchWidth/2, -hitchNotchDepth, hitchPointLength-hitchNotchLength]){
                        cuboid([hitchNotchWidth, hitchNotchDepth, hitchNotchLength+archHeight], anchor=[-1, -1, -1], rounding=hitchNotchCornerRadius);
                    }
                }
            }
        }

        if(showHitchChains){
            // draw the left chain
            translate([0, hitchBlockLength - hitchChainTagLength / 4, hitchChainNumberOfLinks*hitchChainLength]){
                rotate([-90, 0, (hitchChainNumberOfLinks%2 > 0) ? 90 : 0 ]){
                    color(hitchChainColor) chain(hitchChainNumberOfLinks, hitchChainWidth, hitchChainLength, hitchChainThickness, hitchChainHookWidth, hitchChainHookLength, hitchChainHookThickness);
                }
            }

            // draw the right chain
            translate([hitchMountPlateWidth + hitchChainTagWidth * 2, hitchBlockLength - hitchChainTagLength / 4, hitchChainNumberOfLinks * hitchChainLength]){
                rotate([-90, 0, (hitchChainNumberOfLinks%2 > 0) ? -90 : 0 ]){
                    color(hitchChainColor) chain(hitchChainNumberOfLinks, hitchChainWidth, hitchChainLength, hitchChainThickness, hitchChainHookWidth, hitchChainHookLength, hitchChainHookThickness);
                }
            }
        }
    }
}




module drawPedestal() {

    _pedestalPrismoidOppositeLength = ((pedestalWidthTop()-pedestalWidth())/2);
    _pedestalPrismoidAdjacentLength = (pedestalHeight() + journalBlockSuspensionTravelDistance());
    _pedestalPrismoidHypotenuseLength = sqrt(_pedestalPrismoidOppositeLength*_pedestalPrismoidOppositeLength + _pedestalPrismoidAdjacentLength*_pedestalPrismoidAdjacentLength);

    render()
    translate([
        0, 
        -((pedestalWidth() - journalBlockWidth())/2), 
        pedestalOffsetZ()
    ]) {
        difference() {
            // create the block that will be milled into the pedestal bracket
            union() {
                *prismoid(size1=[pedestalThickness(), pedestalWidth()], size2=[pedestalThickness(), pedestalWidthTop()], h=pedestalHeight(), rounding=pedestalEdgeRadius(), anchor=[-1, -1, -1]);

                // simple cuboid
                *cuboid([pedestalThickness(), pedestalWidth(), pedestalHeight() + journalBlockSuspensionTravelDistance()], anchor=[-1, -1, -1], edges=EDGES_ALL, chamfer=3);
                
                // three piece cuboid
                
                // outer face
                cuboid([pedestalBraceThickness(), pedestalWidth(), pedestalHeight() + journalBlockSuspensionTravelDistance()], anchor=[-1, -1, -1], edges=EDGES_ALL, chamfer=pedestalBraceThickness()/6);

                // inner face
                translate([pedestalBraceThickness(), pedestalBraceDepth(), pedestalBraceDepth()])
                cuboid([pedestalThickness() - pedestalBraceThickness()*2, pedestalWidth() - pedestalBraceDepth() * 2, pedestalHeight() - pedestalBraceDepth() + journalBlockSuspensionTravelDistance()], anchor=[-1, -1, -1], edges=EDGES_ALL, chamfer=0);

                // center block
                translate([pedestalThickness() - pedestalBraceThickness(), 0, 0])
                cuboid([pedestalBraceThickness(), pedestalWidth(), pedestalHeight() + journalBlockSuspensionTravelDistance()], anchor=[-1, -1, -1], edges=EDGES_ALL, chamfer=pedestalBraceThickness()/6);
                
                // right top wedge
                *translate([pedestalThickness(), 0, pedestalHeight() + journalBlockSuspensionTravelDistance()])
                rotate([180, 90, 0])
                linear_extrude(height=pedestalThickness()) 
                polygon(points=[[0, 0], [0, (pedestalWidthTop() - pedestalWidth())/2], [pedestalHeight() - pedestalCornerRadius() + journalBlockSuspensionTravelDistance(), 0]], paths=[[0, 1, 2]]);

                // left top wedge
                *translate([0, pedestalWidth(), pedestalHeight() + journalBlockSuspensionTravelDistance()])
                rotate([0, 90, 0])
                linear_extrude(height=pedestalThickness()) 
                polygon(points=[
                    [0, 0], 
                    [0, (pedestalWidthTop() - pedestalWidth())/2],
                    [pedestalHeight() - pedestalCornerRadius() + journalBlockSuspensionTravelDistance(), 0]
                ], paths=[[0, 1, 2]]);
            }

            // create the block that is subtracted for the journal block
            translate([0, (pedestalWidth() - journalBlockWidth())/2 - tolerance()/2, pedestalCutoutOffsetZ()]) 
            cuboid([ pedestalThickness(), journalBlockWidth() + tolerance(), journalBlockHeight() + journalBlockSuspensionTravelDistance()],  anchor=[-1, -1, -1]); 
            
            // round-off the bottom-left corner
            *translate([pedestalThickness()/2, pedestalWidth() - pedestalCornerRadius(), pedestalCornerRadius()]) 
            rotate([90, 0, 0]) difference() {
                color("blue")
                cuboid([pedestalThickness(), pedestalCornerRadius() * 2, pedestalCornerRadius() * 2]);
                color("green")
                translate([-pedestalThickness()/2, 0, 0]) rotate([0, 90, 0]) cylinder(pedestalThickness(), d=pedestalCornerRadius() * 2, center=false);
                translate([0, pedestalCornerRadius()/2, 0]) cuboid([pedestalThickness(), pedestalCornerRadius(), pedestalCornerRadius() * 2]);
                translate([0, 0, pedestalCornerRadius()/2]) cuboid([pedestalThickness(), pedestalCornerRadius() * 2, pedestalCornerRadius()]);
            }
            
            // round-off the bottom-right corner
            *translate([pedestalThickness()/2, pedestalCornerRadius(), pedestalCornerRadius()]) 
            difference() {
                // color("blue")
                cuboid([pedestalThickness(), pedestalCornerRadius() * 2, pedestalCornerRadius() * 2]);
                // color("green")
                translate([-pedestalThickness()/2, 0, 0]) rotate([0, 90, 0]) cylinder(pedestalThickness(), d=pedestalCornerRadius() * 2, center=false);
                translate([0, pedestalCornerRadius()/2, 0]) cuboid([pedestalThickness(), pedestalCornerRadius(), pedestalCornerRadius() * 2]);
                translate([0, 0, pedestalCornerRadius()/2]) cuboid([pedestalThickness(), pedestalCornerRadius() * 2, pedestalCornerRadius()]);
            }

            // bolt holes for attaching to chassis mount
            if(showPedestalBoltHoles) {
                _pedestalBoltHolesJournalBlockCenter = ((pedestalWidth() - journalBlockWidth())/2 + journalBlockWidth()/2);
                // Inner Bolt Hole Left
                translate([pedestalThickness() / 2, _pedestalBoltHolesJournalBlockCenter + pedestalBoltHoleSpacing() / 2, (pedestalHeight() + journalBlockSuspensionTravelDistance())-pedestalBoltHoleDepth()]) 
                cylinder(pedestalBoltHoleDepth(), d=pedestalBoltHoleDiameter(), center=false);

                // Outer Bolt Hole Left
                translate([pedestalThickness() / 2, _pedestalBoltHolesJournalBlockCenter + pedestalOuterBoltHoleSpacing() / 2, (pedestalHeight() + journalBlockSuspensionTravelDistance())-pedestalOuterBoltHoleDepth()]) 
                cylinder(pedestalBoltHoleDepth(), d=pedestalBoltHoleDiameter(), center=false);

                
                // Inner Bolt Hole Right
                translate([pedestalThickness() / 2, _pedestalBoltHolesJournalBlockCenter - pedestalBoltHoleSpacing() / 2, (pedestalHeight() + journalBlockSuspensionTravelDistance())-pedestalBoltHoleDepth()]) 
                cylinder(pedestalBoltHoleDepth(), d=pedestalBoltHoleDiameter(), center=false);
                
                // Outer Bolt Hole Right
                translate([pedestalThickness() / 2, _pedestalBoltHolesJournalBlockCenter - pedestalOuterBoltHoleSpacing() / 2, (pedestalHeight() + journalBlockSuspensionTravelDistance())-pedestalOuterBoltHoleDepth()]) 
                cylinder(pedestalBoltHoleDepth(), d=pedestalBoltHoleDiameter(), center=false);
                
            }

        }

        // SLIDE RAILS FOR SUSPENSION

        // Channel left
        translate([pedestalThickness() / 2 - journalBlockChannelWidth()/2, (pedestalWidth() - journalBlockWidth())/2 - tolerance()/2, pedestalCutoutOffsetZ()]) 
        cuboid([journalBlockChannelHeight(), journalBlockChannelWidth(), journalBlockHeight() + journalBlockSuspensionTravelDistance()], anchor=[-1, -1, -1], edges=EDGES_ALL);
        
        // Channel right
        translate([pedestalThickness() / 2 - journalBlockChannelWidth()/2, pedestalWidth() - ((pedestalWidth() - journalBlockWidth())/2 - tolerance()/2 + journalBlockChannelHeight()), pedestalCutoutOffsetZ()]) 
        cuboid([journalBlockChannelHeight(), journalBlockChannelWidth(), journalBlockHeight() + journalBlockSuspensionTravelDistance()], anchor=[-1, -1, -1], edges=EDGES_ALL);
    }
    

}

module journalAssembly(){

    // PEDESTAL
    if(showPedestals) {
        color(pedestalColor)
        drawPedestal();
    }

    difference(){ 

        // JOURNAL BLOCK
        translate([0, 0, journalBlockOffsetZ()]){
            rotate([90,0,90]){

                if(showJournalBlocks) {

                    color(journalBlockColor) 
                    difference() {
                        // start with a cube
                        cuboid([journalBlockWidth(), journalBlockHeight(), journalBlockThickness()],  anchor=[-1, -1, -1], edges=EDGES_ALL);
                        
                        // Carve out space for the roller bearing 
                        translate([journalBlockWidth()/2, journalBlockHeight()/2, 0])
                        cylinder(journalBlockBearingHeight() + tolerance(), d=journalBlockBearingOuterDiameter() + tolerance(),  center=false);

                        // hole for the axle to go through
                        // @TODO: this needs a proper seal design, or some way that is better than hard-coding a tolerance
                        translate([journalBlockWidth()/2, journalBlockHeight()/2, 0])
                        cylinder(journalBlockThickness(), d=journalBlockBearingInnerDiameter() + 8 / modelScale(), center=false);

                        // Suspension guide rail - channel left
                        translate([journalBlockWidth() - journalBlockChannelHeight(), 0, journalBlockThickness()/2 - journalBlockChannelWidth()/2 - tolerance()/2]) 
                        cuboid([journalBlockChannelHeight(), journalBlockHeight(), journalBlockChannelWidth() + tolerance()], anchor=[-1, -1, -1]);
                        
                        // Suspension guide rail - channel right
                        translate([0, 0, journalBlockThickness()/2 - journalBlockChannelWidth()/2 - tolerance()/2]) 
                        cuboid([journalBlockChannelHeight(), journalBlockHeight(), journalBlockChannelWidth() + tolerance()], anchor=[-1, -1, -1]);

                        // spring hole left
                        if(showSuspensionSpringHoles && !isModelScale())
                        translate([
                            journalBlockWidth() - journalBlockSuspensionSpringHoleDiameter()/2 - journalBlockChannelHeight() - journalBlockSuspensionSpringHoleOffset(), 
                            journalBlockHeight() + 0.0001, 
                            journalBlockThickness() / 2
                        ]) 
                        rotate([90, 0, 0]) 
                        cylinder(journalBlockSuspensionSpringHoleDepth(), d=journalBlockSuspensionSpringHoleDiameter() + tolerance(), center=false);

                        // spring hole right
                        if(showSuspensionSpringHoles && !isModelScale())
                        translate([
                            journalBlockSuspensionSpringHoleDiameter()/2 + journalBlockChannelHeight() + journalBlockSuspensionSpringHoleOffset(), 
                            journalBlockHeight() + 0.0001, 
                            journalBlockThickness() / 2
                        ]) 
                        rotate([90, 0, 0]) 
                        cylinder(journalBlockSuspensionSpringHoleDepth(), d=journalBlockSuspensionSpringHoleDiameter() + tolerance(), center=false);

                        // BOLT HOLES FOR BEARING CAP
                        if(showJournalBlockBoltHoles) {

                            // drill the holes (will be tapped for the bearing cap bolts to screw into)
                            color(bearingCapBoltColor)
                            translate([journalBlockWidth()/2, journalBlockHeight()/2, 0])
                            for(i=[0:60:360]){
                                rotate(i, [0, 0, 1]){
                                    translate([bearingCapPlateDiameter()/2 - (bearingCapBoltOffsetOuterEdge() + bearingCapBoltSize()), 0, 0]){
                                        
                                        // draw a bolt hole
                                        translate([
                                            0, 
                                            0,
                                            -(bearingCapPlateThickness())
                                        ]){
                                            cylinder(d=journalBlockBearingCapBoltHoleDiameter(), h=bearingCapBoltThickness() + bearingCapBoltWasherThickness() + bearingCapPlateThickness() + journalBlockThickness(), center=false);
                                        }
                                    }
                                }
                            } // end for
                        }
                    }
                }

                // WHEEL BEARING
                if(showAxleBearings && !isModelScale()) {
                    // Draw a bearing
                    translate([journalBlockWidth()/2, journalBlockHeight()/2, 0]) union(){
                        // outer ring
                        color(journalBlockBearingRingColor)
                        difference(){
                            cylinder(journalBlockBearingHeight(), d=journalBlockBearingOuterDiameter());
                            cylinder(journalBlockBearingHeight(), d=(journalBlockBearingOuterDiameter() - journalBlockBearingOuterThickness()*2));
                        }

                        // seal
                        color(journalBlockBearingSealColor)
                        difference(){
                            cylinder(journalBlockBearingHeight(), d=(journalBlockBearingOuterDiameter() - journalBlockBearingOuterThickness()*2));
                            cylinder(journalBlockBearingHeight(), d=(journalBlockBearingInnerDiameter() + journalBlockBearingInnerThickness()*2));
                        }

                        // inner ring
                        color(journalBlockBearingRingColor)
                        difference(){
                            cylinder(journalBlockBearingHeight(), d=(journalBlockBearingInnerDiameter() + journalBlockBearingInnerThickness()*2));
                            cylinder(journalBlockBearingHeight(), d=journalBlockBearingInnerDiameter(), center=false);
                        }
                    }
                }

                // SUSPENSION SPRINGS
                if(showSuspensionSprings) {
                    // spring left
                    color(journalBlockSuspensionSpringColor)
                    translate([
                        journalBlockWidth() - journalBlockSuspensionSpringHoleDiameter()/2 - journalBlockChannelHeight() - journalBlockSuspensionSpringHoleOffset(), 
                        (journalBlockHeight()) + journalBlockSuspensionTravelDistance() - (journalBlockSuspensionSpringWireDiameter()/2), 
                        journalBlockThickness() / 2
                    ]) 
                    rotate([90, 0, 0]) 
                    spring3D(d=journalBlockSuspensionSpringHoleDiameter() - journalBlockSuspensionSpringWireDiameter(), height=journalBlockSuspensionSpringHoleDepth(), windings=journalBlockSuspensionSpringHoleDepth()/journalBlockSuspensionSpringWindingsRate(), flatStart=true, flatEnd=true, wireDiameter=journalBlockSuspensionSpringWireDiameter(), fn=12);

                    // spring right
                    color(journalBlockSuspensionSpringColor)
                    translate([
                        journalBlockSuspensionSpringHoleDiameter()/2 + journalBlockChannelHeight() + journalBlockSuspensionSpringHoleOffset(), 
                        (journalBlockHeight()) + journalBlockSuspensionTravelDistance() - (journalBlockSuspensionSpringWireDiameter()/2), 
                        journalBlockThickness() / 2
                    ]) 
                    rotate([90, 0, 0]) 
                    spring3D(d=journalBlockSuspensionSpringHoleDiameter() - journalBlockSuspensionSpringWireDiameter(), height=journalBlockSuspensionSpringHoleDepth(), windings=journalBlockSuspensionSpringHoleDepth()/journalBlockSuspensionSpringWindingsRate(), flatStart=true, flatEnd=true, wireDiameter=journalBlockSuspensionSpringWireDiameter(), fn=12);
                }


                // BEARING CAPS
                if(showBearingCapPlate) {

                    difference() {

                        translate([0, 0, 0])
                        union() {
                            // create a rounded centre cap 
                            color(bearingCapCenterColor)
                            translate([journalBlockWidth()/2, journalBlockHeight()/2, -(bearingCapProtrusion())])
                            hull() {
                                cylinder(bearingCapProtrusion(), d=bearingCapDiameter(), center=false);
                                translate([0, 0, 0]){
                                    rotate([0, 0, 0]){
                                        rotate_extrude(angle=360) translate([bearingCapDiameter()/2 - bearingCapCornerRadius(), -bearingCapCornerRadius(), 0]) circle(r=bearingCapCornerRadius());
                                    }
                                }
                            }
                            
                            // create the disc
                            color(bearingCapColor)
                            translate([journalBlockWidth()/2, journalBlockHeight()/2, -bearingCapPlateThickness()])
                            cyl(l=bearingCapPlateThickness(), d=bearingCapPlateDiameter(), rounding1=bearingCapPlateRoundness(), anchor=[0,0,-1]);
                            
                            if(showBearingCapBolts && !isModelScale()){

                                // draw the bolts
                                
                                translate([journalBlockWidth()/2, journalBlockHeight()/2, 0])
                                for(i=[0:60:360]){
                                    rotate(i, [0, 0, 1]){
                                        translate([bearingCapPlateDiameter()/2 - (bearingCapBoltOffsetOuterEdge() + bearingCapBoltSize()), 0, 0]){
                                            // draw a bolt head
                                            translate([
                                                0, 
                                                0,
                                                -(bearingCapBoltThickness() + bearingCapBoltWasherThickness() + bearingCapPlateThickness())
                                            ]){
                                                color(bearingCapBoltColor)
                                                cylinder(d=bearingCapBoltSize(), h=bearingCapBoltThickness() + bearingCapBoltWasherThickness(), $fn=6, center=false);
                                            }

                                            // draw a washer under the bolt head
                                            translate([
                                                0, 
                                                0,
                                                -(bearingCapBoltWasherThickness() + bearingCapPlateThickness())
                                            ]){
                                                color(bearingCapBoltWasherColor)
                                                cylinder(d=bearingCapBoltWasherDiameter(), h=bearingCapBoltWasherThickness(), center=false);
                                            }

                                            // draw a bolt
                                            translate([
                                                0, 
                                                0,
                                                -(bearingCapPlateThickness())
                                            ]){
                                                cylinder(d=bearingCapBoltDiameter(), h=bearingCapBoltLength(), center=false);
                                            }
                                        }
                                    }
                                } // end for

                            }
                        }

                        if(showBearingCapBoltHoles && !isModelScale()) {
                            // draw the bolts
                            translate([journalBlockWidth()/2, journalBlockHeight()/2, 0])
                            for(i=[0:60:360]) {
                                // draw a bolt
                                color(bearingCapBoltColor)
                                rotate(i, [0, 0, 1])
                                translate([bearingCapPlateDiameter()/2 - (bearingCapBoltOffsetOuterEdge() + bearingCapBoltSize()), 0, 0])
                                translate([0, 0, -(bearingCapPlateThickness())])
                                cylinder(d=bearingCapBoltDiameter(), h=bearingCapBoltLength(), center=false);
                            } // end for
                        }

                    }
                }
            }
        }
    }
    
}


// draw chassis frame
if (showChassisFrame) union() {

	// left frame
    chassisLeftFrameLength = chassisLength() - chassisSteelThickness() * 2;
    reportSize("Chassis Left Frame Length", chassisLeftFrameLength);

	translate([ chassisSteelThickness(), chassisSteelThickness(), 0 ])
	color(frameTimberColor) cube([ frameTimberHeight, chassisLeftFrameLength, frameTimberWidth ]);
	

	// right frame
    chassisRightFrameLength = chassisWidth() - frameTimberHeight - chassisSteelThickness();
    reportSize("Chassis Right Frame Length", chassisRightFrameLength);

	translate([chassisRightFrameLength, chassisSteelThickness(), 0 ])
	color(frameTimberColor) cube([ frameTimberHeight, chassisLength() - chassisSteelThickness() * 2, frameTimberWidth ]);
	

	// rear frame
    chassisRearFrameLength = frameTimberHeight + chassisSteelThickness();
    reportSize("Chassis Rear Frame Length", chassisRearFrameLength);

	translate([ chassisRearFrameLength, chassisSteelThickness(), 0 ])
	color(frameTimberColor) cube([ chassisWidth() - frameTimberHeight * 2 - chassisSteelThickness() * 2, frameTimberHeight, frameTimberWidth ]);
	

	// front frame
    chassisFrontFrameLength = chassisWidth() - frameTimberHeight * 2 - chassisSteelThickness() * 2;
    reportSize("Chassis Front Frame Length", chassisFrontFrameLength);

	translate([ frameTimberHeight + chassisSteelThickness(), chassisLength() - frameTimberHeight - chassisSteelThickness(), 0 ])
	color(frameTimberColor) cube([chassisFrontFrameLength, frameTimberHeight, frameTimberWidth ]);

}

module angleIron(width, height, thickness, length) {
    // Define the 2D cross-section points of the angle
    angle_profile = [
        [0, 0],
        [width, 0],
        [width, thickness],
        [thickness, thickness],
        [thickness, height],
        [0, height]
    ];

    // Extrude the 2D profile into a 3D object
    linear_extrude(height = length) {
        polygon(angle_profile);
    }
}

module drawChassis(){

// CHASSIS CORNERS
if(showChassisCorners) {
    render() difference() {
        union() {
            // left rear

            if(!isModelScale())
            drawChassisCorner();
            
            // right rear
            if(!isModelScale())
            translate([chassisWidth(), 0, 0])
            rotate([0, 0, 90])
            drawChassisCorner();
            
            // right front
            if(!isModelScale())
            translate([chassisWidth(), chassisLength(), 0])
            rotate([0, 0, 180])
            drawChassisCorner();
            
            // left front
            if(!isModelScale())
            translate([0, chassisLength(), 0])
            rotate([0, 0, 270])
            drawChassisCorner();
        }

        if(hollowChassis) {
            // hollow-out the chassis
            if(chassisCornerRadius() > 0 && !isModelScale()) {
                color(chassisCornerColor)
                translate([0, 0, 0]) cuboid([ chassisWidth(), chassisLength(), chassisHeight()], anchor=[-1, -1, -1], rounding=chassisCornerRadius(), edges=[[0,0,0,0], [0,0,0,0], [1,1,1,1]]);
            } else {
                color(chassisCornerColor)
                translate([0, 0, 0]) cuboid([ chassisWidth(), chassisLength(), chassisHeight()], anchor=[-1, -1, -1]);
            }
        }
        
    }
}

if(showChassisCornerJigs) {

    // left rear
    if(showChassisCornerJig_LR)
    render()
    translate([0, 0, 0])
    rotate([0, 0, 0])
    drawChassisCornerJig();

    // right rear
    if(showChassisCornerJig_RR)
    render()
    translate([chassisWidth(), 0, 0])
    rotate([0, 0, 90])
    drawChassisCornerJig();

    // left front
    if(showChassisCornerJig_LF)
    render()
    translate([0, chassisLength(), 0])
    rotate([0, 0, 270])
    drawChassisCornerJig();

    // right front
    if(showChassisCornerJig_RF)
    render()
    translate([chassisWidth(), chassisLength(), 0])
    rotate([0, 0, 180])
    drawChassisCornerJig();

}

// draw chassis
if(showChassis) {

    // CHASSIS SIDES
    color(chassisColor)
    render() difference() {
        union() {
            // front side
            translate([chassisCornerRadius(), 0, 0])
            cuboid([chassisWidth() - chassisCornerRadius()*2, chassisSteelThickness(), chassisHeight()], anchor=[-1, -1, -1]);

            // rear side
            translate([chassisCornerRadius(), chassisLength() - chassisSteelThickness(), 0])
            cuboid([chassisWidth() - chassisCornerRadius()*2, chassisSteelThickness(), chassisHeight()], anchor=[-1, -1, -1]);

            // right side
            translate([0, chassisCornerRadius(), 0])
            cuboid([chassisSteelThickness(), chassisLength() - chassisCornerRadius()*2, chassisHeight()], anchor=[-1, -1, -1]);

            // left side
            translate([chassisWidth() - chassisSteelThickness(), chassisCornerRadius(), 0])
            cuboid([chassisSteelThickness(), chassisLength() - chassisCornerRadius()*2, chassisHeight()], anchor=[-1, -1, -1]);

        }

        // draw wheel holes
        color(chassisColor, alpha = 1) translate([ 0, rearWheelHoleOffsetBack, 0 ])
        cube([ chassisWidth(), wheelHoleWidth, wheelHoleHeight ]);

        // draw wheel holes
        color(chassisColor, alpha = 1) translate([ 0, frontWheelHoleOffsetBack, 0 ])
        cube([ chassisWidth(), wheelHoleWidth, wheelHoleHeight ]);

    }

    // CHASSIS TOP
    if(showChassisTop)
    color(chassisColor)
    render() difference() {
        translate([0, 0, chassisHeight() - chassisSteelThickness()])
        cuboid([chassisWidth(), chassisLength(), chassisSteelThickness()], anchor=[-1, -1, -1]);

        translate([chassisCornerRadius(), chassisCornerRadius(), chassisHeight() - chassisSteelThickness()])
        difference() {
            translate([-chassisCornerRadius(), -chassisCornerRadius(), 0])
            cuboid([chassisCornerRadius()*2, chassisCornerRadius()*2, chassisSteelThickness()], anchor=[-1, -1, -1]);
            cylinder(chassisSteelThickness(), r=chassisCornerRadius(), center=false);
            translate([0, -chassisCornerRadius(), 0])
            cuboid([chassisCornerRadius(), chassisCornerRadius()*2, chassisSteelThickness()], anchor=[-1, -1, -1]);
            translate([-chassisCornerRadius(), 0, 0])
            cuboid([chassisCornerRadius()*2, chassisCornerRadius(), chassisSteelThickness()], anchor=[-1, -1, -1]);
        }

        translate([chassisWidth(), 0, 0])
        rotate([0, 0, 90])
        translate([chassisCornerRadius(), chassisCornerRadius(), chassisHeight() - chassisSteelThickness()])
        difference() {
            translate([-chassisCornerRadius(), -chassisCornerRadius(), 0])
            cuboid([chassisCornerRadius()*2, chassisCornerRadius()*2, chassisSteelThickness()], anchor=[-1, -1, -1]);
            cylinder(chassisSteelThickness(), r=chassisCornerRadius(), center=false);
            translate([0, -chassisCornerRadius(), 0])
            cuboid([chassisCornerRadius(), chassisCornerRadius()*2, chassisSteelThickness()], anchor=[-1, -1, -1]);
            translate([-chassisCornerRadius(), 0, 0])
            cuboid([chassisCornerRadius()*2, chassisCornerRadius(), chassisSteelThickness()], anchor=[-1, -1, -1]);
        }

        translate([chassisWidth(), chassisLength(), 0])
        rotate([0, 0, 180])
        translate([chassisCornerRadius(), chassisCornerRadius(), chassisHeight() - chassisSteelThickness()])
        difference() {
            translate([-chassisCornerRadius(), -chassisCornerRadius(), 0])
            cuboid([chassisCornerRadius()*2, chassisCornerRadius()*2, chassisSteelThickness()], anchor=[-1, -1, -1]);
            cylinder(chassisSteelThickness(), r=chassisCornerRadius(), center=false);
            translate([0, -chassisCornerRadius(), 0])
            cuboid([chassisCornerRadius(), chassisCornerRadius()*2, chassisSteelThickness()], anchor=[-1, -1, -1]);
            translate([-chassisCornerRadius(), 0, 0])
            cuboid([chassisCornerRadius()*2, chassisCornerRadius(), chassisSteelThickness()], anchor=[-1, -1, -1]);
        }

        translate([0, chassisLength(), 0])
        rotate([0, 0, 270])
        translate([chassisCornerRadius(), chassisCornerRadius(), chassisHeight() - chassisSteelThickness()])
        difference() {
            translate([-chassisCornerRadius(), -chassisCornerRadius(), 0])
            cuboid([chassisCornerRadius()*2, chassisCornerRadius()*2, chassisSteelThickness()], anchor=[-1, -1, -1]);
            cylinder(chassisSteelThickness(), r=chassisCornerRadius(), center=false);
            translate([0, -chassisCornerRadius(), 0])
            cuboid([chassisCornerRadius(), chassisCornerRadius()*2, chassisSteelThickness()], anchor=[-1, -1, -1]);
            translate([-chassisCornerRadius(), 0, 0])
            cuboid([chassisCornerRadius()*2, chassisCornerRadius(), chassisSteelThickness()], anchor=[-1, -1, -1]);
        }

    }

    if(showPedestalMountBrackets){

        // draw pedestal mount bracket (right side)
        color(pedestalMountBracketColor)
        translate([chassisSteelThickness(), 0, 0])
        rotate([0, 0, 0])
        drawPedestalMountBracket();

        // draw pedestal mount bracket (left side)
        color(pedestalMountBracketColor)
        translate([chassisWidth() - chassisSteelThickness(), 0, 0])
        rotate([0, 0, 0])
        mirror([1, 0, 0]) 
        drawPedestalMountBracket();

    }

}

}


module drawChassisCornerJig() {

    difference() {
        union() {
            // calculate overall thickness of the chassis jig
            chassisCornerJigOverallThickness = chassisCornerJigThickness*2+chassisSteelThickness()+chassisCornerJigTolerance*2;

            // calculate the length of the corner gap
            cornerDiagonalLength = sqrt(chassisCornerRadius() * chassisCornerRadius() + chassisCornerRadius() * chassisCornerRadius());
            #translate([chassisCornerRadius()/2, chassisCornerRadius()/2, 0])
            rotate([0, 0, 45])
            cuboid([chassisSteelThickness() + chassisCornerJigThickness * 2, cornerDiagonalLength, chassisHeight()], anchor=[0, 0, -1]);

            // add half of this on each side
            #translate([chassisCornerJigLength + chassisCornerRadius() - chassisCornerJigThickness, chassisSteelThickness()/2, 0])
            rotate([0, 0, 90])
            cuboid([chassisCornerJigOverallThickness, chassisCornerJigLength, chassisHeight()], anchor=[0, -1, -1]);
            
            // add half of this on each side
            #translate([chassisSteelThickness()/2, chassisCornerRadius() - chassisCornerJigThickness, 0])
            rotate([0, 0, 0])
            cuboid([chassisCornerJigOverallThickness, chassisCornerJigLength, chassisHeight()], anchor=[0, -1, -1]);

        }

        // DRILL CENTER HOLE 
        translate([0, 0, chassisHeight()/2])
        rotate([-45, 90, 0])
        cylinder(d=chassisCornerJigCenterHoleDiameter, 100);

        // CHASSIS SIDES - subtract from jig

        // front side
        translate([chassisCornerRadius(), - chassisCornerJigTolerance, 0])
        cuboid([chassisWidth() - chassisCornerRadius()*2, chassisSteelThickness() + chassisCornerJigTolerance*2, chassisHeight()], anchor=[-1, -1, -1]);

        // rear side
        translate([chassisCornerRadius(), chassisLength() - chassisSteelThickness(), 0])
        cuboid([chassisWidth() - chassisCornerRadius()*2, chassisSteelThickness() + chassisCornerJigTolerance*2, chassisHeight()], anchor=[-1, -1, -1]);

        // right side
        translate([- chassisCornerJigTolerance, chassisCornerRadius(), 0])
        cuboid([chassisSteelThickness() + chassisCornerJigTolerance*2, chassisLength() - chassisCornerRadius()*2, chassisHeight()], anchor=[-1, -1, -1]);

        // left side
        translate([chassisWidth() - chassisSteelThickness(), chassisCornerRadius(), 0])
        cuboid([chassisSteelThickness() + chassisCornerJigTolerance*2, chassisLength() - chassisCornerRadius()*2, chassisHeight()], anchor=[-1, -1, -1]);

        // carve inset from the bottom
        #translate([-chassisSteelThickness()/2 - chassisCornerJigThickness, -chassisSteelThickness()/2 - chassisCornerJigThickness, 0])
        cuboid([chassisCornerRadius()*4, chassisCornerRadius()*4, chassisCornerJigInset], anchor=[-1, -1, -1]);

        // carve inset from the top
        #translate([-chassisSteelThickness()/2 - chassisCornerJigThickness, -chassisSteelThickness()/2 - chassisCornerJigThickness, chassisHeight() - chassisCornerJigInset])
        cuboid([chassisCornerRadius()*4, chassisCornerRadius()*4, chassisCornerJigInset], anchor=[-1, -1, -1]);


    }

}


module drawChassisCorner() {
    
    color(chassisCornerColor)
    translate([chassisCornerRadius() - chassisSteelThickness(), chassisCornerRadius() - chassisSteelThickness(), 0])
    difference() {
        union() {
            // draw the curve
            translate([0, 0, -chassisSteelThickness()])
            cylinder(chassisHeight() + chassisSteelThickness() * 2, r=chassisCornerRadius(), center=false);

            // extend side X
            translate([-chassisCornerRadius(), 0, -chassisSteelThickness()])
            cuboid([chassisCornerLength(), chassisCornerLength() - chassisCornerRadius(), chassisHeight() + chassisSteelThickness() * 2], anchor=[-1, -1, -1]);

            // extend side Y
            translate([0, -chassisCornerRadius(), -chassisSteelThickness()])
            cuboid([chassisCornerLength() - chassisCornerRadius(), chassisCornerLength(), chassisHeight() + chassisSteelThickness() * 2], anchor=[-1, -1, -1]);
        }

        // cut off the corner diagonally
        translate([0, 0, -chassisSteelThickness()])
        linear_extrude(height=chassisHeight() + chassisSteelThickness() * 2)
        translate([chassisCornerLength()/2 - chassisSteelThickness(), chassisCornerLength()/2-chassisSteelThickness(), -chassisSteelThickness()])
        mirror([1, 1, 0])
        polygon(points=[
            [-chassisCornerLength(), -chassisCornerLength()], 
            [chassisCornerLength() + chassisSteelThickness(), -chassisCornerLength()], 
            [chassisCornerLength() + chassisSteelThickness(), 0], 
            [0, chassisCornerLength() + chassisSteelThickness()], 
            [-chassisCornerLength(), chassisCornerLength() + chassisSteelThickness()]
        ], paths=[[0, 1, 2, 3, 4]]);
        
    }

    // draw a bolt hole - 1st bottom left
    color(chassisBoltColor)
    translate([
        -chassisSteelThickness() - chassisBoltThickness(), 
        chassisCornerLength() - chassisBoltSize()/2 - chassisSteelThickness() - chassisCornerBoltOffset(), 
        chassisSteelThickness() + chassisCornerBoltOffset()
    ])
    rotate([90, 0, 90])
    cylinder(chassisBoltThickness(), d=chassisBoltSize(), $fn=6);

    // draw a bolt hole - 2nd bottom left
    color(chassisBoltColor)
    translate([
        -chassisSteelThickness() - chassisBoltThickness(), 
        chassisCornerLength() - chassisBoltSize()/2 - chassisSteelThickness() - chassisCornerBoltOffset(), 
        chassisSteelThickness() + (chassisHeight() - chassisCornerBoltOffset() * 2) / 3
    ])
    rotate([90, 0, 90])
    cylinder(chassisBoltThickness(), d=chassisBoltSize(), $fn=6);

    // draw a bolt hole - 3rd bottom left
    color(chassisBoltColor)
    translate([
        -chassisSteelThickness() - chassisBoltThickness(), 
        chassisCornerLength() - chassisBoltSize()/2 - chassisSteelThickness() - chassisCornerBoltOffset(), 
        chassisSteelThickness() + ((chassisHeight() - chassisCornerBoltOffset() * 2) / 3) * 2
    ])
    rotate([90, 0, 90])
    cylinder(chassisBoltThickness(), d=chassisBoltSize(), $fn=6);

    // draw a bolt hole - 4th bottom left
    color(chassisBoltColor)
    translate([
        -chassisSteelThickness() - chassisBoltThickness(), 
        chassisCornerLength() - chassisBoltSize()/2 - chassisSteelThickness() - chassisCornerBoltOffset(), 
        chassisSteelThickness() + ((chassisHeight() - chassisCornerBoltOffset() * 2) / 3) * 3
    ])
    rotate([90, 0, 90])
    cylinder(chassisBoltThickness(), d=chassisBoltSize(), $fn=6);

    // draw a bolt hole - 1st bottom right
    color(chassisBoltColor)
    translate([
        chassisCornerLength() - chassisBoltSize()/2 - chassisSteelThickness() - chassisCornerBoltOffset(), 
        0,
        chassisSteelThickness() + chassisCornerBoltOffset()
    ])
    rotate([90, 0, 0])
    cylinder(chassisBoltThickness(), d=chassisBoltSize(), $fn=6);

    // draw a bolt hole - 2nd bottom right
    color(chassisBoltColor)
    translate([
        chassisCornerLength() - chassisBoltSize()/2 - chassisSteelThickness() - chassisCornerBoltOffset(), 
        0,
        chassisSteelThickness() + (chassisHeight() - chassisCornerBoltOffset() * 2) / 3
    ])
    rotate([90, 0, 0])
    cylinder(chassisBoltThickness(), d=chassisBoltSize(), $fn=6);

    // draw a bolt hole - 3rd bottom right
    color(chassisBoltColor)
    translate([
        chassisCornerLength() - chassisBoltSize()/2 - chassisSteelThickness() - chassisCornerBoltOffset(), 
        0,
        chassisSteelThickness() + ((chassisHeight() - chassisCornerBoltOffset() * 2) / 3) * 2
    ])
    rotate([90, 0, 0])
    cylinder(chassisBoltThickness(), d=chassisBoltSize(), $fn=6);

    // draw a bolt hole - 4th bottom right
    color(chassisBoltColor)
    translate([
        chassisCornerLength() - chassisBoltSize()/2 - chassisSteelThickness() - chassisCornerBoltOffset(), 
        0,
        chassisSteelThickness() + ((chassisHeight() - chassisCornerBoltOffset() * 2) / 3) * 3
    ])
    rotate([90, 0, 0])
    cylinder(chassisBoltThickness(), d=chassisBoltSize(), $fn=6);

}




module drawPedestalMountBracket(){

    translate([0, chassisWallLength() + chassisCornerRadius(), wheelHoleHeight]) 
    rotate([90, 0, 0]) 
    difference () {
        angleIron(pedestalMountBracketWidth(), pedestalMountBracketHeight() * 2, pedestalMountBracketThickness(), chassisWallLength());
        
        if(showPedestalMountBracketBoltHoles) {
            // draw rear-wheel-rear-leg slot 1
            color("red")
            translate([0, 0, chassisWallLength() + chassisCornerRadius() - rearAxleOffset() - pedestalBoltHoleSpacing()])
            drawPedestalMountBracketBoltHoleSlot();

            // draw rear-wheel-rear-leg slot 2
            color("red")
            translate([0, 0, chassisWallLength() + chassisCornerRadius() - rearAxleOffset() - pedestalOuterBoltHoleSpacing()])
            drawPedestalMountBracketBoltHoleSlot();

            // draw rear-wheel-front-leg slot 1
            color("red")
            translate([0, 0, chassisWallLength() + chassisCornerRadius() - rearAxleOffset() + pedestalBoltHoleSpacing()])
            drawPedestalMountBracketBoltHoleSlot();

            // draw rear-wheel-front-leg slot 2
            color("red")
            translate([0, 0, chassisWallLength() + chassisCornerRadius() - rearAxleOffset() + pedestalOuterBoltHoleSpacing()])
            drawPedestalMountBracketBoltHoleSlot();

            // draw front-wheel-rear-leg slot 1
            color("red")
            translate([0, 0, chassisWallLength() + chassisCornerRadius() - frontAxleOffset() - pedestalBoltHoleSpacing()])
            drawPedestalMountBracketBoltHoleSlot();

            // draw front-wheel-rear-leg slot 2
            color("red")
            translate([0, 0, chassisWallLength() + chassisCornerRadius() - frontAxleOffset() - pedestalOuterBoltHoleSpacing()])
            drawPedestalMountBracketBoltHoleSlot();

            // draw front-wheel-front-leg slot 1
            color("red")
            translate([0, 0, chassisWallLength() + chassisCornerRadius() - frontAxleOffset() + pedestalBoltHoleSpacing()])
            drawPedestalMountBracketBoltHoleSlot();

            // draw front-wheel-front-leg slot 2
            color("red")
            translate([0, 0, chassisWallLength() + chassisCornerRadius() - frontAxleOffset() + pedestalOuterBoltHoleSpacing()])
            drawPedestalMountBracketBoltHoleSlot();
        }
    }
}

module drawPedestalMountBracketBoltHoleSlot(){

    translate([0, 0, -pedestalMountBracketBoltHoleSlotLength()/2])
    hull() {
        // slot start
        translate([pedestalThickness()/2, pedestalMountBracketThickness(), 0])
        rotate([90, 0, 0])
        translate([0, 0, -1])
        cylinder(pedestalMountBracketThickness()+2, d=pedestalMountBracketBoltHoleDiameter(), center=false);

        // slot end
        translate([pedestalThickness()/2, pedestalMountBracketThickness(), pedestalMountBracketBoltHoleSlotLength()])
        rotate([90, 0, 0])
        translate([0, 0, -1])
        cylinder(pedestalMountBracketThickness()+2, d=pedestalMountBracketBoltHoleDiameter(), center=false);
    }

}

module drawJournalAssemblies() {

if(showJournalAssemblies) {

    // draw front-left bearing housing
    if(showJournalAssembly_LF)
    translate([chassisSteelThickness(), (frontWheelHoleOffsetBack - ((journalBlockWidth() - wheelHoleWidth) / 2)), 0])
    journalAssembly();

    // draw rear-left bearing housing
    if(showJournalAssembly_LR)
    translate([chassisSteelThickness(), (rearWheelHoleOffsetBack - ((journalBlockWidth() - wheelHoleWidth) / 2)), 0])
    journalAssembly();
 
    // draw front-right bearing housing
    if(showJournalAssembly_RF)
    translate([chassisWidth() - chassisSteelThickness(), frontWheelHoleOffsetBack + wheelHoleWidth + ((journalBlockWidth() - wheelHoleWidth) / 2), 0])
    rotate([0, 0, 180])
    journalAssembly();

    // draw rear-right bearing housing
    if(showJournalAssembly_RR)
    translate([chassisWidth() - chassisSteelThickness(), rearWheelHoleOffsetBack + wheelHoleWidth + ((journalBlockWidth() - wheelHoleWidth) / 2), 0])
    rotate([0, 0, 180])
    journalAssembly();

}

}

module drawHitches() {

    // draw front hitch
    if(showFrontHitch) union() {
        translate([chassisWidth()/2 - hitchMountPlateWidth/2 - hitchChainTagWidth, chassisLength(), 0])
        rotate([0, 0, 0])
        hitchBlock();
    }

    // draw rear hitch
    if(showRearHitch) union() {
        translate([chassisWidth()/2 + hitchMountPlateWidth/2 + hitchChainTagWidth, 0, 0])
        rotate([0, 0, 180])
        hitchBlock();
    }

}

// draw cab frame
if(showCabFrame) union() {
	// right front frame
	translate([
		cabWidth() - cabSteelThickness() - (frameTimberHeight + (cabWidth() - chassisWidth()) / 2),
		cabLength() - frameTimberWidth - cabSteelThickness(),
		chassisHeight()
	])
	color(frameTimberColor)
    cube([ frameTimberHeight, frameTimberWidth, cabHeightCenter() ]);
	

	// left front frame
	translate([
		-(cabWidth() - chassisWidth()) / 2 + cabSteelThickness(), cabLength() - frameTimberWidth - cabSteelThickness(),
		chassisHeight()
	])
	color(frameTimberColor)
    cube([ frameTimberHeight, frameTimberWidth, cabHeightCenter() ]);
	

	// right rear frame
	translate([
		cabWidth() - (frameTimberHeight + (cabWidth() - chassisWidth()) / 2) + -cabSteelThickness(), cabSteelThickness(),
		chassisHeight()
	])
	color(frameTimberColor)
    cube([ frameTimberHeight, frameTimberWidth, cabHeightCenter() ]);
	

	// left rear frame
	translate([ -(cabWidth() - chassisWidth()) / 2 + cabSteelThickness(), cabSteelThickness(), chassisHeight() ])
	color(frameTimberColor)
    cube([ frameTimberHeight, frameTimberWidth, cabHeightCenter() ]);
	
}
         
module drawCab(){

// draw cab
if(showCab) render() union() {

    reportSize("Cab Roof Length with Overhangs", cabLength() + cabRoofOverhangBack + cabRoofOverhangFront);
    reportSize("Cab Roof Overhang Back", cabRoofOverhangBack);
    reportSize("Cab Roof Overhang Front", cabRoofOverhangFront);

    // draw the cab roof overhang
    difference() {
        translate([ -(cabWidth() - chassisWidth()) / 2, cabLength() + cabRoofOverhangFront, chassisHeight() + cabHeightSides() ])
        rotate([ 90, 0, 0 ])
        color(cabColor) 
        linear_extrude(height = cabLength() + cabRoofOverhangBack + cabRoofOverhangFront)
        cabRoofPolygon();

        translate([ -(cabWidth() - chassisWidth()) / 2, cabLength() + cabRoofOverhangFront, chassisHeight() ])
        rotate([ 90, 0, 0 ])
        color(cabColor) linear_extrude(height = cabRoofOverhangFront)
        offset(delta = -cabRoofOverhangFront ) 
        cabPolygon();

        translate([ -(cabWidth() - chassisWidth()) / 2, 0, chassisHeight() ])
        rotate([ 90, 0, 0 ])
        color(cabColor) linear_extrude(height = cabRoofOverhangFront)
        offset(delta = -cabRoofOverhangBack ) 
        cabPolygon();

    }

    difference() {
        difference() {
            // draw the cab with some extra length for the front roof overhang
            translate([ -(cabWidth() - chassisWidth()) / 2, cabLength(), chassisHeight() ])
            rotate([ 90, 0, 0 ])
            color(cabColor) linear_extrude(height = cabLength())
            cabPolygon();
        }

        // hollow-out the cab
        if(hollowCab) {
            translate([ -(cabWidth() - chassisWidth()) / 2, cabLength() - cabSteelThickness(), chassisHeight() ])
            rotate([ 90, 0, 0 ])
            linear_extrude(height = cabLength() - cabSteelThickness() * 2)
            offset(delta = -cabSteelThickness() )
            cabPolygon();
        }

        // draw left window
        translate([
            -((cabWidth() - chassisWidth()) / 2 ), cabLength() - (leftWindowOffsetFront + leftWindowWidth),
            leftWindowOffsetBottom +
            chassisHeight()
        ])
        cuboid([ cabSteelThickness(), leftWindowWidth, leftWindowHeight ], anchor=[-1, -1, -1]);


        // cut left door hole
        translate([ -(cabWidth() - chassisWidth()) / 2, doorOffsetBack, chassisHeight() + doorOffsetBottom ])
        rotate([ 90, 0, 90 ])
        cuboid([ doorWidth, doorHeight, cabSteelThickness() ], anchor=[-1, -1, -1]);

        // draw right window
        translate([
            -((cabWidth() - chassisWidth()) / 2 - (cabWidth() - cabSteelThickness())),
            cabLength() - (rightWindowOffsetFront + rightWindowWidth), rightWindowOffsetBottom +
            chassisHeight()
        ])
        cuboid([ cabSteelThickness() + 0.001, rightWindowWidth, rightWindowHeight ], anchor=[-1, -1, -1]);


        // cut right door hole
        translate([ 
            cabWidth() - (cabWidth() - chassisWidth()) / 2 - cabSteelThickness(), 
            doorOffsetBack, 
            chassisHeight() + doorOffsetBottom 
        ])
        rotate([ 90, 0, 90 ])
        cuboid([ doorWidth, doorHeight, cabSteelThickness() * 2 ], anchor=[-1,-1,-1]);


        // carve front windows

        // front centre window
        translate([
            cabWidth() / 2 - (cabWidth() - chassisWidth()) / 2 - frontCenterWindowWidth / 2, cabLength(),
            frontCenterWindowOffsetBottom +
            chassisHeight()
        ])
        rotate([ 90, 0, 0 ])
        cuboid([ frontCenterWindowWidth, frontCenterWindowHeight, cabSteelThickness() + 0.001], anchor=[-1, -1, -1]);
        

        // front left window
        windowRadiiPointsFL = [
            [ 0, 0, frontSideWindowCornerRadius ], [ frontSideWindowWidth, 0, frontSideWindowCornerRadius ],
            [ frontSideWindowWidth, frontSideWindowHeightLong, frontSideWindowCornerRadius ],
            [ 0, frontSideWindowHeightShort, frontSideWindowCornerRadius ]
        ];
        translate([
            -((cabWidth() - chassisWidth()) / 2 - frontSideWindowOffsetSide), 
            cabLength(),
            chassisHeight() + (frontSideWindowOffsetBottom + chassisHeight()) - frontSideWindowHeightLong
        ])
        rotate([ 90, 0, 0 ])
        linear_extrude(cabSteelThickness())
        polygon(polyRound(windowRadiiPointsFL, 30));


        // front right window
        translate([
            cabWidth() - frontSideWindowOffsetSide - (cabWidth() - chassisWidth()) / 2, 
            cabLength(),
            (chassisHeight() + frontSideWindowOffsetBottom + chassisHeight()) -
            frontSideWindowHeightLong
        ])
        mirror([ 1, 0, 0 ])
        rotate([ 90, 0, 0 ])
        linear_extrude(cabSteelThickness()) 
        polygon(polyRound([
            [ 0, 0, frontSideWindowCornerRadius ], [ frontSideWindowWidth, 0, frontSideWindowCornerRadius ],
            [ frontSideWindowWidth, frontSideWindowHeightLong, frontSideWindowCornerRadius ],
            [ 0, frontSideWindowHeightShort, frontSideWindowCornerRadius ]
        ], 30));

        // carve rear windows

        // rear centre window
        translate([
            cabWidth() / 2 - (cabWidth() - chassisWidth()) / 2 - frontCenterWindowWidth / 2, cabSteelThickness() ,
            frontCenterWindowOffsetBottom +
            chassisHeight()
        ])
        rotate([ 90, 0, 0 ])
        cuboid([ frontCenterWindowWidth, frontCenterWindowHeight, cabSteelThickness() ],
        anchor=[-1, -1, -1]);

        // rear left window
        windowRadiiPointsRL = [
            [ 0, 0, frontSideWindowCornerRadius ], [ frontSideWindowWidth, 0, frontSideWindowCornerRadius ],
            [ frontSideWindowWidth, frontSideWindowHeightLong, frontSideWindowCornerRadius ],
            [ 0, frontSideWindowHeightShort, frontSideWindowCornerRadius ]
        ];
        translate([
            -((cabWidth() - chassisWidth()) / 2 - frontSideWindowOffsetSide), cabSteelThickness(),
            chassisHeight() + (frontSideWindowOffsetBottom + chassisHeight()) -
            frontSideWindowHeightLong
        ])
        rotate([ 90, 0, 0 ])
        linear_extrude(cabSteelThickness()) 
        polygon(polyRound(windowRadiiPointsRL, 30));

        // rear right window
        translate([
            cabWidth() - frontSideWindowOffsetSide - (cabWidth() - chassisWidth()) / 2, cabSteelThickness(),
            (chassisHeight() + frontSideWindowOffsetBottom + chassisHeight()) -
            frontSideWindowHeightLong
        ])
        mirror([ 1, 0, 0 ])
        rotate([ 90, 0, 0 ])
        linear_extrude(cabSteelThickness()) polygon(polyRound([
            [ 0, 0, frontSideWindowCornerRadius ], [ frontSideWindowWidth, 0, frontSideWindowCornerRadius ],
            [ frontSideWindowWidth, frontSideWindowHeightLong, frontSideWindowCornerRadius ],
            [ 0, frontSideWindowHeightShort, frontSideWindowCornerRadius ]
        ], 30));

    }

    // draw the left door
    union() {
        difference() {
            translate([ -(cabWidth() - chassisWidth()) / 2 + cabSteelThickness(), doorOffsetBack, chassisHeight() + doorOffsetBottom ])
            rotate([ 90, 0, 90 ])
            color(doorColor) 
            cuboid([ doorWidth, doorHeight, cabSteelThickness() ], anchor=[-1, -1, -1]);
            
            // cut the door window
            translate([
                -(cabWidth() - chassisWidth()) / 2 + cabSteelThickness(),
                (doorWidth - doorWindowWidth) / 2 + doorOffsetBack, chassisHeight() +
                doorWindowOffsetBottom
            ])
            rotate([ 90, 0, 90 ])
            cuboid([ doorWindowWidth, doorWindowHeight, cabSteelThickness() * 2 ], anchor=[-1, -1, -1]);
        }

        // draw the door handle
        if(modelSize != SCALE_3D_PRINT && modelSize != SCALE_25)
        translate([
            -(cabWidth() - chassisWidth()) / 2 - doorHandleLength + cabSteelThickness(), doorOffsetBack + doorHandleOffsetBack, chassisHeight() +
            doorHandleOffsetBottom
        ])
        rotate([ 90, 0, 90 ])
        color(doorHandleColor) 
        cylinder(doorHandleLength, d = doorHandleDiameter, center = false);

    } // end draw left door

    // draw the right door
    union() {
        difference() {
            translate([ 
                cabWidth() - (cabWidth() - chassisWidth()) / 2 - cabSteelThickness() * 2, 
                doorOffsetBack, 
                chassisHeight() + doorOffsetBottom 
            ])
            rotate([ 90, 0, 90 ])
            color(doorColor) cuboid([ doorWidth, doorHeight, cabSteelThickness() ], anchor=[-1, -1, -1]);

            // cut the door window
            translate([
                cabWidth() - (cabWidth() - chassisWidth()) / 2 - cabSteelThickness() * 2,
                (doorWidth - doorWindowWidth) / 2 + doorOffsetBack, chassisHeight() +
                doorWindowOffsetBottom
            ])
            rotate([ 90, 0, 90 ])
            cube([ doorWindowWidth, doorWindowHeight, cabSteelThickness() ], anchor=[-1, -1, -1]);
        }

        // draw the door handle
        if(modelSize != SCALE_3D_PRINT && modelSize != SCALE_25)
        translate([
            cabWidth() - (cabWidth() - chassisWidth()) / 2 - cabSteelThickness(), doorOffsetBack + doorHandleOffsetBack,
            chassisHeight() +
            doorHandleOffsetBottom
        ])
        rotate([ 90, 0, 90 ])
        color(doorHandleColor) cylinder(doorHandleLength, d = doorHandleDiameter, center = false);

    } // end draw right door

} // end of cab union

}

// draw nose
module drawNose(){ 

if(showNose) render() union() {

	difference() {
		// create nose & fittings

		union() {

			// create solid nose
			translate([ (chassisWidth() - noseWidth()) / 2, cabLength() + noseLength(), chassisHeight() ])
			rotate([ 90, 0, 0 ])
			color(noseColor) linear_extrude(height = noseLength())
			nosePolygon();
            
            if(showNosePipes()) {

                // create air intake
                translate([
                    (chassisWidth() - noseWidth()) / 2 + noseWidth() - noseAirIntakeDiameter - noseAirIntakeOffsetRight,
                    noseLength() + cabLength() - noseAirIntakeOffsetFront, 
                    noseHeightCenter() + chassisHeight() - 20
                ])
                rotate([ 0, 0, 0 ])
                difference() {
                    color(noseAirIntakeColor) 
                    union() {
                        cylinder(noseAirIntakeLength + 20, d = noseAirIntakeDiameter, center = false);
                        
                        // air intake housing (that the air intake filter sits onto)
                        translate([ 0, 0, noseAirIntakeFilterHousingOffsetBottom + 20 ])
                        cylinder(noseAirIntakeFilterHousingThickness, d = noseAirIntakeFilterHousingDiameter, center = false);
                        
                        if(modelSize == SCALE_3D_PRINT || modelSize == SCALE_25) {
                            // support of air intake housing (that the air intake filter sits onto)
                            translate([ 0, 0, (noseAirIntakeFilterHousingOffsetBottom + 20) - noseAirIntakeFilterHousingThickness ])
                            cylinder(noseAirIntakeFilterHousingThickness, d1=noseAirIntakeDiameter, d2 = noseAirIntakeFilterHousingDiameter, center = false);
                        }

                        if(!solidNosePipes)
                        translate([ 0, 0, -1 ])
                        cylinder(noseAirIntakeLength + 202, d = noseAirIntakeDiameter - noseAirIntakeThickness * 2, center = false);

                    }
                }

                // create gas input
                translate([
                    (chassisWidth() - noseWidth()) / 2 + noseWidth() - noseFuelInputDiameter - noseFuelInputOffsetRight,
                    noseLength() + cabLength() - noseFuelInputOffsetFront, 
                    noseHeightCenter() + chassisHeight() - 20
                ])
                rotate([ 0, 0, 0 ])
                difference() {
                    color(noseFuelInputColor)
                    cylinder(noseFuelInputLength + 20, d = noseFuelInputDiameter, center = false);
                    
                    if(!solidNosePipes)
                    translate([ 0, 0, -1 ])
                    cylinder(noseFuelInputLength + 102, d = noseFuelInputDiameter - noseFuelInputThickness * 2, center = false);
                    
                }

                // create exhaust
                translate([
                    (chassisWidth() - noseWidth()) / 2 + noseExhaustOffsetLeft, cabLength() + noseExhaustOffsetBack,
                    noseHeightCenter() + chassisHeight() - 20
                ])
                rotate([ 0, 0, 0 ])
                difference() {
                    color(noseExhaustColor) 
                    cylinder(noseExhaustLength + 20, d = noseExhaustDiameter, center = false);
                    
                    if(!solidNosePipes) 
                    translate([ 0, 0, -1 ])
                    cylinder(noseExhaustLength + 102, d = noseExhaustDiameter - noseExhaustThickness * 2, center = false);
                    
                }
            } // end if show nose pipes
            
		} // end create solid nose

		// hollow-out the nose
		if(hollowNose)
        translate([ (chassisWidth() - noseWidth()) / 2, cabLength() + noseLength() - noseSteelThickness(), chassisHeight() ])
        rotate([ 90, 0, 0 ])
        linear_extrude(height = noseLength() - noseSteelThickness() * 2)
        offset(delta = -noseSteelThickness() * 2)
        nosePolygon();
        
        // cut front engine bay hole
        translate([
            ((chassisWidth() - noseWidth()) / 2) + ((noseWidth() - noseFrontWindowWidth) / 2), 
            (noseLength() + cabLength()) - (noseSteelThickness()),
            chassisHeight()
        ])
        cube([ noseFrontWindowWidth, noseSteelThickness(), noseFrontWindowHeight ]);
        

		if(hollowNose){
            // cut left engine bay hole
            translate([
                (chassisWidth() - noseWidth()) / 2 - noseSteelThickness(),
                (cabLength() + noseLength() - noseDoorWidth * 2 - noseDoorOffsetFront * 2 + noseDoorFrameWidth), chassisHeight() +
                noseDoorFrameWidth
            ])
            rotate([ 90, 0, 90 ])
            color(noseDoorColor) 
            cuboid([
                noseLength() - noseDoorFrameWidth * 2, 
                noseDoorHeight - noseDoorFrameWidth * 2,
                noseSteelThickness()
            ],
            anchor=[-1, -1, -1]);

            // cut right engine bay hole
            translate([
                (chassisWidth() - noseWidth()) / 2 + noseWidth() - chassisSteelThickness(),
                (cabLength() + noseLength() - noseDoorWidth * 2 - noseDoorOffsetFront * 2 + noseDoorFrameWidth), chassisHeight() +
                noseDoorFrameWidth
            ])
            rotate([ 90, 0, 90 ])
            color(noseDoorColor) 
            cuboid([
                noseLength() - noseDoorFrameWidth * 2, 
                noseDoorHeight - noseDoorFrameWidth * 2,
                noseSteelThickness() * 3
            ], anchor=[-1, -1, -1]);
        }
    }

    // draw the front grille
    color(noseFrontGrilleColor) 
    union() {
        // draw grille border
        translate([
            ( (chassisWidth()-noseWidth()) / 2 + (noseWidth()-noseFrontGrilleWidth) / 2 ),
            cabLength() + noseLength() - noseFrontGrilleThickness + noseFrontGrilleProtrusionFront,
            chassisHeight()
        ])
        difference() {
            cuboid([noseFrontGrilleWidth, noseFrontGrilleThickness, noseFrontGrilleHeight], anchor=[-1, -1, -1]);
            
            translate([noseFrontGrilleBorderWidth, 0, noseFrontGrilleBorderWidth ])
            cuboid([noseFrontGrilleWidth - noseFrontGrilleBorderWidth*2, noseFrontGrilleThickness, noseFrontGrilleHeight - noseFrontGrilleBorderWidth*2], anchor=[-1, -1, -1]);
        }
        
        // draw louvre grille
        translate([0, 0, 0])
        translate([
            (chassisWidth()-noseWidth())/2 + noseFrontGrilleWidth/2 + (noseWidth()-noseFrontGrilleWidth)/2, 
            cabLength()+noseLength() - noseFrontGrilleThickness + noseFrontGrilleProtrusionFront + noseFrontGrilleLouvreWidth/2, 
            chassisHeight() + noseFrontGrilleLouvreWidth/2 + noseFrontGrilleBorderWidth
        ]){
            rotate([0, -90, 0])
            louvreGrill(noseFrontWindowWidth - noseFrontGrilleBorderWidth*2, noseFrontGrilleHeight - noseFrontGrilleLouvreWidth - noseFrontGrilleBorderWidth, noseFrontGrilleLouvreThickness, noseFrontGrilleLouvreWidth, noseFrontGrilleLouvreDistance, noseFrontGrilleLouvreAngle);
        }
    }

	// draw the left front door
	translate([
		(chassisWidth() - noseWidth()) / 2 - noseSteelThickness(),
		(cabLength() + noseLength() - noseDoorWidth - noseDoorOffsetFront),
		chassisHeight()
	])
	rotate([ 90, 0, 90 ])
	noseDoor();

	// draw the left rear door
	translate([
		(chassisWidth() - noseWidth()) / 2 - noseSteelThickness(),
		(cabLength() + noseLength() - noseDoorWidth * 2 - noseDoorOffsetFront * 2),
		chassisHeight()
	])
	rotate([ 90, 0, 90 ])
	noseDoor();

	// draw the right front door
	translate([
		noseWidth() + (chassisWidth() - noseWidth()) / 2 + noseSteelThickness(), (cabLength() + noseLength() - noseDoorOffsetFront),
		chassisHeight()
	])
	rotate([ 90, 0, -90 ])
	noseDoor();

	// draw the right rear door
	translate([
		noseWidth() + (chassisWidth() - noseWidth()) / 2 + noseSteelThickness(),
		(cabLength() + noseLength() - noseDoorWidth - noseDoorOffsetFront * 2),
		chassisHeight()
	])
	rotate([ 90, 0, -90 ])
	noseDoor();

} // end of draw nose union

}


module drawWheels() {


// draw wheels
translate([0, 0, axleCenterZ()]) union() {

    // rear axle
    if(showAxles)
    translate([ axleOffsetLeft(), rearAxleOffset(), 0 ])
    rotate([ 0, 90, 0 ])
    cylinder(axleLength(), d = axleDiameter(), center = false);

    // rear left wheel
    if(showWheels && showWheels_LR)
    translate([ ((chassisWidth() - wheelTrackWidth()) / 2) + wheelFlangeWidth(), rearAxleOffset(), 0 ])
    rotate([ 0, -90, 0 ])
    flangedWheel(wheelDiameter(), wheelFlangeHeight(), wheelFlangeWidth(), axleDiameter());

    // rear right wheel
    if(showWheels && showWheels_RR)
    translate([
        ((chassisWidth() - wheelTrackWidth()) / 2 - wheelFlangeWidth() * 2) + wheelTrackWidth() + wheelFlangeWidth(),
        rearAxleOffset(), 0
    ])
    rotate([ 0, 90, 0 ])
    flangedWheel(wheelDiameter(), wheelFlangeHeight(), wheelFlangeWidth(), axleDiameter());

    // front axle
    if(showAxles)
    translate([ axleOffsetLeft(), frontAxleOffset(), 0 ])
    rotate([ 0, 90, 0 ])
    cylinder(axleLength(), d = axleDiameter(), center = false);


    // front left wheel
    if(showWheels && showWheels_LF)
    translate([ ((chassisWidth() - wheelTrackWidth()) / 2) + wheelFlangeWidth(), frontAxleOffset(), 0 ])
    rotate([ 0, -90, 0 ])
    flangedWheel(wheelDiameter(), wheelFlangeHeight(), wheelFlangeWidth(), axleDiameter());


    // front right wheel
    if(showWheels && showWheels_RF)
    translate([
        ((chassisWidth() - wheelTrackWidth()) / 2 - wheelFlangeWidth() * 2) + wheelTrackWidth() + wheelFlangeWidth(),
        frontAxleOffset(), 0
    ])
    rotate([ 0, 90, 0 ])
    flangedWheel(wheelDiameter(), wheelFlangeHeight(), wheelFlangeWidth(), axleDiameter());


}

}

module drawBody() {
    difference() {
        union() {
            drawCab();
            drawNose();
        }
        if(modelSize == SCALE_25){
            drawChassisProfile_125();
        }
    }
}

drawBody();
drawChassis();
drawWheels();
drawJournalAssemblies();
drawHitches();


