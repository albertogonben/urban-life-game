extends Node3D
const SENSITIVITY := 0.0025
var yaw := 0.0
var pitch := -0.22
var arm: SpringArm3D
var camera: Camera3D

func _ready() -> void:
 top_level = true
 global_position = get_parent().global_position + Vector3(0,1.55,0)
 arm = SpringArm3D.new()
 arm.spring_length = 5.6
 arm.margin = 0.22
 arm.collision_mask = 1
 var shape := SphereShape3D.new()
 shape.radius = 0.22
 arm.shape = shape
 add_child(arm)
 camera = Camera3D.new()
 camera.fov = 66.0
 camera.near = 0.12
 camera.far = 150.0
 camera.current = true
 arm.add_child(camera)
 arm.add_excluded_object(get_parent().get_rid())
 arm.rotation.x = pitch

func _unhandled_input(event: InputEvent) -> void:
 if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
  rotate_from_mouse(event.relative)

func rotate_from_mouse(relative: Vector2) -> void:
 yaw -= relative.x * SENSITIVITY
 pitch = clampf(pitch-relative.y*SENSITIVITY,-0.85,0.38)

func _physics_process(delta: float) -> void:
 global_position = global_position.lerp(get_parent().global_position+Vector3(0,1.55,0),1.0-exp(-20.0*delta))
 rotation.y = lerp_angle(rotation.y,yaw,1.0-exp(-24.0*delta))
 arm.rotation.x = lerpf(arm.rotation.x,pitch,1.0-exp(-24.0*delta))
