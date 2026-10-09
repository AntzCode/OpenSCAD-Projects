row_spacing = 2.54;

num_tabs = 10;
tab_row_separation = 4;
num_rows = 6;

draw_rows = true;

// TO-220 tabs
tab_thickness = 1.5;
tab_width = 12.8;
tab_depth = 7;

// TO-92 holes
hole_diameter = 5;
hole_depth = 4.6;

box_width = 15.24;
box_length = 97;
box_height = 10;


module draw_row() {
    render()
    difference() {

        cube([box_width, box_length, box_height], center=false);

        translate([0, (box_width - tab_width)/2, 0])
        for(i=[0:1:(num_tabs-1)]) {
            translate([(box_width - tab_width)/2, tab_row_separation * row_spacing * i, box_height - tab_depth])
            cube([tab_width, tab_thickness, tab_depth]);
        }

        translate([0, (box_width - hole_diameter)/2 + hole_diameter/2, 0])
        for(i=[0:1:(num_tabs-2)]) {
            translate([(box_width - hole_diameter)/2 + hole_diameter/2, tab_row_separation * row_spacing * i, box_height - hole_depth])
            cylinder(h=hole_depth, d=hole_diameter, $fn=32, center=false);
        }



    }

}

for(r=[0:1:(num_rows-1)]) {
    translate([r*box_width, 0, 0])
    draw_row();
}

*#translate([2.54*7, 3, 10])
cube([2.54*6, 2.54*4, 10]);
