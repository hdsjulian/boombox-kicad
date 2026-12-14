"""Bundle the nominal assemblies in an offline, dependency-free WebGL viewer."""
from build import *
import base64,json,tempfile,re
def mesh(t):
 v,i=t
 with tempfile.TemporaryDirectory() as td:
  f=pathlib.Path(td)/'p.stl'
  p=subprocess.run(cmd+['--backend=Manifold','--export-format','binstl','-D',f'variant="{v}"','-D',f'index={i}','-o',str(f),'view.scad'],capture_output=True,text=True)
  if p.returncode or 'WARNING:' in p.stderr or 'ERROR:' in p.stderr:raise RuntimeError(p.stderr)
  a=list(map(float,re.search('"POSE", (.*)',p.stderr)[1].split(', ')))
  data=f.read_bytes()
  # Pack just positions. Use face derivatives for lighting.
  vertices=b''.join(data[j+12:j+48] for j in range(84,len(data),50))
  return v+str(i),base64.b64encode(vertices).decode(),a
with concurrent.futures.ThreadPoolExecutor(3) as pool:
 items=list(pool.map(mesh,[('A',i) for i in [0,1,2,3,4,5,6,8,9,11,12,13,14]]+[('B',i) for i in [6,7,9]]))
text=pathlib.Path('viewer.template').read_text()
pathlib.Path('inspect.html').write_text(text.replace('DATA_HERE',json.dumps({k:m for k,m,a in items})).replace('POSE_HERE',json.dumps(items[0][2])))
