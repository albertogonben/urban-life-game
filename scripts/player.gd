extends CharacterBody3D
const WALK_SPEED := 1.6
const RUN_SPEED := 4.5
const ACCELERATION := 18.0
@onready var visual: Node3D = $Visual
@onready var rig: Node3D = $CameraRig
var recovery_point: Vector3
var input_override := false
var test_direction := Vector2.ZERO
var test_running := false

func _ready() -> void:
 recovery_point = position

func _physics_process(delta: float) -> void:
 var active := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
 var axis := Input.get_vector("move_left","move_right","move_forward","move_back") if active else Vector2.ZERO
 var running := Input.is_action_pressed("sprint")
 if input_override:
  axis = test_direction
  running = test_running
 var direction := Basis(Vector3.UP,rig.rotation.y) * Vector3(axis.x,0,axis.y).limit_length()
 var speed := RUN_SPEED if running else WALK_SPEED
 var planar := Vector2(velocity.x,velocity.z)
 var target := Vector2(direction.x,direction.z)*speed
 var brake := target.length_squared()<planar.length_squared() or target.dot(planar)<0
 planar = planar.move_toward(target,(29.0 if brake else ACCELERATION)*delta)
 velocity = Vector3(planar.x,-.5 if is_on_floor() else velocity.y-22*delta,planar.y)
 move_and_slide()
 var actual := Vector2(get_real_velocity().x,get_real_velocity().z)
 visual.motion_speed = minf(actual.length(),RUN_SPEED)
 var facing := actual
 if target.dot(actual)<0 or actual.length()<.09:
  facing = target
 if facing.length()>.09:
  visual.rotation.y = rotate_toward(visual.rotation.y,atan2(-facing.x,-facing.y),delta*16.0)
 if position.y < recovery_point.y - 10:
  position = recovery_point
  rig.global_position = global_position + Vector3.UP*1.3
  velocity = Vector3.ZERO

func _notification(what: int) -> void:
 if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
  Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
