"""Bank facade in the Street Showcase palette, with a CC0 clerk from the casting."""
from pathlib import Path
import sys
import bpy

root = Path(__file__).resolve().parents[1]
source = root / 'art_lab/street_showcase/blender/build.py'
helpers, marker, _ = source.read_text(encoding='utf8').partition('# recover original facade')
assert marker
lab = {'__file__': str(source)}
exec(compile(helpers, str(source), 'exec'), lab)
bpy.context.preferences.view.language = 'en_US'
box, flush, group, label = [lab[key] for key in ('box', 'flush', 'group', 'label')]
limestone, trim, teal, bronze = 'c7b698', 'eee0c2', '24575a', 'd4a857'

# The only occupied recess is the street-facing service counter.
box(0, 3, 4.6, 9, 6, 9.2, limestone)
for z in [.18, 3.18, 9.03]:
    box(0, 3, z, 9, 6.38, .32, trim, .03)
for x in [-3.6, -1.08, 1.08, 3.6]:
    box(x, -.12, 1.47, .28, .36, 2.58, trim, .03)
for x in [-3, 0, 3]:
    for z in [5.12, 7.46]:
        box(x, -.08, z, 1.66, .22, 1.87, trim, .04)
        box(x, -.204, z, 1.39, .075, 1.60, teal, .03)
        box(x, -.247, z, .065, .04, 1.60, bronze)
        box(x, -.25, z+.30, 1.40, .045, .06, bronze)
        box(x, -.24, z-.91, 1.91, .39, .13, trim, .026)
for x in [-2.32, 2.32]:
    box(x, -.13, 1.52, 1.75, .32, 2.1, teal, .035)
    for offset in [-.42, 0, .42]:
        box(x+offset, -.298, 1.56, .34, .05, 1.75, '365c66', .015)
    box(x, -.31, 1.63, 1.51, .045, .055, bronze)
box(0, -.33, 1.63, 1.93, .12, 1.54, '31484c', .026)
box(0, -.91, 2.63, 2.85, 1.48, .24, teal, .035)
box(0, -1.64, 2.52, 2.76, .055, .048, bronze, .01)
box(0, -.3, 3.62, 5.26, .24, .65, teal, .035)
box(0, -.435, 3.34, 5.02, .04, .035, bronze)
group('BankFacade', flush('BankFacade') + [
    label('BANCO DE BARRIO BRISA', 0, -.44, 3.63, .31, trim),
    label('VENTANILLA  ·  24 H', 0, -1.674, 2.64, .13, trim),
])

# Panelled stone counter and a brass-edged exchange tray.
box(0, -1.39, .51, 2.22, .45, 1.02, teal, .025)
for x in [-.65, 0, .65]:
    box(x, -1.62, .54, .58, .039, .58, '336b6c', .022)
box(0, -1.41, 1.065, 2.44, .68, .14, trim, .024)
box(0, -1.52, 1.14, .43, .31, .035, bronze, .022)
box(0, -1.52, 1.16, .37, .25, .02, '536061', .024)
group('BankCounter', flush('BankCounter'))

output = root / 'builds/mvp/blender'
output.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(filepath=str(output/'bank_d4.glb'), export_format='GLB', export_animations=False)

sys.path.insert(0, str(root / 'tools'))
from prepare_cast_d1 import prepare
prepare('crowd_spectator_man_green_jacket_jeans', 'bank_clerk', 1.0, {'parado': 'idle_loop'})
