"""Blender 4.5 background build. Exports the Brisa extension and its collision meshes."""
from math import hypot, pi
from pathlib import Path

import bpy

root = Path(__file__).resolve().parents[1]
source = root / 'art_lab/street_showcase/blender/build.py'
helpers, marker, _ = source.read_text(encoding='utf8').partition('# recover original facade')
assert marker
lab = {'__file__': str(source)}
exec(compile(helpers, str(source), 'exec'), lab)
bpy.context.preferences.view.language = 'en_US'
box, flush, group, label, mat = [lab[key] for key in ('box', 'flush', 'group', 'label', 'mat')]
grass, stone, metal, cream = '829b63', 'stone', '394b50', 'fff0cf'


def block(x, z, y, width, depth, height, material, bevel=0):
    box(x, -z, y, width, depth, height, material, bevel)


def finish(name, extras=(), solid=False):
    return group(name + ('-col' if solid else ''), flush(name) + list(extras))


def strip(points, width, level, material):
    """Ribbon with mitered corners. Width and control points are in metres."""
    normals = []
    for (x0, z0), (x1, z1) in zip(points, points[1:]):
        length = hypot(x1 - x0, z1 - z0)
        normals.append(((z0 - z1) / length, (x1 - x0) / length))
    vertices = []
    for (x, z), a, b in zip(points, [normals[0]] + normals, normals + [normals[-1]]):
        scale = width / (2 * (1 + a[0]*b[0] + a[1]*b[1]))
        dx, dz = (a[0]+b[0])*scale, (a[1]+b[1])*scale
        vertices.extend([(x+dx, -z-dz, level), (x-dx, -z+dz, level)])
    faces = [(i, i+2, i+3, i+1) for i in range(0, len(vertices)-2, 2)]
    mesh = bpy.data.meshes.new(material)
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(mat(material))
    mesh.update()
    if material in (stone, 'road', 'wood'):
        uv = mesh.uv_layers.new()
        pitch = {'stone': 2.4, 'road': 4, 'wood': 1}[material]
        for loop in mesh.loops:
            x, z, _ = vertices[loop.vertex_index]
            uv.data[loop.index].uv = (x/pitch, z/pitch)
    return lab['obj'](material, mesh)


def road(points, crossings=()):
    edges = strip(points, 11, .011, stone)
    asphalt = strip(points, 6, .016, 'road')
    for x, z, eastbound in crossings:
        for index in range(-4, 5):
            step = index * .65
            if eastbound:
                block(x, z+step, .018, 2.5, .37, .003, cream)
            else:
                block(x+step, z, .018, .37, 2.5, .003, cream)
    finish('Calle', [edges, asphalt])


def rail(start, end, fence=False):
    x0, z0 = start
    x1, z1 = end
    span = hypot(x1-x0, z1-z0)
    height = 1.65 if fence else 1.18
    width = span if z0 == z1 else .105
    depth = span if x0 == x1 else .105
    for y in (0.32, height):
        block((x0+x1)/2, (z0+z1)/2, y, width, depth, .09, metal, .01)
    count = round(span / (.5 if fence else 1.25))
    for i in range(count+1):
        block(x0+(x1-x0)*i/count, z0+(z1-z0)*i/count, height/2, .07, .07, height, metal)


def shutter(x, z, yaw, title, width=8):
    parts = []
    block(0, 0, .87, width, .2, 1.74, metal, .025)
    for i in range(11):
        block(0, .14, .14+i*.139, width-.18, .07, .055, '6c8581')
    for side in (-1, 1):
        block(side*width*.49, 0, 1.05, .2, .38, 2.1, 'dfa94c', .025)
    block(0, .16, 1.1, 2.72, .12, .48, 'dfa94c', .025)
    parts.append(label(title, 0, -.233, 1.1, .2, metal))
    built = finish(title, parts, True)
    built.location = (x, -z, 0)
    built.rotation_euler.z = yaw


# The promenade keeps its own paving and floor. All junctions are flush.
block(138, 100, -.17, 300, 300, .30, grass)
block(305, 100, -.26, 34, 330, .28, '507f8d')
block(138, 269, -.19, 300, 38, .32, '9c9478')
block(138, -75, -.25, 300, 50, .4, '778d59')
block(-31, 100, -.24, 38, 300, .4, '829166')
finish('Suelo y paisaje')

road([(126, 9), (164, 9)], [(147, 9, True)])
road([(161, -50), (161, 34)], [(161, 16, False)])
road([(161, 34), (215, 34)], [(192, 34, True)])
road([(192, 34), (192, 167)], [(192, 98, False), (192, 114, False)])
road([(-12, 49), (94.5, 49)], [(28, 49, True), (86.5, 49, True)])
road([(94.5, 22), (94.5, 176)], [(94.5, 58, False), (94.5, 114, False)])
road([(94.5, 106), (288, 106)], [(181, 106, True), (203, 106, True), (254, 106, True)])
road([(29, 172), (94.5, 172)], [(79, 172, True)])
road([(192, 167), (265, 167)], [(212, 167, True)])
road([(229, 167), (229, 211), (152, 211), (152, 250)], [(229, 181, False), (161, 211, True)])
paths = [
    ([(94.5, 18), (94.5, 24)], 8.5),
    ([(192, 34), (208, 23), (220, 20), (252, 20)], 4.4),
    ([(245, 20), (262, 35), (262, 103)], 3.8),
    ([(29, 172), (37, 149), (65, 145), (82, 155), (94.5, 156)], 5),
    ([(65, 145), (65, 172)], 4.5),
    ([(94.5, 140), (152, 140), (192, 135), (204, 135)], 4.4),
    ([(152, 140), (152, 211)], 4.4),
]
for points, width in paths:
    finish('Paseo', [strip(points, width, .023, stone)])

