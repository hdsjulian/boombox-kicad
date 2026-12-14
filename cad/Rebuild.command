#!/bin/zsh
set -eu
cd "${0:A:h}"
export PYTHONDONTWRITEBYTECODE=1
python3 build.py
python3 verify.py
python3 preview.py
python3 viewer.py
if command -v rsvg-convert >/dev/null; then
  rsvg-convert -w 1040 sections.svg > sections.png
  rsvg-convert -w 1040 button-clearance.svg > button-clearance.png
fi
echo 'Finished. Open inspect.html or sections.svg. Print meshes are in stl/.'
