// mount to (usually 2020) extrusion slots with a band around
// the gearhead on a nema17.
RES=24;

GearBoxDiam = 36;
Dbolt=28;
Thick=6;

include<tetraV20cfg.scad>

%translate([0,0,-10]) cube([100,20,20],center=true);

gearheadRingMount();

// add little ribs to clamp the gearhead, less free to turn
translate([0,0,GearBoxDiam/2]) for (a=[-60,60]) rotate([0,a,0])
    #translate([0,0,GearBoxDiam/2-.3]) rotate([90,90,0])
        scale([1.5,1,1]) cylinder(d=1,h=18,$fn=3,center=true);

module gearheadRingMount() difference() { gearheadRingMountBody();
    translate([0,0,5]) pairX(Dbolt) boltM5(headLen=30);
    hull() { translate([0,0,-1]) cube([GearBoxDiam,22,1],center=true);
        translate([0,0,GearBoxDiam/2-.3]) rotate([90,0,0])
            cylinder(d=GearBoxDiam,h=22,center=true,$fn=RES*2);
    }
}

module gearheadRingMountBody() intersection() {
    translate([0,0,50]) cube([100,20,100],center=true);
    
    hull() {
        pairX(Dbolt) cylinder(d=20+3,h=3,$fn=RES);
        translate([0,0,GearBoxDiam/2]) rotate([90,0,0]) pairZ(10-Thick+2)
            rotate_extrude($fn=2*RES)
                translate([GearBoxDiam/2,0,0]) circle(r=Thick,$fn=RES);
    }
}
