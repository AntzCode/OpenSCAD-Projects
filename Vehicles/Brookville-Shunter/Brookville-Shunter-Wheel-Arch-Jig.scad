

jig_lip_width = 5;
jig_lip_height = 5;
jig_thickness = 30;
jig_width = 30;
wheel_arch_height = 33;
wheel_arch_length = 84;
offset_front = 99;
offset_rear = 109;
corner_drill_dia = 3.2;
reniforcement_dia = 0.4;
reinforcement_spacing = 1.2;
reinforcement_width = 30;

spacer_width = offset_front - jig_width;
spacer_length = offset_rear - jig_width;
spacer_thickness = jig_thickness;

showBlock = false;
showJig = true;
showGauge = false;


if(showGauge) {
    #translate([0, jig_lip_width, jig_thickness])
    cube([10, 99, 10]);

    #translate([0, jig_lip_width + spacer_width + jig_width + wheel_arch_length, jig_thickness])
    cube([10, 109, 10]);


}

// draw the spacer
if(showBlock) {
    drawBlock();

    if(showGauge) {
        // this block is only shown for checking designs with gauge
        translate([0, wheel_arch_length + jig_width * 2 + spacer_width + jig_lip_width + spacer_length + jig_lip_width, 0])
        rotate([0, 0, 270])
        drawBlock();
    }
}



module drawBlock() {
    difference() {
        union() {
            cube([spacer_length + jig_lip_width, spacer_width + jig_lip_width, spacer_thickness], center=false);

            // front lip
            #translate([0, 0, jig_thickness])
            cube([spacer_length + jig_lip_width, jig_lip_width, jig_lip_height], center=false);

            // side lip
            #translate([0, 0, jig_thickness])
            cube([jig_lip_width, spacer_width + jig_lip_width, jig_lip_height], center=false);

        }

        // create reinforcement
        translate([(spacer_width-reinforcement_width)/2, (spacer_length-reinforcement_width)/2, 0])
        for (i = [0:reniforcement_dia+reinforcement_spacing:reinforcement_width]) { 
            for (i2 = [0:reniforcement_dia+reinforcement_spacing:reinforcement_width]) { 
                #translate([i * reinforcement_spacing, i2 * reinforcement_spacing, 0])
                cylinder(h=spacer_thickness, d=reniforcement_dia);
            }
        }

    }
}

// draw the jig
if(showJig) color("blue") difference() {
    union() {
        translate([0, spacer_width + jig_lip_width, 0])
        cube([wheel_arch_height + jig_width + jig_lip_width, wheel_arch_length + jig_width * 2, jig_thickness]);

        // front lip
        #translate([0, spacer_width + jig_lip_width, jig_thickness])
        cube([jig_lip_width, wheel_arch_length + jig_width * 2, jig_lip_height], center=false);

        // wheel arch
        #translate([jig_lip_width, spacer_width + jig_lip_width + jig_width, 0])
        cube([wheel_arch_height, wheel_arch_length, jig_thickness]);

    }

    // corner drill hole 1
    #translate([jig_lip_width + wheel_arch_height - corner_drill_dia/2, jig_lip_width + spacer_width + jig_thickness + corner_drill_dia/2, 0])
    cylinder(h=jig_thickness, d=corner_drill_dia);

    // corner drill hole 2
    #translate([jig_lip_width + wheel_arch_height - corner_drill_dia/2, jig_lip_width + spacer_width + jig_thickness + wheel_arch_length - corner_drill_dia/2, 0])
    cylinder(h=jig_thickness, d=corner_drill_dia);

    // create reinforcement
    translate([jig_lip_width + ((wheel_arch_height + jig_width) - reinforcement_width)/2, spacer_width + jig_lip_width + jig_width + ((wheel_arch_length - reinforcement_width)/2), 0])
    for (i = [0:reniforcement_dia+reinforcement_spacing:reinforcement_width]) { 
        for (i2 = [0:reniforcement_dia+reinforcement_spacing:reinforcement_width]) { 
            #translate([i * reinforcement_spacing, i2 * reinforcement_spacing, 0])
            cylinder(h=spacer_thickness, d=reniforcement_dia);
        }
    }



}




