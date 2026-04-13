include <BOSL2/std.scad>

BOARD_DEPTH = 124;
BOARD_WIDTH = 74;
BOARD_HEIGHT = 14;
BOARD_CONNECTOR_DEPTH = 9.5;
BOARD_CONNECTOR_WIDTH = 73;
BOARD_CONNECTOR_HEIGHT = 13;

BOARD_BOTTOM_SCREW_X = 3.5;
BOARD_BOTTOM_SCREW_Y = 3.2;
BOARD_TOP_SCREW_X = 3.5;
BOARD_TOP_SCREW_Y = 9.5;

BOARD_POSTS_HEIGHT = 15;

m3_clear = 4;
m3_insert = m3_clear + 0.2;

board_depth_margin = 25;
board_width_margin = 15;
board_height_margin = 20;
board_connector_width_margin = 4;
board_connector_height_margin = 2;
wall_t = 3;
box_rounding = 5;


$fn = 256;

module flanges(h, screw = false, insert=false) {
    for (a = [0, 120, 240])
        rotate([0, 0, a])
            translate([0, dew_shield_r + extra_diameter - wall_t + 1, 0])
                if (screw)
                    if (insert)
                        cylinder(d = m3_insert,         h = h + 2, center = true);
                    else
                        cylinder(d = m3_clear,         h = h + 2, center = true);
                else
                    cylinder(d = m3_head_d * 1.4,  h = h, center = true); 
 }

 module board(){
     difference() {
        difference() {
             difference(){
                 difference(){
                    union(){
                        cube([BOARD_WIDTH, BOARD_DEPTH, BOARD_HEIGHT]);
                        translate([-board_connector_width_margin/2, BOARD_DEPTH, -(BOARD_CONNECTOR_HEIGHT + board_connector_height_margin)/2])
                            cube([BOARD_CONNECTOR_WIDTH + board_connector_width_margin, BOARD_CONNECTOR_DEPTH, BOARD_CONNECTOR_HEIGHT + board_connector_height_margin]);
                    }
                    translate([BOARD_BOTTOM_SCREW_X + m3_clear/2, BOARD_BOTTOM_SCREW_Y + m3_clear/2, BOARD_HEIGHT/2])
                        cylinder(h=BOARD_HEIGHT + 2, r=m3_clear/2, center = true);
                 }
                 translate([BOARD_WIDTH - (BOARD_BOTTOM_SCREW_X + m3_clear/2), BOARD_BOTTOM_SCREW_Y + m3_clear/2, BOARD_HEIGHT/2])
                    cylinder(h=BOARD_HEIGHT + 2, r=m3_clear/2, center = true);
             }
             translate([BOARD_TOP_SCREW_X + m3_clear/2, BOARD_DEPTH - (BOARD_TOP_SCREW_Y + m3_clear/2), BOARD_HEIGHT/2])
                cylinder(h=BOARD_HEIGHT + 2, r=m3_clear/2, center = true);
         }
         translate([BOARD_WIDTH - (BOARD_TOP_SCREW_X + m3_clear/2), BOARD_DEPTH - (BOARD_TOP_SCREW_Y + m3_clear/2), BOARD_HEIGHT/2])
            cylinder(h=BOARD_HEIGHT + 2, r=m3_clear/2, center = true);
     }
 }

 module body(){
    translate([0, -board_depth_margin/2, (BOARD_HEIGHT + board_height_margin + 2*wall_t)/2])
    difference() {
        cuboid([BOARD_WIDTH + 2*board_width_margin + 2*wall_t, BOARD_DEPTH + board_depth_margin + wall_t, BOARD_HEIGHT + board_height_margin + 2*wall_t], rounding=box_rounding);
        cuboid([BOARD_WIDTH + 2*board_width_margin, BOARD_DEPTH + board_depth_margin, BOARD_HEIGHT + board_height_margin], rounding=box_rounding);
    }
 }
 
 module body_with_connector_hole(){
    difference(){
        translate([BOARD_WIDTH/2, BOARD_DEPTH/2 + BOARD_CONNECTOR_DEPTH, -BOARD_POSTS_HEIGHT])
            body();
        translate([0, box_rounding, 0])
            board();
    }
 }
 
 module board_posts(d){
    h = BOARD_POSTS_HEIGHT; 
    union(){
        translate([BOARD_BOTTOM_SCREW_X + d/2 - 1, BOARD_BOTTOM_SCREW_Y + d/2, -h/2])
            difference(){
            cylinder(h=h, r=d/2 + 2, center = true);
            cylinder(h=h + 2, r=d/2, center = true);
            }
        translate([BOARD_WIDTH - (BOARD_BOTTOM_SCREW_X + d/2) + 1, BOARD_BOTTOM_SCREW_Y + d/2, -h/2])
            difference(){
            cylinder(h=h, r=d/2 + 2, center = true);
            cylinder(h=h + 2, r=d/2, center = true);
            }
        translate([BOARD_TOP_SCREW_X + d/2 - 1, BOARD_DEPTH - (BOARD_TOP_SCREW_Y + d/2), -h/2])
            difference(){
            cylinder(h=h, r=d/2 + 2, center = true);
            cylinder(h=h + 2, r=d/2, center = true);
            }
        translate([BOARD_WIDTH - (BOARD_TOP_SCREW_X + d/2) + 1, BOARD_DEPTH - (BOARD_TOP_SCREW_Y + d/2), -h/2])
            difference(){
            cylinder(h=h, r=d/2 + 2, center = true);
            cylinder(h=h + 2, r=d/2, center = true);
            }
      }
 }
 
 module body_posts(d) {
     h = (BOARD_HEIGHT + board_height_margin + 2*wall_t);
     width_border = 10;
     depth_border = 10;
     union(){
        translate([-board_width_margin - box_rounding/2 + width_border, -board_depth_margin + BOARD_CONNECTOR_DEPTH - box_rounding/2 + depth_border, h/2 - BOARD_POSTS_HEIGHT])
            cylinder(h=h, r=d/2, center = true);
        translate([BOARD_WIDTH + board_width_margin - width_border, -board_depth_margin + BOARD_CONNECTOR_DEPTH - box_rounding/2 + depth_border, h/2 - BOARD_POSTS_HEIGHT])
            cylinder(h=h, r=d/2, center = true);
        translate([-board_width_margin - box_rounding/2 + width_border, BOARD_DEPTH + BOARD_CONNECTOR_DEPTH - depth_border, h/2 - BOARD_POSTS_HEIGHT])
            cylinder(h=h, r=d/2, center = true);
        translate([BOARD_WIDTH + board_width_margin - width_border, BOARD_DEPTH + BOARD_CONNECTOR_DEPTH - depth_border, h/2 - BOARD_POSTS_HEIGHT])

            cylinder(h=h, r=d/2, center = true);
      }
 }
 
 module body_with_posts(){
     difference(){
        union(){
            body_with_connector_hole();
            board_posts(m3_insert);
            body_posts(m3_insert + 4);
        }
        translate([0, 0, 15])
        body_posts(m3_insert);
     }
 }
 
 module USB(){
    rotate([0, 0, 90])
    hull(){
       translate([8, 0, 0]) cylinder(h=10, r=4, center=true);
       cylinder(h=10, r=4, center=true);
    }
}
 
 module body_precut(){
     difference(){
        difference(){
            difference(){
                difference(){
                    body_with_posts();
                    translate([BOARD_BOTTOM_SCREW_X + 5, BOARD_DEPTH - BOARD_TOP_SCREW_Y - 25, 30])
                        cylinder(h=8, r=3, center = true);
                }
                translate([BOARD_BOTTOM_SCREW_X + 5 , BOARD_BOTTOM_SCREW_Y + 12, 20])
                    //cube([10,10,10], center = true);
                    cylinder(h=12, r=6, center = true);
             }
             translate([90, BOARD_BOTTOM_SCREW_Y + 43, 8])
                rotate([0, 90, 0]) USB();  
         }
         translate([90, BOARD_BOTTOM_SCREW_Y + 14, 15])
            rotate([0, 90, 0]) USB();  
     }
 }
 //body_precut();
 //body_with_posts();
