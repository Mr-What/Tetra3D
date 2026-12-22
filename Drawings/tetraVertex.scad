// vertex for 16 deg tilt rails on tetrahedral frame of 2020 extrusions
RES=24;

include<tetraV20cfg.scad>
use<tetraV20.scad>

vertex();



// let vertex origin be above the base of tower C (center)
module vertex() difference() { 
    translate([0,0,BaseRailHeight]) baseVertexShell();
    
    #translate([0,-TowerRadius,0]) tetraExtrusions(.1);
    
    // ----------------------- Main openings in base triangle
    translate([0,0,BaseRailHeight]) {
        hull() {
            translate([0,0,-22]) {
                translate([0,-45]) rotate([7,0,0])
                    cylinder(r1=7, r2=10,h=60,$fn=RES);
                translate([0,-75]) pairX(16) cylinder(r=6,h=1,$fn=RES);
            }
            translate([0,-77,18]) pairX(20) cylinder(r=6,h=1,$fn=RES);
        }

        hull() {
            translate([0, -92,-20]) pairX(28) cylinder(r=6,h=40,$fn=RES);
            translate([0,-120,0]) cube([107,1,40],center=true);
        }
        
        // ------------- rail carve-outs
        mirrorX(0) onRailCA(77.) {
            hull() {
                translate([0,0,17]) rotate(-30) cube([21,80,15],center=true);
                translate([8,20,40]) cylinder(r=6,h=1,$fn=RES/2);
            }
            rotate(-30) translate([-20,0,0])cube([21,80,21],center=true);
        }
    }
    
    // ------------------------------------ base rail bolts
    mirrorX(0) {
        translate([0,0,BaseRailHeight]) {
            // These heads are hard to reach with screwdriver or hex wrench. 
            // we may need some hex-heads for this.
            onRailCA( 58) rotate([0,90,-30])
                translate([0,0,15-3*0]) washerM5(t=22);

            onRailCA(100) rotate([0,90,-30]) translate([0,0,15]) washerM3();
            
            // we can use washers on flat bottom
            for(d=[47,103]) onRailCA(d) boltM3();
        }
    }

    // sideways bolts on tower
    for(z=[36,71]) translate([0,-z/tan(90-RailTilt),z])
        mirrorX(16) rotate([0,90,0]) boltM5(20);

    // inside tower bolts
    for(dz=[3,36]) rotate([RailTilt,0,0]) translate([0,-10.3-10,BaseRailHeight+dz])
        rotate([90,0,0]) boltM5();
}

cr=4;  // corner radius
module corner() sphere(r=cr,$fn=RES/2);

%rotate(180) import("tetraFoot16.stl");

module baseVertexShell() hull() {
    // outside edge of tower
    dY=26;
    mirrorX(11) translate([0,-2,-11]) rotate([RailTilt+90,0,0]) {
        translate([0,dY,0]) pairY(dY) corner();
        translate([2,2*dY,21]) corner();
    }
    
    mirrorX(0) {
        onRailCA(110) rotate(-30) translate([-10+cr+.1,0,-11]) corner();
        onRailCA(105) rotate(-30) translate([ 10      ,0,-15])
            cylinder(r=cr,h=23,$fn=RES/2);
    }
}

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
