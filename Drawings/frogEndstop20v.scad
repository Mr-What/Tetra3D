include <configuration.scad>;
use <microswitch.scad>;
//use <ext20v.scad>;
use <ext20.scad>;

use <tiltedDelta.scad>;

M2nutSize=4; // 3.9mm
M2nutDiam = M2nutSize / cos(30);
M2nutThick=1.5;

M2socketHeadD = 3.5;
M2socketHeadThick=1.7;

m5rad = 4.92/2;//4.88/2;
m5_head_radius = 8.62/2;//8.5/2;  // 5mm head height, uses 4mm hex drive

RES=24;  // make larger for final production render

translate([0,8,1]) rotate([90,0,180]) microswitchEndstop20vFrog();

%translate([0,-31,0]) import("frogCarriage60_20v_proxy.stl");

//M2Tnut();


//Plain endstop for 7.7mm thick linear bearing
module endstop20v(fuzz) {
    color([0,0,1,.005]) translate([0,20,-10]) rotate([90,0,0]) ext20(40,0);
    %translate([-6,-30,0]) cube([12,20,7.7]);  // linear rail
    difference() {
        union() {
            translate([0,0,2+4]) hull() {
                pairX(8) pairY(8) pairZ(4) sphere(2,$fn=RES);
            }
            translate([0,0,-1]) pairY(6) hull() pairY(1)
                scale([2,1,1]) cylinder(r1=1,r2=1.5,h=1.1,$fn=RES/2);
        }
        
        // M3 screw hole
        //cylinder(r=1.5+fuzz,h=60,center=true,$fn=RES/2);
        //translate([0,0,5]) cylinder(r1=
        translate([0,0,9]) M3screwHole(20,6,fuzz);
        //cube(100);
    }

 
    
}

module M2socketHead(len=10) union() {
    cylinder(d1=M2socketHeadD-.05,d2=M2socketHeadD+.2,h=6,$fn=RES/2);
    translate([0,0,-len]) cylinder(d=2,h=len+.1,$fn=RES/2);
}
module M2nut() cylinder(d1=M2nutDiam-.05,d2=M2nutDiam+.3,h=6,$fn=6);
module M2Tnut() difference() {
    union() {
        translate([-5,-3,0]) cube([10,6,4.3]);
        hull() {
            translate([-5,-3,0]) cube([10,6,.1]);
            translate([-5,-4.5,3-.2]) cube([10,9,.2]);
        }
    }
    translate([0,0,-1]) cylinder(d=2,$fn=RES/2,h=10);
    translate([0,0,1.4]) rotate([180,0,0]) M2nut();
}

module pairX(d) for(a=[-d,d]) translate([a,0]) children();
module pairY(d) for(a=[-d,d]) translate([0,a]) children();
module pairZ(d) for(a=[-d,d]) translate([0,0,a]) children();

module microswitchEndstop20vFrog(fuzz=0) {
    %translate([2.5,6,-7.5]) rotate([0,0,180]) microswitch();
  
    difference() {
        translate([2.3,.7,0]) union() {
            hull() {
                pairX(10) pairZ(2) sphere(2.3,$fn=RES);
                translate([-2,0,8]) pairX(8) sphere(2.3,$fn=RES);
            }
            hull() {
                translate([-2,0,8]) pairX(8) sphere(2.3,$fn=RES);
                translate([-2.3,0,15]) rotate([-90,0,0]) {
                    rotate_extrude($fn=RES)
                       translate([6,0]) circle(2.3,$fn=RES);
                    translate([0,0,4.5]) rotate_extrude($fn=RES)
                       translate([3.5,0]) circle(1.5,$fn=RES);
                }
            }
            // hard to print with tab.  use nut on central M2 bolt
            // to keep from twisting
            //translate([-2.3,-4,6]) hull() pairZ(2) rotate([-90,0,0])
            //    cylinder(r1=1.5,r2=2.5,h=3,$fn=RES/2);
        }
        
      translate([5,0,0]) microswitchHoles(-.2); // make smaller, to thread M2
      translate([0,4,15]) rotate([-90,0,0]) M3screwHole(20,8,0.05);
    }
}
