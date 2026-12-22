// slightly larger tetrahedral delta, 1500mm legs
// Draw the extrusions for cut-outs
// Put drawings for parts like apex and vertex in other files,
// and use this STL for cut outs.

include<tetraV20cfg.scad>

tetraExtrusions();

//%translate([0,0,zApex]) circle(r=40,$fn=66);
//%translate([0,0,  71]) circle(d=380+193*0+120,$fn=90);

c60 = cos(60);
BaseRadius = c60 * TowerRadius + dBaseRail;  // center of base rail to z axis

// extra drawing, but with the end cutouts to make foot
%translate([0,-BaseRadius+50,0])
rotate([90,90-RailTilt,-90]) translate([-20,0,0]) baseRail(40,.1);

module tetraExtrusions(kerf=.1) for (a=[-120,0,120]) rotate(a) {
    translate([0,TowerRadius,0])
        rotate([RailTilt,0,0]) ext20(TowerExtLen,kerf);
    translate([0,-BaseRadius,BaseRailHeight]) baseRail(BaseExtLen,kerf);
}

// add extra cut-outs for vertex
module baseRail(len,kerf) rotate([0,90,0]) union() {
    translate([0,0,-len/2-kerf]) ext20(len+2*kerf,kerf);
    mirrorZ(len/2+.3) difference() {
        hull() pairX(10) pairY(10) sphere(d=1,$fn=18);
        translate([0,0,1.5]) hull() pairX(7) pairY(7) sphere(r=2,$fn=24);
    }
}
