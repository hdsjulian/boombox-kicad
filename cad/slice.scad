include <scene.scad>
index=0;
echo("HEIGHTS",rim_z,seat_z(variant),top_z(variant),post_l(profile)+4,pack_drop);
projection(cut=true)translate([0,0,-0.01])rotate([-90,0,0])
 if(index==8)at_z(seat_z(variant)){
  pack_plate(true);
  at_z(-pack_drop)pack_plate();
  at_z(cover)knob();
  at_z(-contact_pcb-carrier_h) carrier();
 }
 else if(index==12)at_z(seat_z(variant)-contact_pcb-carrier_h+contact_gap/2)
  cells_xy()cylinder(d=cell_d,h=cell_l,$fn=48);
 else if(index==13)group(12,variant);
 else group(index,variant);
