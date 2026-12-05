echo("absolute rotary encoder disc with parametric design");
bit_count=8;
//disk position count number will be given as exponention of 2 by this number
encoder_circle_thickness=1;
//thickness of rgeater disck with holes
wall_circle_thickness=1;
//in mm thickness of circle wall between slit circles, usable for make light-isolated slots for slits
wall_circle_width=0.2;
//in mm width of wall between slit circles
slit_circle_thickness=1;
//in mm thickness of a slit circle
slit_circle_width=0.1;
//in mm width of a slit circle
base_radius=10;
//in mm radius of base round
base_thickness=1;
// in mm thickness of base round that will be sit on a shaft
shaft_hole_type=6;
//type of shaft hole where:
//0 - round, measure mean radius
//1 - round for grooved shaft  
//2 - torx, if you wish to use module star below (from examples->functions->comprehensions
//3 and more - number of polygon sides, fo triangle type 3, for hexagonal hole type 6, measurement made ISO 2936 S as for hexagonal key numbers.
shaft_hole_measure=5;
//in mm radius or polygon side of shaft hole or torx number where T2 goes as 2
groove_height=3;
// only for 1 type round for grooved shaft axis, measured as radius minus groove height in mm
shaft_hole_tolerance_value=1;
//according to material and making method can change this measure was made for make sure that your disc sit tightly on shaft
hollow_hole=true;//if you no need for hollow hole for shaft place falce, then thickness of cover will be same as wall_circle_thickness 
fn_set=150;//go up there for make more round circle shapes, for 12 bit encoder 150 looks good
module star(num, radii) 
{
  function r(a) = (floor(a / 10) % 2) ? 10 : 8;
  polygon([for (i=[0:num-1], a=i*360/num, r=radii[i%len(radii)]) [ r*cos(a), r*sin(a) ]]);
}
module arc( innerradius, radius, height, startdegrees, enddegrees ) 
{
    rotate([0,0,startdegrees]) arc2( innerradius, radius, height, enddegrees-startdegrees ) ;
}

module arc2( innerradius, radius, height, degrees ) 
{
    $fn=fn_set;
    
    render() 
    {
            if( degrees > 180 )
            {
                difference()
                {
                  difference()
                    {
                        cylinder( r=radius, h=height );
                        cylinder( r=innerradius*1.0001, h=height );
                    }
                    rotate([0,0,-degrees]) arc( innerradius,radius*1.0001, height*1.0001,  360-degrees) ;                    
                }
            }
            else
            {        
                difference() 
                {    
                    // Outer ring
                    rotate_extrude()
                        translate([innerradius, 0, 0])
                            square([radius - innerradius,height]);// Cut half off
                    translate([0,-(radius+1),-.5]) 
                        cube ([radius+1,(radius+1)*2,height+1]);// Cover the other half as necessary
                    rotate([0,0,180-degrees])
                    translate([0,-(radius+1),-.5]) 
                        cube ([radius+1,(radius+1)*2,height+1]);
                }
            }       
    }
}

difference(){
    linear_extrude(encoder_circle_thickness) {
    difference(){
        circle(r=base_radius+wall_circle_width*bit_count+slit_circle_width*(bit_count+1)+wall_circle_width,$fn=fn_set);
        if (hollow_hole==true)
           if (shaft_hole_type>=3) 
               circle(r=shaft_hole_measure*shaft_hole_tolerance_value, $fn=shaft_hole_type);
           //else if (shaft_hole_type==2){}
           else if (shaft_hole_type<=1) circle(r=shaft_hole_measure*shaft_hole_tolerance_value, $fn=fn_set); 
          else {circle(r=shaft_hole_measure*shaft_hole_tolerance_value, $fn=fn_set);
           }
       
    }
}
    for (z=[1:bit_count]) {
        change=(slit_circle_width+wall_circle_width)*z;
        degree=360/pow(2,z);
        slit_count=(pow(2,z));
        for (b=[0:slit_count-1]) {
            d=pow(-1,b);
            i=b*degree*d;
            j=i+degree;
          if (i>=0) {
              arc(innerradius=base_radius+change,radius=slit_circle_width+base_radius+change, height=slit_circle_thickness, startdegrees=i, enddegrees=j);
           //echo (i,j,degree,slit_count,"bit",z,"degree");
              }             
        }
    }
}
for (z=[1:bit_count]) {
        change=(slit_circle_width+wall_circle_width)*z;
        linear_extrude (wall_circle_thickness){
              difference (){
                  circle(r=slit_circle_width+wall_circle_width+base_radius+change,$fn=fn_set);
                  circle(r=slit_circle_width+base_radius+change,$fn=fn_set);
                  }
              }
    }
//slitmaking 

 
if (shaft_hole_type>=3)
linear_extrude(base_thickness) {
    difference(){
        y=180*(shaft_hole_type-2)/shaft_hole_type/2;
        ISO_2936_S=shaft_hole_measure*cos(y);
        circle(r=base_radius, $fn=fn_set);
        circle(r=ISO_2936_S*shaft_hole_tolerance_value, $fn=shaft_hole_type);
    }
}
//else if (shaft_hole_type==2){}
else if (shaft_hole_type==1)
    linear_extrude(base_thickness){
    difference(){
        circle(r=base_radius, $fn=fn_set);
        difference(){
        circle(r=shaft_hole_measure*shaft_hole_tolerance_value, $fn=fn_set);
        translate([-shaft_hole_measure*shaft_hole_tolerance_value,shaft_hole_measure*shaft_hole_tolerance_value-groove_height*shaft_hole_tolerance_value,0]) square([shaft_hole_measure*shaft_hole_tolerance_value*2,shaft_hole_measure*shaft_hole_tolerance_value*2]) ;}
    }
}
else {
    linear_extrude(base_thickness){
    difference(){
    circle(r=base_radius, $fn=fn_set);
    circle(r=shaft_hole_measure*shaft_hole_tolerance_value, $fn=fn_set);
    }
}
}

//Written by Kifa Paras Kommari Jan 2021 celestia@waifu.club
//P.S. I have no luck with making
//primitives from polygones
//
//arc modules
//Non-Commercial - Share Alike 3.0       
//Carles Oriol  March 2015
//
//Alex Franke (codecreations), March 2012
//http://www.theFrankes.com
//
// Gear/star generator
// Uses a list comprehension taking a list of radii to generate a star shape
// Written by Marius Kintel <marius@kintel.net>
//
//CC BY-NC-SA 4.0
//
