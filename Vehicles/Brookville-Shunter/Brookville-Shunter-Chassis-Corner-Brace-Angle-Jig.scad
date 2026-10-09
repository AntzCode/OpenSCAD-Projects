block_width = 100;
block_height = 40;

bar_width = 38;
bar_thickness = 5.8;
bar_offset_bottom = 14;

bar_angle = 45;

dowel_diameter = 8;
dowel_offset_top = 10;
dowel_offset_edge = 50;

carve_width = 0;

draw_whole = false;
print_side_a = true;
print_side_b = false;



module draw_block() {

    difference() {
        // draw the block
        cube([block_width, block_width, block_height]);

        // draw the bar
        rotate([0, 0, bar_angle])
        translate([block_width/2, -block_width, bar_offset_bottom])
        cube([bar_width, block_width * 2, bar_thickness]);
        
        // draw the dowel hole
        translate([0, dowel_offset_edge, block_height - dowel_offset_top])
        rotate([90, 0, 90])
        cylinder(h=block_width * 2, d=dowel_diameter);
        
        
    }    
}

module draw_side_a() {
    hyp_length = sqrt(block_width * block_width + block_width * block_width);
    opp_length = ((block_width) / cos(45))/2;
        
    render()
    difference() {
        draw_block();
        
        translate([block_width - carve_width, block_width - carve_width, 0])
        cube([carve_width, carve_width, block_height]);

        translate([0, block_width, 0])
        rotate([0, 0, 135])
        translate([-hyp_length, 0, 0])
        cube([hyp_length, opp_length, block_height]);
    }
}

module draw_side_b() {
    hyp_length = sqrt(block_width * block_width + block_width * block_width);
    opp_length = ((block_width) / cos(45))/2;

    render()
    difference() {
        draw_block();
        
        translate([0, 0, 0])
        rotate([0, 0, -135])
        translate([-hyp_length, -opp_length, 0])
        cube([opp_length, hyp_length, block_height]);
    }
}

if(print_side_a) {
    draw_side_a();
}

if(print_side_b) {
    rotate([0, 0, 180])
    draw_side_b();
}

if(draw_whole) draw_block();
