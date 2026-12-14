include <scene.scad>
index=0;
echo("POSE",rim_z,seat_z("A"),seat_z("B"),top_z("A"),top_z("B"),post_l(profile)+4,pack_drop,roof+post_height);
if(index==8)pack_ref();
else if(index==11)pcb_substrate();
else if(index==13){pcb_components(remote_usb);solder_tails(remote_usb);}
else if(index==14)hardware_ref(remote_usb);
else if(index==12)lid(remote_usb);
else group(index,variant);
