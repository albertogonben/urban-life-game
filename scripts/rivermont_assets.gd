class_name RivermontAssets
extends RefCounted
static var cache: Dictionary = {}

static func instance(asset_name: String, parent: Node3D, at: Vector3 = Vector3.ZERO) -> Node3D:
 if not cache.has(asset_name):
  cache[asset_name] = load("res://assets/environment/rivermont/%s.glb" % asset_name)
 var model: Node3D = cache[asset_name].instantiate()
 model.position = at
 parent.add_child(model)
 return model

static func collider(parent: Node3D, at: Vector3, size: Vector3) -> void:
 var body := StaticBody3D.new()
 body.position = at
 body.collision_layer = 1
 body.collision_mask = 0
 parent.add_child(body)
 var collision := CollisionShape3D.new()
 var shape := BoxShape3D.new()
 shape.size = size
 collision.shape = shape
 body.add_child(collision)

static func block(parent: Node3D, at: Vector3, size: Vector3, color: Color, solid: bool = false) -> Node3D:
 var model := instance("unit_block",parent,at)
 model.scale = size
 var mesh := model.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
 mesh.material_override = UrbanGeometry.material(color)
 if solid:
  collider(parent,at,size)
 return model
