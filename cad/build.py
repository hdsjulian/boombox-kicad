"""Rebuild binary print meshes and verify a single, oriented, closed shell per part."""
import collections, concurrent.futures, math, os, pathlib, platform, shutil, struct, subprocess, sys
root=pathlib.Path(__file__).resolve().parent
os.chdir(root)
parts='fit_pipe fit_socket fit_cells fit_screws collar_A collar_B tower_B lid lid_usb keeper carrier bottom top dummy_plate knob grid mic baffle_faital baffle_dayton cone_45 cone_60 cone_trumpet post_45 post_60 post_trumpet mic_post_45 mic_post_60'.split()
exe=os.getenv('OPENSCAD') or shutil.which('openscad') or '/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD'
cmd=(['arch','-x86_64'] if platform.system()=='Darwin' and platform.machine()=='arm64' and 'OPENSCAD' not in os.environ else [])+[exe]
def check(file):
 data=file.read_bytes()
 n=struct.unpack_from('<I',data,80)[0]
 assert n>0 and len(data)==84+50*n,file
 faces=[]; edges={}; pts=set(); vol=0
 for i in range(n):
  t=struct.unpack_from('<9f',data,96+i*50)
  a,b,c=t[:3],t[3:6],t[6:]
  assert len({a,b,c})==3,(file,i)
  pts.update([a,b,c])
  vol+=sum(a[j]*(b[j-2]*c[j-1]-c[j-2]*b[j-1]) for j in range(3))/6
  faces.append([])
  for x,y in [(a,b),(b,c),(c,a)]:
   assert (x,y) not in edges,(file,'duplicate edge',i)
   edges[x,y]=i
 for (x,y),i in edges.items():faces[i].append(edges[y,x])
 seen=set(); todo=[0]
 while todo:
  i=todo.pop()
  if i not in seen:seen.add(i);todo.extend(faces[i])
 size=[max(v)-min(v) for v in zip(*pts)]
 assert len(seen)==n and vol>0 and abs(min(p[2] for p in pts))<.001 and all(x<y for x,y in zip(size,[220,220,250])),(file,size,vol,len(seen),n)
 return '%-18s %6.1f %6.1f %6.1f  %8.2f  %6d'%(file.stem,*size,vol/1000,n)
def export(name):
 assert name in parts
 dst=root/'stl'/(name+'.stl')
 tmp=dst.with_suffix('.tmp.stl')
 p=subprocess.run(cmd+['--backend=Manifold','--export-format','binstl','-D','part="'+name+'"','-o',str(tmp),'print.scad'],capture_output=True,text=True)
 if p.returncode or 'WARNING:' in p.stderr or 'ERROR:' in p.stderr:raise RuntimeError(name+p.stderr)
 info=check(tmp).replace('.tmp ','     ')
 tmp.replace(dst)
 return info
if __name__=='__main__':
 (root/'stl').mkdir(exist_ok=True)
 with concurrent.futures.ThreadPoolExecutor(3) as pool:
  lines=['Part                   X      Y      Z       cm3    faces']
  for s in pool.map(export,sys.argv[1:] or parts):lines.append(s);print(s,flush=True)
 if len(sys.argv)==1:pathlib.Path('mesh-check.txt').write_text('\n'.join(lines)+'\n')
