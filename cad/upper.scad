// Socket adapter printed shoulder first. Flip for installation.
module flange_pattern() {repeat_at(flange_bolt_r,6,30)children();}
module collar(v){
 difference(){
  union(){
   cylinder(d=shell_d,h=shoulder);
   at_z(shoulder-eps)cylinder(d=plug_d,h=plug_depth-2+eps);
   at_z(shoulder+plug_depth-2)cylinder(d1=plug_d,d2=plug_d-3,h=2);
  }
  at_z(-eps)cylinder(d=throat,h=shoulder+plug_depth+2*eps);
  if(v=="A")flange_pattern()drill(m3_pilot,insert_depth);
  else flange_pattern(){
   drill(m3_clear,shoulder);
   drill(6.6,3.5,shoulder-3.5);
  }
 }
}
module tower(){
 difference(){
  cylinder(d=shell_d,h=tower_h);
  at_z(floor_t)cylinder(d=throat,h=tower_h);
  drill(grommet_d,floor_t);
  // Separate acoustic equalization passage to lid vent, away from cable gland.
  translate([24,0,0])drill(1.6,floor_t);
  flange_pattern(){
   drill(m3_pilot,insert_depth);
   drill(m3_pilot,insert_depth,tower_h-insert_depth);
  }
  // Axial cavities leave skins and load-bearing ribs around each bolt.
  for(a=[0:5])rotate([0,0,60*a-23]) rotate_extrude(angle=46)
    translate([throat/2+3,floor_t+1])square([(shell_d-throat)/2-6,tower_h-floor_t-1+eps]);
 }
}
module board_pattern(){
 for(q=mount_xy)translate(q)children();
}
// XY, roof bore, assumed backing hardware diameter, depth below inner roof.
// Last two dimensions are fit gauges, not specifications for purchased parts.
function panel_parts(usb) = concat([
 [button_xy,button_hole,22,button_depth],
 [vent_xy,vent_hole,19,12],
 [bleed_xy,bleed_hole,10,9]],
 usb ? [[usb_xy,usb_hole,25,24]] : []);
module hardware_ref(usb){
 for(hw=panel_parts(usb))translate(hw[0]){
  cylinder(d=hw[1]-.5,h=roof);
  at_z(roof)cylinder(d=hw[2],h=hw[3]);
 }
}
// Roof is the print bed. Board plugs point toward cartridge.
module lid(usb){
 H=roof+lid_clear;
 difference(){
  union(){
   cylinder(d=shell_d,h=roof);
   at_z(roof-eps)ring(shell_d,lid_id,lid_clear+eps);
   board_pattern()at_z(roof-eps){
    cylinder(d=6.9,h=post_height+eps,$fn=48);
    cylinder(d1=10,d2=6.9,h=5,$fn=48);
   }
  }
  flange_pattern()drill(m3_clear,H);
  board_pattern()drill(2.6,post_height+0.5,roof-0.5);
  for(hw=panel_parts(usb))translate(hw[0])drill(hw[1],roof);
 }
}
// Printed separately, glued inside lid at the open end. Supports foam preload.
module keeper(){ring(lid_id-0.45,throat,5);}
module pipe_ref(){
 color([0.48,0.54,0.59,0.32])at_z(plate){
  ring(pipe_od,pipe_id,plain_length);
  at_z(plain_length)ring(socket_od,socket_id,socket_depth);
 }
 color("#34434a")at_z(rim_z-seal_offset-seal_width/2)ring(socket_id,plug_d,seal_width);
}
module pcb_substrate(){
 difference(){
  cylinder(r=pcb_radius,h=pcb_t,$fn=192);
  translate([-pcb_radius-1,pcb_flat,-eps])cube([2*pcb_radius+2,pcb_radius,pcb_t+2*eps]);
  board_pattern()drill(3.2,pcb_t);
 }
}
module pcb_components(usb){
 for(b=pcb_boxes)if(!(usb && b[0]=="J8"))
  translate([b[1],b[2],pcb_t])box(b[3],b[4],b[5]);
}
module solder_tails(usb){
 for(pin=pcb_pins)if(!(usb && pin[0]=="J8"))
  translate([pin[1],pin[2],-tail_depth])cylinder(d=pin[3],h=tail_depth,$fn=20);
}
module pcb_ref(){
 color("#d6aa59")solder_tails(remote_usb);
 color("#147765")pcb_substrate();
 color("#424b52")pcb_components(remote_usb);
}
