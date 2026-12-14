// z=0 is the front gasket plane, positive toward the socket.
module outline(r,h) {
 cylinder(r=r,h=h);
 repeat_at(post_r,3,0) hull(){
  cylinder(d=13,h=h,$fn=48);
  translate([r-post_r-4,0,0]) cylinder(d=15,h=h,$fn=48);
 }
}
module baffle(k) {
 cut=hole_d(k);
 difference(){
  union(){
   outline(67,plate);
   at_z(plate-eps) cylinder(d=sleeve_od,h=sleeve_height+eps);
  }
  at_z(-eps)cylinder(d=cut,h=plate+2*eps);
  at_z(plate-3)cylinder(d1=cut,d2=min(pipe_id,cut+6),h=3+eps);
  at_z(plate)cylinder(d=sleeve_id,h=sleeve_height+eps);
  at_z(plate+sleeve_height-1.2)cylinder(d1=sleeve_id,d2=sleeve_id+2.4,h=1.2+eps);
  for(z=[5,15])at_z(plate+z) cylinder(d=sleeve_id+1.1,h=1.8);
  if(bolt_d(k)>0) repeat_at(bolt_d(k)/2,4,45) drill(m4_pilot,insert_depth+1);
  repeat_at(post_r,3) drill(m3_clear,plate);
  repeat_at(sleeve_od/2+1,3,60) at_z(plate+sleeve_height/2) rotate([0,-90,0]) drill(3.6,sleeve_wall+3);
 }
}
// Open underside. Uniform vertical offset sets shell thickness. Flat truncated tip.
function cone_z(r,p) = let(u=(reflector_r-r)/(reflector_r-4))
  4+(tip_h(p)-4)*(p=="trumpet"?0.69*u+0.31*u*u:u);
module cone_skin(p){
 drop=reflector_wall*(p=="60"?2:1.55);
 a=[for(i=[0:36]) let(r=reflector_r-(reflector_r-4)*i/36) [r,cone_z(r,p)]];
 rotate_extrude() polygon(concat([[reflector_r,0]],a,[[0,tip_h(p)],[0,tip_h(p)-drop]],
 [for(i=[36:-1:0]) [a[i][0]-2,a[i][1]-drop]],[[reflector_r-2,-drop],[reflector_r,-drop]]));
}
module reflector(p){
 // Trim the extension of the skin below the build plane.
 difference(){
  union(){
   intersection(){cone_skin(p);cylinder(r=reflector_r+1,h=tip_h(p)+1);}
   difference(){outline(reflector_r+1,4);at_z(-eps)cylinder(r=reflector_r-3,h=4+2*eps);}
  }
  repeat_at(post_r,3) drill(m3_clear,5);
 }
}
module strut(p,shorten=0) {
 h=post_l(p)-shorten;
 difference(){
  union(){
   cylinder(d=8.5,h=h,$fn=48);
   cylinder(d1=11,d2=8.5,h=11,$fn=48);
   at_z(h-11)cylinder(d1=8.5,d2=11,h=11,$fn=48);
  }
  drill(m3_pilot,insert_depth);
  drill(m3_pilot,insert_depth,h-insert_depth);
 }
}
module grid(){
 r=pipe_id/2-0.6;
 difference(){
  union(){
   ring(2*r,2*r-6,3);
   intersection(){
    cylinder(r=r-1,h=2.4);
    union()for(a=[0,90])rotate([0,0,a]) for(i=[-4:4])translate([10*i,0,0])box(1.6,2*r,2.4);
   }
  }
  translate([r-3,0,-eps]) box(12,9,4);
 }
}
// Shared strut fastener clamps the optional tray. Subtract its base thickness from one post.
module mic_tray(){
 difference(){
  union(){
   hull(){cylinder(d=12,h=3,$fn=48);translate([14,0,0])box(5,mic_w+6,3);}
   translate([15+mic_l/2,0,0]) box(mic_l+5,mic_w+6,3);
   for(y=[-1,1]) translate([15+mic_l/2,y*(mic_w/2+1.6),2.9])box(mic_l+5,2,mic_t+1);
  }
  drill(m3_clear,4);
  translate([15+mic_l/2,0,0])drill(6,4);
  for(x=[16,14+mic_l])translate([x,0,-eps])box(3,mic_w+1,4);
 }
}
