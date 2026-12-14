include <scene.scad>
module clipped(v,e){
 if(section)difference(){speaker(v,e);translate([-150,-150,-300])cube([300,150,1100]);}
 else speaker(v,e);
}
check_fit(){
 if(variant=="both")for(i=[0:1])translate([200*i-100,0,0])clipped(i==0?"A":"B",explosion);
 else clipped(variant,explosion);
}
echo("rim A B, excluding reflector",rim_z,top_z("A"),top_z("B"));
