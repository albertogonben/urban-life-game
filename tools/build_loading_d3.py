"""Blender 4.5.9. Original props for MIS-002, exported separately from Barrio Brisa."""
from pathlib import Path
import bpy

root = Path(__file__).resolve().parents[1]
source = root / 'art_lab/street_showcase/blender/build.py'
helpers, marker, _ = source.read_text(encoding='utf8').partition('# recover original facade')
assert marker
lab = {'__file__': str(source)}
exec(compile(helpers, str(source), 'exec'), lab)
bpy.context.preferences.view.language = 'en_US'
box, flush, group, label = [lab[k] for k in ('box', 'flush', 'group', 'label')]
teal, cream, ink = '107568', 'fff0cf', '293440'
kraft, edge = 'c69454', 'e4b578'

# Hollow carton with raised flaps, reinforcing tape and a shipping label.
box(0, 0, .023, .63, .45, .046, kraft, .009)
for side in [-1, 1]:
    box(side*.30, 0, .18, .026, .45, .34, edge, .005)
    box(0, side*.214, .18, .58, .025, .34, kraft, .005)
    box(0, side*.264, .411, .58, .17, .024, edge, .005, side*.68)
    box(0, side*.228, .065, .31, .012, .073, 'ad753e', .004)
box(-.12, -.230, .235, .168, .007, .111, cream, .004)
for i, width in enumerate([.102, .081, .112]):
    box(-.12, -.235, .258-i*.022, width, .004, .008, ink)
group('EmptyCarton', flush('EmptyCarton'))

for x in [-.63, .63]:
    box(x, 0, .62, .076, .075, 1.24, ink, .008)
box(0, 0, .96, 1.34, .12, .43, teal, .028)
box(0, -.064, .79, 1.2, .015, .038, 'ffa927', .004)
group('LoadingSign', flush('LoadingSign') + [label('ZONA DE CARGA', 0, -.076, .988, .112, cream)])

for x in [-.3, .3]:
    box(x, 0, .45, .10, .47, .90, teal, .018)
box(0, .19, .40, .52, .09, .76, ink, .012)
box(0, 0, .20, .58, .45, .13, teal, .018)
box(0, 0, .81, .74, .49, .19, teal, .025)
group('Returns', flush('Returns') + [label('DEVOLUCIONES', 0, -.256, .81, .071, cream)])

output = root / 'builds/mvp/blender'
output.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(filepath=str(output/'loading_d3.glb'), export_format='GLB', export_animations=False)
