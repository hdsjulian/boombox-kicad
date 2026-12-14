// Mechanical mock-up. No conductive features or validated cell contact design.
module cells_xy(){
 repeat_at(inner_pitch,5)children();
 repeat_at(outer_pitch,11)children();
}
module tie_pattern(){for(i=rod_idx)radial(44,gap_angle(i))children();}
module pack_holes(h){
 tie_pattern()drill(m3_clear,h);
 for(i=wire_idx)radial(44,gap_angle(i))drill(5.8,h);
 drill(5.5,h);
}
module carrier(h=carrier_h){
 difference(){
  cylinder(d=carrier_d,h=h);
  cells_xy(){
   at_z(-eps)cylinder(d=cell_d+cell_play,h=h+2*eps,$fn=72);
   for(f=[0,1]) at_z(h*f)rotate([180*f,0,0])at_z(-eps)
    cylinder(d1=cell_d+cell_play+0.5,d2=cell_d+cell_play,h=.8,$fn=72);
  }
  pack_holes(h);
 }
}
module pack_plate(top=false,datum=false){
 h=datum?contact_pcb:cover;
 difference(){
  cylinder(d=top?flange_d:carrier_d,h=h);
  pack_holes(h);
 }
}
module knob(){
 difference(){
  union(){
   cylinder(d=12,h=5);
   at_z(4.9)cylinder(d1=12,d2=20,h=4.2);
   at_z(9)cylinder(d=20,h=4);
  }
  drill(5.5,13);
  drill(10.2,5,8);
  repeat_at(12,10) drill(5.6,14);
 }
}
module pack_ref(e=0){
 color("#e6a14e")at_z(e)pack_plate(true);
 color("#266b5f")at_z(-contact_pcb)pack_plate(false,true);
 at_z(-contact_pcb-carrier_h){
  color("#db8e37")carrier();
  color("#547e94")cells_xy()at_z(contact_gap/2)cylinder(d=cell_d,h=cell_l,$fn=48);
  color("#266b5f")at_z(-contact_pcb-e)pack_plate(false,true);
  color("#db8e37")at_z(-contact_pcb-cover-2*e)pack_plate();
 }
 color("#313c45")at_z(cover+2*e)knob();
}
