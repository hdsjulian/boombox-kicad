"""Generate a longitudinal cut directly from the solids. SVG opens in any browser."""
from build import *
import re,tempfile
colors=['#8399a2','#007472','#243943','#967239','#007472','#395760','#007472','#007472','#df8930','#543f2b','#007472','#233643','#627bb1','#c35a38']
def slice_one(job):
 v,i=job
 with tempfile.TemporaryDirectory() as tmp:
  fn=pathlib.Path(tmp)/'s.svg'
  p=subprocess.run(cmd+['--backend=Manifold','-D',f'variant="{v}"','-D',f'index={i}','-o',str(fn),'slice.scad'],capture_output=True,text=True)
  if p.returncode:raise RuntimeError(p.stderr)
  dims=list(map(float,re.search('"HEIGHTS", (.*)',p.stderr)[1].split(', ')))
  return v,i,re.search('<path d="([^"]+)',fn.read_text())[1],dims
with concurrent.futures.ThreadPoolExecutor(3) as pool:
 cuts=list(pool.map(slice_one,[(v,i) for v in 'AB' for i in range(14) if not (v=='A' and i==7)]))
W,H=1040,1080
out=['<svg xmlns="http://www.w3.org/2000/svg" width="1040" height="1080" viewBox="0 0 1040 1080"><rect width="1040" height="1080" fill="#faf8f2"/>']
def label(x,y,t,size=16,c='#203641',mid='middle',bold=400):
 out.append(f'<text x="{x}" y="{y}" text-anchor="{mid}" fill="{c}" font-family="Helvetica" font-weight="{bold}" font-size="{size}">{t}</text>')
def line(x,y,x1,y1):
 out.append(f'<line x1="{x}" y1="{y}" x2="{x1}" y2="{y1}" stroke="#8da1a7" stroke-width="1" fill="none"/>')
label(52,55,'FOREST SPEAKER    /    DN110',15,'#007472','start',700)
label(52,100,'Two cartridge positions',37,'#172d33','start',700)
label(988,95,'LONGITUDINAL SECTION    /    mm',14,'#547079','end')
line(52,121,988,121)
scale=min(1.26,711/max(d[2]+d[3] for _,_,_,d in cuts))
base=941-max(d[3] for _,_,_,d in cuts)*scale
for v,x in [('A',225),('B',737)]:
 rim,seat,top,post,drop=next(d for a,i,p,d in cuts if a==v)
 label(x,166,'A    Inside the pipe' if v=='A' else 'B    Above the pipe',23,'#193d45','middle',700)
 label(x,194,f'{top+post:.1f} mm overall',17)
 out.append(f'<g transform="translate({x},{base}) scale({scale})">')
 for a,i,path,d in cuts:
  if a==v:out.append(f'<path fill="{colors[i]}" fill-rule="evenodd" d="{path}"/>')
 out.append('</g>')
 def tag(z,t,offset=0,left=45):
  y=base-z*scale
  line(x+left,y,x+113,y+offset)
  label(x+119,y+offset+5,t,15,'#30464d','start')
 tag(seat+42,'Ø98 mm PCB',-8,48)
 tag(seat-drop/2,'16-cell carrier',24 if v=='A' else 0,47)
 tag(rim-15,'Socket seal', -8 if v=='A' else 6,73)
 if v=='B':tag(seat-drop-11,'Partition',-6,32)
 tag(69,'Fleece grid',-7)
 tag(24,'Driver',-6,32)
 tag(-63,'Reflector',12,38)
 label(x,base-137*scale,'Air chamber',15,'#697d84')
 line(x-117,base-top*scale,x-117,base)
 for z in [top,0]:line(x-124,base-z*scale,x-110,base-z*scale)
 label(x-129,base-top*scale/2,f'{top:.1f}',15,'#203641','end')
line(52,974,988,974)
label(52,1008,'Section through one support. Dimensions exclude fasteners, panel hardware and driver protrusions.',16,'#30464d','start')
label(52,1038,'Nominal pipe and cell sizes. Verify the four fit coupons before printing the full set.',16,'#30464d','start')
pathlib.Path('sections.svg').write_text('\n'.join(out+['</svg>']))

# Orthogonal cut through J2.1 and the button. Read geometry and dimensions
# from OpenSCAD so changing the button allowance updates the drawing.
out=['<svg xmlns="http://www.w3.org/2000/svg" width="1040" height="780" viewBox="0 0 1040 780">',
     '<rect width="1040" height="780" fill="#faf8f2"/>',
     '<clipPath id="window"><rect x="44" y="126" width="514" height="565"/></clipPath>',
     '<g clip-path="url(#window)">']
with tempfile.TemporaryDirectory() as td:
 for i,color in enumerate(['#126d76','#c35a38','#14835e','#344651','#c18b26']):
  f=pathlib.Path(td)/'detail.svg'
  result=subprocess.run(cmd+['--backend=Manifold','-D',f'index={i}','-o',str(f),'button_slice.scad'],capture_output=True,text=True)
  if result.returncode or 'WARNING:' in result.stderr or 'ERROR:' in result.stderr:raise RuntimeError(result.stderr)
  roof,depth,post,tail,thick,button=map(float,re.search('"DEPTHS", (.*)',result.stderr)[1].split(', '))
  path=re.search('<path d="([^"]+)',f.read_text())[1]
  scale=535/(roof+post+thick+17)
  out.append(f'<path transform="translate(720 140) scale(9.8 {-scale})" fill="{color}" fill-rule="evenodd" d="{path}"/>')
out.append('</g>')
label(52,47,'ROUND PCB    /    LID SECTION    /    mm',15,'#007472','start',700)
label(52,92,'Button and speaker socket',36,'#172d33','start',700)
line(52,114,988,114)
def depth_y(h):return 140+(roof+h)*scale
def note(x,z,y,title,sub):
 px=720+9.8*x
 py=depth_y(z)
 line(px,py,564,py)
 line(564,py,606,y-5)
 label(620,y,title,19,'#193d45','start',700)
 label(620,y+24,sub,15,'#48606a','start')
note(-35,-roof/2,157,'Printed roof',f'{roof:g} mm wall · {post:g} mm PCB posts')
note(button,depth*.43,280,'Button envelope',f'{depth:g} mm assumed inward reach')
gap=post-depth-tail
note(-39,depth+gap/2,382,f'{gap:g} mm nominal gap','Between button and J2 pin tip')
note(-39,post-tail/2,451,'J2 pin 1',f'{tail:g} mm solder-side allowance')
note(-29,post+thick/2,517,'Round PCB',f'{thick:g} mm thick · components face the pack')
note(-39,post+thick+10,616,'J2 speaker socket','17 mm plug envelope')
line(52,704,988,704)
label(52,744,'Check the actual switch, nut, terminals and wire bend before printing. The orange volume is a fit gauge.',17,'#30464d','start')
pathlib.Path('button-clearance.svg').write_text('\n'.join(out+['</svg>']))
