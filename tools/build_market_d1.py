"""Blender 4.5.9. Small grocery, separate from the approved street and D1 kit."""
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
cream, teal, honey, red, ink = 'fff0cf', '107568', 'ffa927', 'ae3434', '293440'

# Double display doors. The same leaf is used inside and on the glazed street front.
for x in [-.63, .63]:
    box(x, 0, 1.17, 1.25, .085, 2.34, '36515a')
    for u in [-.58, .58]:
        box(x+u, -.067, 1.17, .086, .06, 2.34, teal, .01)
    for z in [.13, 1.07, 2.27]:
        box(x, -.065, z, 1.17, .08, .14, teal, .01)
    box(x*.34, -.134, 1.1, .055, .074, .57, honey, .018)
    box(x, -.063, .36, 1.04, .045, .18, 'wood', .01)
box(0, -.07, 1.71, 1.36, .088, .38, teal, .035)
group('ShopDoor', flush('ShopDoor') + [label('BRISA', 0, -.12, 1.71, .275, cream)])

# Eight by seven metres. Local Blender -Y becomes Godot +Z.
for i in range(16):
    for j in range(14):
        box(-3.75+i*.5, -.25-j*.5, -.05, .498, .498, .1,
            'eadbc3' if (i+j)%2 else 'f6ead1', .003)
box(0, -3.5, 3.45, 8, 7, .1, cream)
for side in [-1, 1]:
    for z, h, c, t in [(1.7, 3.4, 'ffe8bd', .1), (.6, 1.2, '83bcb0', .13),
                       (.09, .18, teal, .15), (1.2, .08, 'wood', .15), (2.92, .17, teal, .15)]:
        box(4.05*side, -3.5, z, t, 7, h, c)
        box(0, -3.5+3.55*side, z, 8, t, h, c)
    x = side*2.57
    box(x, -6.94, 1.56, 2.21, .08, 1.86, teal)
    box(x, -6.88, 1.56, 2.08, .05, 1.73, 'abd8de')
    box(x, -6.84, 1.56, .065, .04, 1.73, cream)
    box(x, -6.84, 1.71, 2.08, .04, .06, cream)
    for y in [-1.6, -3.6, -5.6]:
        box(side*1.77, y, 3.34, 1.48, .33, .115, 'wood', .02)
        box(side*1.77, y, 3.26, 1.36, .245, .058, 'ffe08e', .018)
box(0, -.08, 2.47, 4.18, .1, .72, red, .05)
for z in [2.18, 2.76]:
    box(0, -.14, z, 4, .03, .025, honey)
group('Shop', flush('Shop') + [label('MERCADO  BRISA', 0, -.14, 2.48, .40, cream)])

# Fluted counter, brass edging and a till at the end of the service area.
box(0, -1.75, .48, 3.48, .65, .96, teal, .024)
for i in range(29):
    box((i-14)*.117, -2.083, .48, .088, .045, .74, '168675', .01)
for z in [.11, .86]:
    box(0, -2.108, z, 3.48, .022, .042, honey)
box(0, -1.75, .98, 3.6, .79, .1, 'wood', .025)
box(-1.23, -1.77, 1.105, .52, .43, .15, ink, .025)
box(-1.23, -1.81, 1.275, .4, .13, .22, ink, .025, -.18)
box(-1.23, -1.885, 1.275, .34, .018, .15, '78ccc1', .01, -.18)
group('Counter', flush('Counter'))

# Reusable 2.5 m grocery bay, four shelves of cartons, tins and capped bottles.
for x in [-1.21, 1.21]:
    box(x, 0, 1.04, .08, .54, 2.08, 'wood', .01)
box(0, .23, 1.04, 2.4, .065, 2.08, '805137')
colors = [teal, 'e79536', red, '85aa48', '4079a1']
for row in range(5):
    z = .17+row*.47
    box(0, 0, z, 2.45, .55, .064, 'wood', .012)
    box(0, -.28, z, 2.43, .02, .05, honey)
    if row == 4:
        break
    for i in range(12):
        x = (i-5.5)*.19
        c = colors[(row*2+i//3)%5]
        kind = (row+i//4)%3
        h = [.33, .21, .26][kind]
        box(x, -.087, z+.032+h/2, .158, .19, h, c, [.01,.045,.04][kind])
        box(x, -.181, z+.03+h*.56, .119, .009, .09, cream, .004)
        box(x, -.189, z+.03+h*.56, .075, .009, .024, c)
        if kind == 2:
            box(x, -.087, z+.33, .077, .081, .1, c, .02)
            box(x, -.087, z+.38, .08, .084, .046, cream, .01)
        elif kind == 1:
            box(x, -.087, z+.25, .154, .18, .03, cream, .013)
group('GroceryBay', flush('GroceryBay'))
out = root / 'builds/mvp/blender'
out.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(filepath=str(out/'market_d1.glb'), export_format='GLB', export_animations=False)
