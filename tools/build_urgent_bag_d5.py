"""Original Barrio Brisa dispatch bag. Run with Blender 4.5 in background."""
from math import cos, pi, sin
from pathlib import Path

import bpy


bpy.ops.wm.read_factory_settings(use_empty=True)


def material(name, color):
    result = bpy.data.materials.new(name)
    result.diffuse_color = (*color, 1)
    result.roughness = .83
    return result


def cord(name, points, radius, finish):
    curve = bpy.data.curves.new(name, 'CURVE')
    curve.dimensions = '3D'
    curve.bevel_depth = radius
    curve.bevel_resolution = 2
    spline = curve.splines.new('BEZIER')
    spline.bezier_points.add(len(points) - 1)
    for point, position in zip(spline.bezier_points, points):
        point.co = position
        point.handle_left_type = point.handle_right_type = 'AUTO'
    piece = bpy.data.objects.new(name, curve)
    bpy.context.collection.objects.link(piece)
    piece.data.materials.append(finish)


canvas = material('Amber canvas', (.66, .32, .055))
binding = material('Petrol webbing', (.025, .14, .14))
zipper = material('Light stitching', (.9, .74, .44))

# Superellipse cross sections give the fabric a rounded base, bulging sides and
# a recessed zip at the top. The cloth folds taper into the stitched binding.
sides = 32
rings = [(0, .20, .12), (.04, .235, .156), (.18, .24, .16),
         (.30, .218, .135), (.36, .194, .104), (.39, .17, .044), (.395, .166, .014)]
vertices = []
for z, width, depth in rings:
    for index in range(sides):
        angle = 2 * pi * index / sides
        x, y = cos(angle), sin(angle)
        fold = 1 + .021 * cos(7 * angle) * sin(pi * z / .395)
        vertices.append((width * abs(x)**.63 * (1 if x >= 0 else -1) * fold,
                         depth * abs(y)**.64 * (1 if y >= 0 else -1) * fold, z))
faces = [tuple(reversed(range(sides)))]
for row in range(len(rings) - 1):
    for index in range(sides):
        a = row * sides + index
        b = row * sides + (index + 1) % sides
        faces.append((a, b, b + sides, a + sides))
faces.append(tuple(range(len(vertices) - sides, len(vertices))))
mesh = bpy.data.meshes.new('Stitched canvas')
mesh.from_pydata(vertices, [], faces)
bag = bpy.data.objects.new('UrgentBag', mesh)
bpy.context.collection.objects.link(bag)
mesh.materials.append(canvas)
mesh.materials.append(binding)
for face in mesh.polygons:
    face.use_smooth = 0 < face.index < len(mesh.polygons) - 1
    face.material_index = int(face.index <= sides or face.index > sides * (len(rings) - 2))

for side in [-1, 1]:
    cord('Reinforced handle', [(-.12, side*.154, .15), (-.12, side*.142, .29),
         (-.10, side*.094, .445), (0, side*.09, .49), (.10, side*.094, .445),
         (.12, side*.142, .29), (.12, side*.154, .15)], .014, binding)
    cord('Reflective seam', [(-.09, side*.161, .205), (0, side*.163, .208),
         (.09, side*.161, .205)], .006, zipper)
cord('Zip', [(-.158, 0, .394), (0, 0, .399), (.158, 0, .394)], .007, zipper)

bpy.ops.object.select_all(action='SELECT')
bpy.context.view_layer.objects.active = bag
bpy.ops.object.convert(target='MESH')
bpy.ops.object.join()
output = Path(__file__).resolve().parents[1] / 'builds/mvp/blender'
output.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(filepath=str(output / 'urgent_bag_d5.glb'), export_format='GLB', export_animations=False)
