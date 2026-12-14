// Cut through the button and pin 1 of J2 in the print coordinate frame.
include <parts.scad>
index = 0;
echo("DEPTHS",roof,button_depth,post_height,tail_depth,pcb_t,button_xy[1]);
projection(cut=true)rotate([-90,0,0])rotate([0,0,-90])
 if(index==0)lid(remote_usb);
 else if(index==1)hardware_ref(remote_usb);
 else at_z(roof+post_height){
  if(index==2)pcb_substrate();
  if(index==3)pcb_components(remote_usb);
  if(index==4)solder_tails(remote_usb);
 }
