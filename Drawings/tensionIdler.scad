// 50-60mm tension screw for spring
// Hopefully, all you will need to do is set BeltClearance
// for your carriage mount.
// Printed frog carriage, 6mm belt edge is 15mm from tower face
// commercial on linear slides, 20mm from tower face

RES=24;

BeltClearance = 15;//20;
BeltWidth=6;
CenterHeight = BeltClearance + BeltWidth/2;

CR=2;  // corner radius

$t=0;  // 0..1 for animation

//VERS=1;  // original bolted fork, with dual m3 tensioners
//VERS=2;  // lighter version.  Perhaps problematic because stiffer may be better
VERS=3;  // xtra stiff, see if single M5 tensioner can be sufficient

%armProxy();

if (VERS == 1) {  // original, bolted fork, dual M3 tensioners
    // oops.  lost.
} else if(VERS == 2) {
  translate([45-10*$t,0,0]) {
    translate([0,0,23]) { %mirror([0,0,1]) idlerClampLite();
    idlerClampLite();}}
  screwBaseLite();
} else if (VERS==3) {
  translate([45-10*$t,0,0]) {
    translate([0,0,CenterHeight]) { %mirror([0,0,1]) idlerClamp();
    %idlerClamp();}}
  screwBase(true);
}
//#translate([-12-15,0,30]) cube([55,2,2]); // estimate tension screw length
//#translate([20,0,0]) cube(5); // check if M5 socket head will fit under fork

use <util.scad>;

thickM5 = 4.5;  // for M5-10-12mm socket head
//thickM5 = 2.5;  // for M5-8mm socket head

module screwBase(withSpring=false) difference () { screwBaseBody();
    if (BeltClearance > 19)
        translate([-5,0,thickM5]) pairX(17) M5socketHeadHole();
    else {
        // fork won't clear M5 bolt head
        translate([-22,0,thickM5]) M5socketHeadHole();
        *translate([-2,0,-1]) cylinder(d=5,h=25,$fn=RES/2);
        // Head barely clears at 2.47 above rail
        translate([15,0,2.47-.3]) {
            cylinder(d1=5.3,d2=5.5,h=6,$fn=RES);
            cylinder(d=3,h=16,center=true,$fn=RES/2);
        }
        
    }
    translate([-13,0,CenterHeight])  rotate([0,-90,0]) {// M3 hole
        // we want 3mm hole a little tight/force fit to be stiff
        translate([0,0,-30]) cylinder(d=2.9,h=40,$fn=RES/2);
        translate([0,0,-1]) if(withSpring)
             cylinder(d=6,$fn=RES,h=10); // seat for OD 6mm spring
        else cylinder(d1=5.3,d2=5.6,h=10,$fn=RES); // M3 sockethead
    }
    translate([17,0,CenterHeight]) idlerBrace(CR+.05);
}

module idlerClamp() difference() { idlerClampBody();
    cylinder(d=5+.1,h=55,center=true,$fn=RES);
    translate([-21,0,0]) rotate([0,90,0]) {
        cylinder(d=3,h=40,center=true,$fn=24);
        // nyloc diameter 6.0mm, total height 4
        rotate(30)
            //cylinder(d1=6.1,d2=6.4,h=5,$fn=6);  // captured
            cylinder(d1=6.1,d2=6.4,h=15.1,$fn=6);  // open
    }
    translate([-20-8+3,-4  ,0]) rotate([180,0,0]) key(0);
    translate([-20+4+3, 4.8,0]) rotate([180,0,0]) key(-.1,1,2);
    //translate([-40,0,-20]) cube(50);
}

module idlerClampBody() union() { //%idlerClampBodyFull();
    translate([0,0,-9]) idlerSide();
    translate([-17,0,0]) idlerBrace();
}
//module idlerClampBodyFull() union() {
//    mirrorZ(-8.5) idlerSideFull();
//    translate([-20,0,0]) idlerBrace();
//}
module idlerBrace(r=CR) union() {
    dTop = (r>CR) ? 8 : 0;  // make taller for cut-out
    hull() translate([-3,0,0]) pairX(8) pairY(4.5) {
        translate([0,0,-10.5]) corner(r);
        translate([0,0,dTop-1  ]) cylinder(r=r,h=1,$fn=RES/2);
    }
    if(r==CR) { // actual fork, not cut-out
        translate([-8, 4  ,0]) key(-.1);
        translate([ 4,-4.8,0]) key(0,1,2);
    }
}
module key(slop=.1,len=1.5,d=2.8) translate([0,0,-.05]) hull() pairX(len)
    cylinder(d1=d+slop,d2=1+slop,h=1+slop,$fn=RES/2);

module idlerSide() {
    translate([0,0,2.5]) cylinder(d1=11,d2=7,h=2,$fn=RES);
    hull() { baseTorus();
        translate([-12,0,0]) pairY(4.5) pairZ(1.5)
        rotate([0,90,0]) cylinder(r=CR,h=1,$fn=RES);
    }
}
//module idlerSideFull() {
//    translate([0,0,2]) cylinder(d1=9,d2=6.5,h=2,$fn=RES);
//    translate([-6,0,0]) hull()  pairX(6) baseTorus();
//}

module baseTorus() rotate_extrude($fn=2*RES)
    translate([4.5,0]) pairY(1.5) circle(CR,$fn=RES);

module screwBaseBody() translate([2,0,0]) hull() {
    translate([-7,0,CR]) pairX(23) pairY(10-CR) corner();
    translate([-29,0,6]) pairY(6) corner();
    translate([9-2,0,CenterHeight+2]) pairX(9) pairY(10-CR) corner();
    translate([-13,0,CenterHeight+2])  pairY(7-CR) corner();
}



module armProxy() {
    *translate([0,0,CenterHeight]) difference () {
        cylinder(d=18,h=8.6+.2,$fn=36,center=true);
        cylinder(d=12,h=10,$fn=36,center=true); //diameter, to outside of teeth
    }
    translate([-30,0,-10]) cube([120,20,20],center=true);
    translate([40,0,CenterHeight]) pairY(6) cube([80,2,BeltWidth],center=true);
    //%translate([8,0,0]) cube(20);  // 20mm to bottom of belt
    //%cube(4);  // M5 nuts often 4mm thick
}

module corner(r=CR) sphere(r,$fn=RES);
