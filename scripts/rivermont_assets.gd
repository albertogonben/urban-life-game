extends RefCounted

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
