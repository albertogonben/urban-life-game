class_name UrbanGeometry
extends RefCounted

static var materials: Dictionary = {}

static func material(color: Color) -> StandardMaterial3D:
 if not materials.has(color):
  var mat := StandardMaterial3D.new()
  mat.albedo_color = color
  mat.roughness = 0.86
  materials[color] = mat
 return materials[color]

static func box(parent: Node3D, at: Vector3, size: Vector3, color: Color, solid: bool = false) -> MeshInstance3D:
 var mesh := BoxMesh.new()
 mesh.size = size
 return place(parent, at, mesh, color, solid)

static func cylinder(parent: Node3D, at: Vector3, radius: float, height: float, color: Color, solid: bool = false, top: float = -1.0) -> MeshInstance3D:
 var mesh := CylinderMesh.new()
 mesh.bottom_radius = radius
 mesh.top_radius = radius if top < 0.0 else top
 mesh.height = height
 mesh.radial_segments = 8
 return place(parent, at, mesh, color, solid)

static func place(parent: Node3D, at: Vector3, mesh: Mesh, color: Color, solid: bool) -> MeshInstance3D:
 var visual := MeshInstance3D.new()
 visual.mesh = mesh
 visual.material_override = material(color)
 visual.position = at
 parent.add_child(visual)
 if solid:
  var body := StaticBody3D.new()
  body.collision_layer = 1
  body.collision_mask = 0
  visual.add_child(body)
  var collider := CollisionShape3D.new()
  if mesh is BoxMesh:
   var shape := BoxShape3D.new()
   shape.size = mesh.size
   collider.shape = shape
  else:
   var shape := CylinderShape3D.new()
   shape.radius = mesh.bottom_radius
   shape.height = mesh.height
   collider.shape = shape
  body.add_child(collider)
 return visual