# The water and the boardwalk have a continuous rail, including the approaches.
block(234, 19, .004, 12, 29, .032, '538b94')
for i in range(36):
    block(228.2+i*.33, 20, .026, .32, 4.4, .018, 'wood')
finish('Estanque y pasarela')
for x in (228, 240):
    rail((x, 4.5), (x, 17.8))
    rail((x, 22.2), (x, 33.5))
for z in (4.5, 17.8, 22.2, 33.5):
    rail((228, z), (240, z))
finish('Barandilla del estanque', solid=True)

block(65, 157, .006, 22, 24, .025, stone)
block(235, 169, -.003, 62, 18, .024, 'road')
for x in range(237, 261, 3):
    block(x, 173.5, .017, .085, 4.7, .004, cream)
finish('Terrazas y aparcamiento')

# Arcades and loading fronts carry the Brisa palette and working-height details.
for x in (46, 52, 58, 64):
    block(x, 135.5, 1.7, .44, .54, 3.4, 'bca584', .045)
block(55, 134, 3.53, 20, 4.5, .6, 'd4a47f', .08)
finish('Soportales', solid=True)
for x in (238, 257):
    block(x, 153, 3.2, 18, 12, 6.4, 'c2a789', .05)
    block(x, 153, 6.43, 18.5, 12.5, .25, metal, .035)
    block(x, 159.08, 2.4, 9, .18, 4.6, '627c78')
    for y in range(1, 14):
        block(x, 159.21, y*.31, 8.9, .11, .09, '849c90')
    block(x, 159.85, .27, 11, 1.65, .54, 'aa9d82', .055)
    for offset in (-5.85, 5.85):
        block(x+offset, 160.7, .55, .18, .18, 1.1, 'dfa94c', .025)
finish('Muelles', [label('ALMACENES', 247.5, -159.17, 5.45, .55, metal)], True)

# The visible embankment, river rail, railway fence and patio walls enclose the play area.
for left, right in ((-12, 156.5), (165.5, 288)):
    middle = (left+right)/2
    span = right-left
    block(middle, -54.4, .85, span, 9, 1.7, '708555', .09)
    block(middle, -56.2, 2.15, span, 6.2, 1.4, '879760', .09)
block(161, -52.5, 3.25, 10.1, 5, .9, 'a49779', .065)
block(161, -55.05, 1.65, 9.2, .3, 3.3, '344142', .03)
for x in (156.45, 165.55):
    block(x, -51.6, 1.6, .8, 3.4, 3.2, 'a49779', .06)
finish('Talud y túnel', solid=True)
for a, b in ((-50, 101.5), (110.5, 250)):
    block(288, (a+b)/2, .12, .48, b-a, .24, 'a29d82', .03)
    rail((287.94, a), (287.94, b))
finish('Paseo del río', solid=True)
block(300.4, 106, -.13, 25, 9.4, .26, 'road')
for z in (101.3, 110.7):
    rail((288, z), (312.9, z))
finish('Tablero del puente')
for a, b in ((-12, 147.5), (156.5, 288)):
    rail((a, 250), (b, 250), fence=True)
finish('Vallado ferroviario', solid=True)
for z in (253.1, 254.8, 257.1, 258.8):
    block(138, z, .04, 300, .085, .12, metal)
for x in range(-11, 288):
    for z in (254, 258):
        block(x, z, -.005, .25, 2.65, .1, 'wood')
finish('Vías')
for a, b in ((-50, 44.5), (53.5, 250)):
    block(-12.2, (a+b)/2, 1.1, .8, b-a, 2.2, 'bca584', .03)
    block(-12.2, (a+b)/2, 2.2, .94, b-a, .2, 'd9c7a6', .025)
    for z in range(int(a)+2, int(b), 9):
        block(-12.1, z, 1.2, 1.05, .66, 2.4, 'c9b391', .045)
finish('Tapias de poniente', solid=True)
shutter(161, -49.9, 0, 'TÚNEL CERRADO', 9.2)
shutter(287.95, 106, -pi/2, 'PUENTE EN OBRAS', 9.2)
shutter(152, 249.94, pi, 'PASO CERRADO', 9.2)
shutter(-11.96, 49, pi/2, 'AVENIDA EN OBRAS', 9.2)

# One placeable set for landmarks and the temporary tutorial gates.
for x in (-.99, .99):
    block(x, 0, .5, .18, .31, 1, metal, .02)
block(0, 0, .76, 2.35, .22, .39, 'd39143', .03)
for x in (-.85, -.3, .25, .8):
    block(x, .12, .76, .23, .05, .24, cream, .02)
finish('TutorialGate')
block(0, 0, .45, .19, .28, .9, metal, .02)
block(0, 0, 1.04, .63, .37, .49, '107568', .055)
block(0, .193, 1.15, .41, .035, .066, metal, .01)
finish('Mailbox', [label('CORREO', 0, -.198, 1.01, .101, cream)])
block(0, 0, .48, .16, .23, .96, '6e5749', .025)
block(0, 0, .97, .68, .14, .38, '107568', .032)
finish('ServicePost', [label('BRISA', 0, -.084, .97, .14, cream)])

output = root / 'builds/mvp/blender/brisa_d5.glb'
output.parent.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(
    filepath=str(output),
    export_format='GLB', export_apply=True,
)
