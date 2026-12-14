include <parts.scad>
// Individual groups are also used by the section renderer and interference tests.
module group(i,v,e=0){
 s=seat_z(v);
 if(i==0)pipe_ref();
 if(i==1)color("#046e76")at_z(-e)baffle(driver);
 if(i==2)color("#46494d")at_z(-2*e){
  at_z(-4)ring(driver=="dayton"?126:100.5,hole_d(driver)-6,4);
  cylinder(d1=hole_d(driver)-1,d2=magnet_d,h=driver_depth-18);
  at_z(driver_depth-18)cylinder(d=magnet_d,h=18);
 }
 if(i==3)color("#deb36a")at_z(driver_depth+grid_gap)grid();
 if(i==4)color("#078994")at_z(-post_l(profile)-4-4*e)reflector(profile);
 if(i==5)for(j=[0:2])radial(post_r,j*120){
  color("#34434a")at_z(-post_l(profile)-3*e)strut(profile,(j==0&&show_mic)?3:0);
  if(j==0&&show_mic)color("#ffad50")at_z(-3-3*e)mic_tray();
 }
 if(i==6)color("#136a78")at_z(rim_z+shoulder+e)rotate([180,0,0])collar(v);
 if(i==7&&v=="B")color("#167c87")at_z(rim_z+shoulder+gasket+2*e)tower();
 if(i==8)at_z(s+4*e)pack_ref(e/3);
 if(i==9)color("#374d55")at_z(s+cover+1+5*e)keeper();
 if(i==10)at_z(top_z(v)+6*e)rotate([180,0,0])color("#064f5d")lid(remote_usb);
 if(i==11)at_z(top_z(v)+6*e)rotate([180,0,0])at_z(roof+post_height+e/2)pcb_ref();
 if(i==12)at_z(top_z(v)+6*e)rotate([180,0,0])color("#bd553a")hardware_ref(remote_usb);
}
module speaker(v,e=0){for(i=[0:12])group(i,v,e);}
