extends CharacterBody3D
const WALK_SPEED := 3.4
const RUN_SPEED := 6.4
const ACCELERATION := 16.0
@onready var visual: Node3D = $Visual
@onready var rig: Node3D = $CameraRig
var input_override := false
var test_direction := Vector2.ZERO
var test_running := false

func _physics_process(delta: float) -> void:
 var active := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
 var axis := Input.get_vector("move_left","move_right","move_forward","move_back") if active else Vector2.ZERO
 var running := Input.is_action_pressed("sprint")
 if input_override:
  axis = test_direction
  running = test_running
 var direction := Basis(Vector3.UP,rig.rotation.y) * Vector3(axis.x,0,axis.y)
 var speed := RUN_SPEED if running else WALK_SPEED
 velocity.x = move_toward(velocity.x,direction.x * speed,ACCELERATION * delta)
 velocity.z = move_toward(velocity.z,direction.z * speed,ACCELERATION * delta)
 if not is_on_floor():
  velocity.y -= 22.0 * delta
 else:
  velocity.y = -0.5
 move_and_slide()
 var horizontal := Vector2(velocity.x,velocity.z).length()
 visual.motion_speed = horizontal
 if horizontal > 0.1:
  visual.rotation.y = lerp_angle(visual.rotation.y,atan2(-velocity.x,-velocity.z),1.0-exp(-14.0*delta))
 if position.y < -10.0:
  position = Vector3(5,0.3,12)
  velocity = Vector3.ZERO

func _notification(what: int) -> void:
 if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
  Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
