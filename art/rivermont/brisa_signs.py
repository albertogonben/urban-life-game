"""Export the Barrio Brisa wayfinding panels with Blender 4.5."""
from math import radians
from pathlib import Path

import bpy


ROOT = Path(__file__).resolve().parents[2]
bpy.ops.wm.read_factory_settings(use_empty=True)


def material(name, color, reflection=0.0):
    surface = bpy.data.materials.new(name)
    surface.use_nodes = True
    shader = next(node for node in surface.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    shader.inputs["Base Color"].default_value = (*color, 1)
    shader.inputs["Roughness"].default_value = 0.68
    shader.inputs["Emission Color"].default_value = (*color, 1)
    shader.inputs["Emission Strength"].default_value = reflection
    return surface


enamel = material("Esmalte azul petróleo", (0.024, 0.084, 0.102), 0.16)
edge = material("Marco de aluminio", (0.19, 0.30, 0.33))
lettering = material("Rotulación reflectante marfil", (0.86, 0.89, 0.77), 0.53)


def box(name, x, y, z, width, depth, height, surface):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y, z))
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = (width, depth, height)
    obj.data.materials.append(surface)
    return obj


def text(label, x, z, height, width):
    curve = bpy.data.curves.new(label, type="FONT")
    curve.body = label
    curve.size = height
    curve.resolution_u = 4
    curve.materials.append(lettering)
    obj = bpy.data.objects.new(label, curve)
    bpy.context.collection.objects.link(obj)
    obj.rotation_euler.x = radians(90)
    obj.location = (x, -0.087, z)
    bpy.context.view_layer.update()
    obj.scale.x = min(1.0, width / obj.dimensions.x)
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.convert(target="MESH")
    return bpy.context.object


def arrow(direction, x, z):
    # Rightward arrow, rotated in the plane of the panel.
    points = [(-.12, -.027), (.012, -.027), (.012, -.084), (.125, 0),
              (.012, .084), (.012, .027), (-.12, .027)]
    turns = {"right": 0, "ahead": 1, "left": 2, "back": 3}
    for _ in range(turns[direction]):
        points = [(-v, u) for u, v in points]
    mesh = bpy.data.meshes.new("Flecha")
    mesh.from_pydata([(x + u, -.087, z + v) for u, v in points], [], [tuple(range(7))])
    mesh.materials.append(lettering)
    obj = bpy.data.objects.new("Flecha", mesh)
    bpy.context.collection.objects.link(obj)
    return obj


def panel(name, rows):
    width = 2.85
    pitch = .36
    height = len(rows) * pitch + .11
    frame = box(name, 0, 0, 0, width, .15, height, edge)
    parts = [frame, box("Esmalte", 0, -.076, 0, width - .05, .02, height - .05, enamel)]
    for index, (label, direction) in enumerate(rows):
        middle = ((len(rows) - 1) / 2 - index) * pitch
        parts.append(text(label, -width / 2 + (.55 if direction else .17),
                          middle - .087, .32, width - (.68 if direction else .34)))
        if direction:
            parts.append(arrow(direction, -width / 2 + .29, middle))
    bpy.ops.object.select_all(action="DESELECT")
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = frame
    bpy.ops.object.join()
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)


panel("Mercado", [("Mercado Brisa", "ahead"), ("Ventanilla del banco", "ahead")])
panel("CruceCentral", [("Plaza de Barrio Brisa", "ahead"), ("Zona de carga", "back"),
                      ("Terrazas", "right")])
panel("CruceOlmos", [("Buzón del estanque", "ahead"), ("Buzón de Los Olmos", "right")])
panel("CruceSur", [("Soportales", "ahead"), ("Terrazas", "ahead"), ("Muelles", "left")])
panel("CruceTerrazas", [("Soportales", "ahead"), ("Terrazas", "left")])
panel("CruceMuelles", [("Bulevar", "left"), ("Muelles", "ahead")])
panel("NombrePaseo", [("Paseo de Brisa", None)])
panel("NombreOlmos", [("Calle de los Olmos", None)])
panel("NombreTerrazas", [("Avenida de las Terrazas", None)])
panel("NombreMuelles", [("Bulevar de los Muelles", None)])

output = ROOT / "builds/mvp/blender"
output.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(
    filepath=str(output / "brisa_signs.glb"), export_format="GLB",
    export_yup=True, export_animations=False,
)
