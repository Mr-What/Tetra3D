// slightly larger tetrahedral delta, 1500mm legs
// Draw the extrusions for cut-outs
// Put drawings for parts like apex and vertex in other files,
// and use this STL for cut outs.

RailTilt    =  16; // degrees
TowerRadius = 465; // at z==0 to center of extrusion
BaseExtLen  = 730; 
dBaseRail   =   0; // center of base rail this far outside the tower base triangle

BaseRailHeight = 40;

//RailTilt    =  15; // degrees
//TowerRadius = 440; // at z==0 to center of extrusion
//zApex       =1425; // apex height above table
//BaseExtLen = 690; 
//dBaseRail = 0;  // center of base rail this far outside the tower base triangle


//RailTilt = 17; // degrees
//TowerRadius = 490; // at z==0 to center of extrusion
//zApex =1410; // apex height above table
//BaseExtLen = 745; //800;  745 is max to get 2 from a 1500mm extrusion
//dBaseRail = -10;  // center of base rail this far outside the tower base triangle



//RailTilt = 10; // degrees
//TowerRadius = 310; // at z==0 to center of extrusion
//zApex =1480; // ? apex height above table
//BaseExtLen = 450;
//BaseRailHeight = 60;
//dBaseRail = 16;  // center of base rail this far outside the tower base triangle


TowerExtLen = 1500;  // length of extrusion

module ext20(len,kerf=.08) linear_extrude(len) ext2020cutOutProfile(kerf);


M5diam = 4.92;//4.88/2;
M5head = 8.62;//8.5;  // M5 socket head diameter
M5headH = 5;    // 5mm socket head height, uses 4mm hex drive
M3head = 5.36;
M3diam = 2.94;

module pairX(d) for(a=[-d,d]) translate([a,0,0]) children();
module pairY(d) for(a=[-d,d]) translate([0,a,0]) children();
module pairZ(d) for(a=[-d,d]) translate([0,0,a]) children();
module mirrorX(d=0) { translate([d,0,0]) children();
      mirror([1,0,0]) translate([d,0,0]) children(); }
module mirrorZ(d=0) { translate([0,0,d]) children();
      mirror([0,0,1]) translate([0,0,d]) children(); }

module boltM5(len=20,headLen=20,dHead=1,kerf=.06) {
    cylinder(d1=M5head+kerf,d2=M5head+dHead+kerf,h=headLen, $fn=RES);
    translate([0,0,-len]) cylinder(d=M5diam+kerf*1.3,h=len+1,$fn=RES/2);
}
module boltM3(len=20,headLen=20,dHead=1,kerf=.06) {
    cylinder(d1=M3head+kerf,d2=M3head+dHead+kerf,h=headLen, $fn=RES);
    translate([0,0,-len]) cylinder(d=M3diam+kerf*1.3,h=len+1,$fn=RES/2);
}

// M5 hole, but with flat area enforced around it for a washer
// common M5 washer d=10
module washerM5(len=20,d=11,t=2,kerf=.06) {
    cylinder(d1=d,d2=d+1,h=t,$fn=RES);
    translate([0,0,-len]) cylinder(d=M5diam+kerf*1.3,h=len+2+t,$fn=RES/2);
}
// for M3 with fender washer, d=9
module washerM3(len=20,d=10,t=2,kerf=.06) {
    cylinder(d1=d,d2=d+1,h=t,$fn=RES);
    translate([0,0,-len]) cylinder(d=M3diam+kerf*1.3,h=len+1+t,$fn=RES/2);
}


//%translate([0,0,2]) import("V-Slot 20x20.dxf"); ext2020cutOutProfile(0);
module ext2020cutOutProfile(kerf=.13) {
    square(20+2*kerf,center=true);
    for(a=[45:90:355]) rotate(a) hull() {
        translate([13.8,0]) circle(r=.5+kerf,$fn=12);
        translate([12,0]) square([.1,3],center=true);
    }
}
