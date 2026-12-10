// generic NEMA 17 stepper mount for 2020 extrusions

RES=24;

nema17mount();

include<tetraV20cfg.scad>
use<nema17.scad>
module atNema17() translate([0,0,28]) rotate([180,0,0]) children();
%atNema17() nema17();
%overlays();

dBolt=27;
oBolt=[0,-2,0];
module nema17mount() difference() {
    hull() {
        translate([0,0,15+10]) 
            onNema17mountHoles() cylinder(r=5,h=3,$fn=RES);
        translate(oBolt) pairY(dBolt-2) cylinder(r=9,h=3,$fn=RES);
    }
    
    translate([0,0,-1]) {
        scale([1,1,4]) nema17holes();
        onNema17mountHoles() cylinder(d1=1+M5head,d2=M5head-.05,h=1+15+9,$fn=RES);
        translate(oBolt) pairY(dBolt) {
            cylinder(d=4.95,h=20,$fn=RES/2);
            translate([0,0,6]) cylinder(d1=M5head,d2=M5head+1,h=30,$fn=RES);
        }
        
    }
    
    // belt clearance
    translate([0,0,15+2.5]) hull() {
        rotate([-90,0,0]) pairX(7) pairY(3)
            cylinder(r=2,h=50,$fn=RES/2);
    }
}


use<v20ext.scad>
belt_width = 6;
belt_z = 4; // 7;
belt_x = 5.6;
module overlays() {
  translate([0,100,-10]) rotate([90,0,0]) v20ext(200);

  // Timing belt (up and down).
  translate([0,0,belt_z + belt_width/2 + 10.6]) pairX(belt_x)
     cube([1.7, 500, belt_width], center=true);
    
  translate([0,0,7.5]) toothedPulley();
}

module nema17MountHoles() {
  // make central more superset of shaft
  cylinder(r=11+1, h=2*9+35, $fn=48,center=true);
  //#cylinder(r=2.5+.2, h=25, $fn=36);  // shaft

  for (a = [0:90:359]) {
    rotate([0, 0, a]) translate([15.5, 15.5, 0])
      cylinder(r=2.94/2+.1, h=20, $fn=11,center=true);
  }
}

module toothedPulley() difference() { cylinder(r=8,h=15.9,$fn=48);
    for (a=[0:360/20:355]) rotate([0,0,a])
        translate([0,6.5,6.8+.1]) linear_extrude(6.7+.1)
        polygon([[-3,0],[-.4,0],[0,-.7],[.4,0],[3,0],[4,2],[-4,2]]);
    
    // 20 indentations for teeth
}
