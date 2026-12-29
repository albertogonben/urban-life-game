extends Node3D
const SENSITIVITY := 0.0025
const DEFAULT_DISTANCE := 3.2
const MIN_DISTANCE := 1.8
const MAX_DISTANCE := 6.0
const DEFAULT_PITCH := -0.10
var sensitivity := SENSITIVITY
var zoom_limit := MAX_DISTANCE
var home_distance := DEFAULT_DISTANCE
var yaw := 0.0
var pitch := DEFAULT_PITCH
var desired_distance := DEFAULT_DISTANCE
var arm: SpringArm3D
var camera: Camera3D

func _ready() -> void:
 top_level = true
 global_position = get_parent().global_position + Vector3(0,1.30,0)
 arm = SpringArm3D.new()
 arm.spring_length = DEFAULT_DISTANCE
 arm.margin = 0.22
 arm.collision_mask = 1
 var shape := SphereShape3D.new()
 shape.radius = 0.22
 arm.shape = shape
 add_child(arm)
 camera = Camera3D.new()
 camera.fov = 70.0
 camera.near = 0.12
 camera.far = 150.0
 camera.current = true
 arm.add_child(camera)
 arm.add_excluded_object(get_parent().get_rid())
 arm.rotation.x = pitch

func _unhandled_input(event: InputEvent) -> void:
 if event.is_action_pressed("reset_camera"):
  reset_view()
  get_viewport().set_input_as_handled()
 if event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
  if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
   zoom(-0.4 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 0.4)
   get_viewport().set_input_as_handled()
 if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
  rotate_from_mouse(event.relative)

func zoom(amount: float) -> void:
 desired_distance = clampf(desired_distance + amount,MIN_DISTANCE,zoom_limit)

func reset_view() -> void:
 yaw = get_parent().visual.rotation.y
 pitch = DEFAULT_PITCH
 desired_distance = home_distance

func rotate_from_mouse(relative: Vector2) -> void:
 yaw -= relative.x * sensitivity
 pitch = clampf(pitch-relative.y*sensitivity,-0.85,0.38)

func _physics_process(delta: float) -> void:
 global_position = global_position.lerp(get_parent().global_position+Vector3(0,1.30,0),1.0-exp(-20.0*delta))
 arm.spring_length = lerpf(arm.spring_length,desired_distance,1.0-exp(-10.0*delta))
 rotation.y = lerp_angle(rotation.y,yaw,1.0-exp(-24.0*delta))
 arm.rotation.x = lerpf(arm.rotation.x,pitch,1.0-exp(-24.0*delta))
