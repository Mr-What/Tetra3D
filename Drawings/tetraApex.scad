// vertex for 10 deg tilt rails on tetrahedral frame of 2020 extrusions
RES=24;

ApexZ=1423; // apex base z center, above table

include<tetraV20cfg.scad>
use<tetraV20.scad>

ApexR = TowerRadius - ApexZ / tan(90-RailTilt); // to center of rail at AZ
sRT = sin(RailTilt);
cRT = cos(RailTilt);
echo(ApexR,sRT,cRT);

//check that these are in center of tower extrusions
//%atTower() translate([0,ApexR]) sphere(10,$fn=60);

//rotate([180,0,0])
apex();

module apex() difference() {
    apexShell();
    
    #translate([0,0,-ApexZ]) tetraExtrusions(.1);
    //import("tetraRails1500.stl");

    
    atTower() {
        translate([0,ApexR,0]) mirrorX(0)
            translate([-15,0,0]) rotate([0,-90,0]) boltM5();
        
        // Note: shift out 10 for half extrusion width, and
        // another 5 for plastic width.
        //    we can use 10mm bolts
        downTower(9) rotate([90+RailTilt,0,0]) translate([0,0,15]) boltM5();
        //use washer on inside, hex-head to tighten, not socket
        // at -7 we could use allen driver
        downTower(-7-3) rotate([90+RailTilt,0,0]) 
            cylinder(d=M3diam+.15,h=50+0*100,$fn=RES/2);
    }
    
    translate([0,0,-20]) hull() atTower()
        translate([0,32,0]) pairX(10)
            rotate([RailTilt,0,0]) cylinder(d=10,h=40,$fn=RES/2);
}

module atTower() for(a=[-120,0,120]) rotate(a) children();
module downTower(d) translate([0,ApexR+sRT*d,-cRT*d]) children();

cr=4;
module corner() sphere(r=cr,$fn=RES);
xyo=10/sin(90-RailTilt);  // from center of tower to outside surface, xy direction
module apexOutsideEdge() translate([0,ApexR+xyo-cr-.11,0])
        rotate([RailTilt,0,0]) pairX(10) pairZ(11) corner();

module apexShell() union() {
  tLo = 30;  // this far down tower for lowest edge of support
    hull() atTower() apexOutsideEdge();
    // add braces below
    atTower() hull() { apexOutsideEdge();
        downTower(tLo) translate([0,xyo-cr-3,0]) pairX(10) corner();
        translate([0,ApexR-25]) rotate([RailTilt,0,0]) translate([0,0,-11])
            pairX(28.1) corner();
    }
}
