// vertex for 10 deg tilt rails on tetrahedral frame of 2020 extrusions
RES=24;

include<tetraV20cfg.scad>

difference() { footShell();
    import("tetraV20towerBottom16.stl");
    #translate([0,-10,11]) rotate([90-RailTilt,0,0])
        cylinder(d=3.1,h=20,center=true,$fn=RES/3);
}

module corner() sphere(r=3,$fn=RES);

dInside=12;

module footShell()  hull() {
    translate([0, dInside+1,-2]) pairX(10.5) corner();
    translate([0, dInside  , 6]) pairX(10.5) corner();
    
    // outside face must be parallel to tower leg for
    //   retainer screw to sit flish on face.
    translate([0,-12,-2]) rotate([90-RailTilt,0,0])
        translate([0,8,0]) pairX(10.5) pairY(8) corner();
}
echo("foot is ",2+3,"mm below z==0"); // lower z ord + sphere radius
