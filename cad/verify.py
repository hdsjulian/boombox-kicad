"""Measure grouped overlap volume, allowing zero-volume shared faces."""
from build import *
import tempfile
def run(args):
 v,driver,profile,ext=args
 with tempfile.TemporaryDirectory() as td:
  dest=pathlib.Path(td)/'overlap.stl'
  opts=['-D',f'variant="{v}"','-D',f'driver="{driver}"','-D',f'profile="{profile}"','-D','show_mic='+ext,'-D','remote_usb='+ext]
  p=subprocess.run(cmd+['--backend=Manifold','--export-format','binstl',*opts,'-o',str(dest),'interference.scad'],capture_output=True,text=True)
  if p.returncode or 'WARNING:' in p.stderr or 'ERROR:' in p.stderr:raise RuntimeError(p.stderr)
  vol=0
  for t in struct.iter_unpack('<12fH',dest.read_bytes()[84:]):
   a,b,c=t[3:6],t[6:9],t[9:12]
   vol+=sum(a[j]*(b[j-2]*c[j-1]-c[j-2]*b[j-1]) for j in range(3))/6
  assert abs(vol-1)<.01,(args,vol)
  return f'{v} {driver:7} {profile:8} {ext:5} {vol-1:+.6f}'
import itertools
with concurrent.futures.ThreadPoolExecutor(2) as pool:
 results=list(pool.map(run,itertools.product('AB',['faital','dayton'],['45','60','trumpet'],['false','true'])))
pathlib.Path('fit-check.txt').write_text('Variant, driver, reflector, mic+USB, residual volume (mm^3)\n'+'\n'.join(results)+'\n')
print(len(results),'grouped assembly tests passed')
