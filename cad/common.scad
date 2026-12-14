module at_z(z) { translate([0,0,z]) children(); }
module radial(r,a) { rotate([0,0,a]) translate([r,0,0]) children(); }
module repeat_at(r,n,phase=0) { for(i=[0:n-1]) radial(r,phase+i*360/n) children(); }
module drill(d,h,z=0) { at_z(z-eps) cylinder(d=d,h=h+2*eps,$fn=40); }
module ring(od,id,h) { difference(){ cylinder(d=od,h=h); at_z(-eps)cylinder(d=id,h=h+2*eps); } }
module box(w,l,h) {translate([-w/2,-l/2,0])cube([w,l,h]);}
module check_fit(){
 assert(plug_depth>seal_offset+seal_width/2+3 && plug_depth<socket_depth);
 assert(plug_d<socket_id && plug_d>throat+5 && sleeve_id>pipe_od);
 assert(carrier_d+1<min(throat,pipe_id) && flange_d>throat+5 && flange_d+1<lid_id);
 assert(2*inner_pitch*sin(36)>cell_d+cell_play+0.65);
 assert(2*outer_pitch*sin(180/11)>cell_d+cell_play+0.65);
 assert(outer_pitch-inner_pitch>cell_d+cell_play+0.65);
 assert(carrier_d/2-outer_pitch-(cell_d+cell_play)/2>1.3);
 assert(norm([44-outer_pitch*cos(180/11),outer_pitch*sin(180/11)])>(cell_d+cell_play)/2+3.6);
 assert(post_r-5.5>65 && post_r-4>sleeve_od/2);
 assert(plate>insert_depth+1 && shoulder>insert_depth+2);
 assert(lid_clear-cover-post_height-pcb_t-25>=8);
 assert(pcb_radius+1<throat/2 && pcb_flat<pcb_radius);
 assert(panel_gap>=1 && post_height>=max(button_depth,24)+tail_depth+1);
 for(hw=panel_parts(remote_usb)){
  assert(norm(hw[0])+hw[2]/2+0.9<lid_id/2,"panel hardware hits wall");
  assert(hw[3]+tail_depth+1<=post_height,"panel hardware hits solder tails");
 }
 assert(flange_bolt_r-3.2>lid_id/2 && flange_bolt_r+3.2<shell_d/2);
 assert(plate+driver_depth+grid_gap+4<seat_z("A")-pack_drop);
 assert(pipe_id>max(faital_cut,dayton_cut)+1);
 assert(under_pack>=10 && shell_d<220 && post_l("60")<245);
 assert(min(plain_length,socket_depth,cell_l,reflector_gap)>0);
 children();
}
