include <scene.scad>
// Witness cube ensures even an empty intersection produces a measurable file.
check_fit(){
 translate([200,0,0])cube(1);
 for(i=[0:11])for(j=[i+1:12])
  if((i==0 || (i<6&&j<6) || (i>=6&&j>=6)) && (variant=="B" || (i!=7&&j!=7)))
   intersection(){group(i,variant);group(j,variant);}
}
