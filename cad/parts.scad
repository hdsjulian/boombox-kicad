include <config.scad>
include <board_data.scad>
include <common.scad>
include <acoustic.scad>
include <upper.scad>
include <cartridge.scad>
module coupon(){
 difference(){
  box(66,22,9);
  for(i=[0:3]) translate([i*16-24,0,0]) drill([2.6,m3_clear,m3_pilot,m4_pilot][i],9);
 }
}
module seal_test(){
 union(){
  ring(plug_d,plug_d-5,plug_depth-2);
  at_z(plug_depth-2-eps)difference(){
   cylinder(d1=plug_d,d2=plug_d-3,h=2+eps);
   drill(plug_d-5,2+eps);
  }
  ring(plug_d+10,plug_d-5,2);
 }
}
module select_part(k){
 if(k=="collar_A")collar("A");
 else if(k=="collar_B")collar("B");
 else if(k=="tower_B")tower();
 else if(k=="lid")lid(false);
 else if(k=="lid_usb")lid(true);
 else if(k=="keeper")keeper();
 else if(k=="carrier")carrier();
 else if(k=="bottom")pack_plate();
 else if(k=="top")pack_plate(true);
 else if(k=="dummy_plate")pack_plate(false,true);
 else if(k=="knob")knob();
 else if(k=="grid")grid();
 else if(k=="mic")mic_tray();
 else if(k=="baffle_faital")baffle("faital");
 else if(k=="baffle_dayton")baffle("dayton");
 else if(k=="cone_45")reflector("45");
 else if(k=="cone_60")reflector("60");
 else if(k=="cone_trumpet")reflector("trumpet");
 else if(k=="post_45")strut("45");
 else if(k=="post_60")strut("60");
 else if(k=="post_trumpet")strut("trumpet");
 else if(k=="mic_post_45")strut("45",3);
 else if(k=="mic_post_60")strut("60",3);
 else if(k=="fit_pipe")ring(sleeve_od,sleeve_id,9);
 else if(k=="fit_socket")seal_test();
 else if(k=="fit_cells")carrier(5);
 else if(k=="fit_screws")coupon();
 else assert(false,str("Unknown part ",k));
}
