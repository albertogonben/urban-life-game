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
