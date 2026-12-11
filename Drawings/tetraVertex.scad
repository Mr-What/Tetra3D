// vertex for 16 deg tilt rails on tetrahedral frame of 2020 extrusions
RES=24;

include<tetraV20cfg.scad>
use<tetraV20.scad>

vertex();


// Hi-res render must be for print.  Tilt to make bottom flat.
TiltForPrint = 3.5;
PrintTilt = (RES>40) ? TiltForPrint : 0;

// let vertex origin be above the base of tower C (center)
module vertex() rotate([PrintTilt,0,0]) difference() { 
    translate([0,0,BaseRailHeight]) baseVertexShell();
    
    #translate([0,-TowerRadius,0]) tetraExtrusions(.1);
    
    // ----------------------- Main openings in base triangle
    translate([0,0,BaseRailHeight]) {
        hull() {
            translate([0,0,-22]) {
                translate([0,-48]) cylinder(r=8,h=60,$fn=RES);
                translate([0,-75]) pairX(16) cylinder(r=6,h=1,$fn=RES);
            }
            translate([0,-77,18]) pairX(20) cylinder(r=6,h=1,$fn=RES);
        }

        hull() {
            translate([0, -92,-20]) pairX(28) cylinder(r=6,h=32,$fn=RES);
            translate([0,-120,0]) cube([107,1,40],center=true);
        }
        
        // ------------- rail carve-outs
        mirrorX(0) onRailCA(77.) {
            translate([0,0,20]) rotate(-30) cube([21,80,21],center=true);
            rotate(-30) translate([-20,0,0])cube([21,80,21],center=true);
        }
    }
    
    // ------------------------------------ base rail bolts
    mirrorX(0) {
        translate([0,0,BaseRailHeight]) {
            // These heads are hard to reach with screwdriver or hex wrench. 
            // we may need some hex-heads for this.
            onRailCA( 58) rotate([0,90,-30]) translate([0,0,15]) washerM5(t=22);

            onRailCA(100) rotate([0,90,-30]) translate([0,0,15]) washerM3();
            
            onRailCA( 47) translate([0,0,-17.6+.7]) rotate([180,0,0]) boltM3();
            onRailCA(103) translate([0,0,-14.8+.7]) rotate([180,0,0]) boltM3();
        }
    }

    // sideways bolts on tower
    for(z=[30,55]) translate([0,-z/tan(90-RailTilt),z])
        mirrorX(16) rotate([0,90,0]) boltM5(20);

    // inside tower bolt
    rotate([RailTilt,0,0]) translate([0,-10.3-5,BaseRailHeight+2])
       rotate([90,0,0]) boltM5();
    
    // make bottom flat for printing
    translate([0,-40,17]) rotate([-TiltForPrint,0,0])
        cube([150,150,10],center=true);
}

cr=4;  // corner radius
module corner() sphere(r=cr,$fn=RES/2);

%rotate(180) import("tetraFoot16.stl");

module baseVertexShell() hull() {
    // outside edge of tower
    pairX(11) translate([0,-13.2,28]) rotate([RailTilt-90,0,0])
            translate([0,24,0]) pairY(24) corner();
    
    mirrorX(0) {
        onRailCA(110) rotate(-30) translate([-10+cr+.1,0,-11]) corner();
        onRailCA(105) rotate(-30) translate([ 10      ,0,-14])
            cylinder(r=cr,h=23.8,$fn=RES/2);
        onRailCA( 10) translate([0,0,-20]) cylinder(r=9.8,h=10,$fn=RES/3);
    }
}

/*
module baseVertexShell1() union() {
    hull() {
        // outside edge of tower
        pairX(11) translate([0,-13.2,28]) rotate([RailTilt-90,0,0])
            translate([0,24,0]) pairY(24) corner();
        mirrorX(0) {
            onRailCA(37.5) rotate(-30) translate([6.1,0,-2-2])
                cube([32,.1,23.8+4],center=true);
        }
    }
    hull() mirrorX(0) {
        onRailCA(110) rotate(-30) translate([-10+cr+.1,0,-11]) corner();
        onRailCA(105) rotate(-30) translate([ 10      ,0,-14])
            cylinder(r=cr,h=23.8,$fn=RES/2);
        onRailCA( 10) translate([0,0,-20]) cylinder(r=9.8,h=10,$fn=RES/3);
        translate([0,-60,-2.5]) cube([1,100,25],center=true);
    }
}
*/

// base rail AC has slope tan(60), and intercept at 
//   TowerRadius + dBaseRail/cos(60)
// make a function to a given distance along rail CA
c60 = cos(60);  // x component of rail direction
s60 = sin(60);  // y component of rail direction
t30 = tan(30);
// ??? y0 = dBaseRail / c60;
y0 = dBaseRail * (1/(t30*t30)+1);
c30 = cos(30); s30 = sin(30);
module onRailCA(d) translate([-s30*d, y0-c30*d,0*BaseRailHeight]) children();
//%translate([0,0,BaseRailHeight]) onRailCA(100) sphere(10);