//%color("orange", 0.5) cutter();
//%color("green", 0.2) body_precut();
 
//%color("orange", 0.5) board();

/*
color("green", 0.5)
    translate([(BOARD_WIDTH + board_depth_margin)/2 -5 , (BOARD_DEPTH + 2*board_depth_margin)/2 -10, (BOARD_HEIGHT + 2*board_height_margin)/2 -10])
    body();
*/
 //body_with_connector_hole();
 //%color("green", 0.5) body_with_connector_hole();
 //board_posts(m3_insert);

 
 module cutter(){
    translate([-20, -20, 15])
    cube([BOARD_WIDTH + 60, BOARD_DEPTH + 60, 40]);
 }
 
 module top_part(){
    intersection(){
        body_precut();
        cutter();
    }
 }
 
 module bottom_part(){
    difference(){
        body_precut();
        cutter();
    }
 }
 
 module top_part_TRSIO(){
    difference(){
        top_part();
        rotate([0,0,90])
        translate([10, -48, 23])
        linear_extrude(height=4) text("TRS-IO", size=20);
        //rotate([0,0,90])
        //translate([20, -58, 23])
        //linear_extrude(height=4) text("Model III, v2.2b", size=8);
 }
 }
 
//top_part_TRSIO();
bottom_part();
  