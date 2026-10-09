include <BOSL2/std.scad>


screw_hole_dia = 5;
screw_hole_countersink_dia = 9;
screw_hole_countersink_depth = 4;
bms_thickness = 16;

tab_width = 15;
tab_thickness = 6;

clamp_width = 16;
clamp_thickness = 8;
clamp_gap = 64;

roundness_radius = 3;

length = clamp_width * 2 + clamp_gap;

$fn = 32;

show_screw_tab_x = true;
show_screw_tab_y = true;
show_screw_tab_end = false;

module screw_hole() {
    union() {
        cylinder(h=tab_thickness,d=screw_hole_dia);
        cylinder(h=screw_hole_countersink_depth, d1=screw_hole_countersink_dia,d2=screw_hole_dia);
    }
}

if(show_screw_tab_x)
render()
difference() {
    stx_y_offset = tab_thickness + bms_thickness + (clamp_thickness - tab_thickness);
    translate([0, 0, stx_y_offset])
    cuboid([tab_width + tab_thickness,length,tab_thickness], anchor=LEFT+FRONT+BOTTOM, rounding=roundness_radius, edges=[BOTTOM,FRONT+LEFT,FRONT+RIGHT,BACK+LEFT,BACK+RIGHT]);

    translate([tab_width/2, tab_width, stx_y_offset])
    screw_hole();

    translate([tab_width/2, length - tab_width, stx_y_offset])
    screw_hole();
}


if(show_screw_tab_end) {
ste_y_offset = tab_thickness + bms_thickness + (clamp_thickness - tab_thickness);
translate([tab_width, length - tab_width / 2, ste_y_offset])
render()
difference() {
cuboid([tab_width + tab_thickness + (clamp_width - tab_width),tab_width + clamp_width/2,tab_thickness], anchor=LEFT+FRONT+BOTTOM, rounding=roundness_radius, edges=[BOTTOM,TOP+LEFT,FRONT+LEFT,FRONT+RIGHT,BACK+LEFT,BACK+RIGHT]);
    translate([(tab_width+tab_thickness)/2,tab_width/2 + clamp_width/2-screw_hole_dia/2,0])
    screw_hole();
    }
    
    translate([tab_width, -tab_width, ste_y_offset])
    render()
    difference() {
cuboid([tab_width + tab_thickness + (clamp_width - tab_width),tab_width + clamp_width/2,tab_thickness], anchor=LEFT+FRONT+BOTTOM, rounding=roundness_radius, edges=[BOTTOM,TOP+LEFT,FRONT+LEFT,FRONT+RIGHT,BACK+LEFT,BACK+RIGHT]);
    translate([(tab_width+tab_thickness)/2,tab_width/2 +screw_hole_dia/2,0])
    screw_hole();
    }
    
    
    

    }

translate([tab_width, 0, 0])
cuboid([clamp_width + tab_thickness,length,tab_thickness], anchor=LEFT+FRONT+BOTTOM, rounding=roundness_radius, edges=[FRONT,BACK,TOP,BOTTOM,LEFT,RIGHT]);






translate([tab_width + tab_thickness/2, 0, tab_thickness+bms_thickness])
cuboid([clamp_width + tab_thickness/2,clamp_width,clamp_thickness], anchor=LEFT+FRONT+BOTTOM, rounding=roundness_radius, edges=[BOTTOM,FRONT+RIGHT,BACK+RIGHT]);


translate([tab_width + tab_thickness/2, length-clamp_width, tab_thickness+bms_thickness])
cuboid([clamp_width + tab_thickness/2,clamp_width,clamp_thickness], anchor=LEFT+FRONT+BOTTOM, rounding=roundness_radius, edges=[BOTTOM,FRONT+RIGHT,BACK+RIGHT]);


render()
difference() {
    translate([tab_width, 0, 0])
    cuboid([tab_thickness, length, bms_thickness + clamp_thickness + tab_thickness], anchor=LEFT+FRONT+BOTTOM, rounding=roundness_radius, edges=[BOTTOM,LEFT,RIGHT]);
    
    if(show_screw_tab_y)
    translate([tab_width+tab_thickness, tab_width, tab_thickness + bms_thickness/2])
    rotate([0,-90,0])
    screw_hole();

    if(show_screw_tab_y)
    translate([tab_width+tab_thickness, length - tab_width, tab_thickness + bms_thickness/2])
    rotate([0,-90,0])
    screw_hole();
}