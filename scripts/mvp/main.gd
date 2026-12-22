extends Node3D

const Brisa = preload("res://scripts/mvp/brisa.gd")
var inside := true
var switching := false
var exterior_zoom := 3.2
@onready var world = $BarrioBrisa
const Session = preload("res://scripts/mvp/session/session.gd")
var session := Session.new()
var requesting_lock := false
@onready var player = $Player

func _enter_tree() -> void:
 for binding in [["move_forward",KEY_W],["move_back",KEY_S],["move_left",KEY_A],
  ["move_right",KEY_D],["sprint",KEY_SHIFT],["toggle_fps",KEY_F3],
  ["reset_camera",KEY_R],["interact",KEY_E],["pause",KEY_ESCAPE]]:
  if not InputMap.has_action(binding[0]):
   InputMap.add_action(binding[0])
   var key := InputEventKey.new()
   key.physical_keycode = binding[1]
   InputMap.action_add_event(binding[0],key)

func _ready() -> void:
 arrive(Brisa.START,0)
 if OS.has_feature("web"):
  JavaScriptBridge.eval("""
   window.mvpLost = false;
   const canvas = document.getElementById('canvas');
   document.addEventListener('pointerlockchange', () => {
    if (!document.pointerLockElement) window.mvpLost = true;
   });
   document.addEventListener('pointerlockerror', () => window.mvpLost = true);
   document.addEventListener('visibilitychange', () => {
    if (document.hidden) window.mvpLost = true;
   });
   canvas.addEventListener('wheel', e => {
    if (document.pointerLockElement === canvas) e.preventDefault();
   }, {passive:false});
   window.addEventListener('keydown', e => {
    if (e.key === 'F3') e.preventDefault();
   }, true);
  """)
 pause_game()

func pause_game() -> void:
 requesting_lock = false
 Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
 set_control(false)

func set_control(enabled: bool) -> void:
 for action in ["move_forward","move_back","move_left","move_right","sprint","interact"]:
  if Input.is_action_pressed(action):
   for binding in InputMap.action_get_events(action):
    var release = binding.duplicate()
    release.pressed = false
    Input.parse_input_event(release)
   Input.action_release(action)
 player.velocity = Vector3.ZERO
 player.visual.motion_speed = 0.0
 # Keep SpringArm and idle animation alive while paused.
 player.set_physics_process(enabled and not switching)
 player.rig.set_process_unhandled_input(enabled and not switching)
 session.controlled = enabled
 $HUD/Status.text = "MVP   ·   " + session.time_label()
 if not enabled:
  $HUD/Status.text += "     Pausa   ·   Clic para jugar"

func _notification(what: int) -> void:
 if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
  pause_game()

func _input(event: InputEvent) -> void:
 if event.is_action_pressed("interact") and reachable():
  cross_door()
 elif event.is_action_pressed("pause"):
  pause_game()
  get_viewport().set_input_as_handled()
 elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not session.controlled:
  if OS.has_feature("web"):
   JavaScriptBridge.eval("window.mvpLost = false")
  requesting_lock = true
  Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(_delta: float) -> void:
 update_prompt()
 if not requesting_lock and not session.controlled:
  return
 var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
 if OS.has_feature("web"):
  if JavaScriptBridge.eval("window.mvpLost || document.hidden || !document.hasFocus()"):
   pause_game()
   return
  captured = bool(JavaScriptBridge.eval("!!document.pointerLockElement"))
 if requesting_lock and captured:
  requesting_lock = false
  set_control(true)
 elif session.controlled and not captured:
  pause_game()

func arrive(at: Vector3, yaw: float) -> void:
 player.position = at + Vector3.UP*.03
 player.recovery_point = player.position
 var rig = player.rig
 rig.yaw = yaw
 rig.rotation.y = yaw
 rig.pitch = -.21 if inside else -.08
 rig.arm.rotation.x = rig.pitch
 rig.camera.fov = 68 if inside else 61
 rig.home_distance = 2.2 if inside else 3.2
 rig.zoom_limit = 2.8 if inside else 6.0
 rig.desired_distance = rig.home_distance if inside else exterior_zoom
 rig.arm.spring_length = rig.desired_distance
 rig.global_position = player.position + Vector3.UP*1.3
 player.visual.rotation.y = yaw

func reachable() -> bool:
 return session.controlled and not switching and player.position.distance_to(world.doors[inside].position) < 1.65

func update_prompt() -> void:
 var door = world.doors[inside]
 var prompt = $HUD/Prompt
 prompt.visible = reachable()
 door.material_overlay = world.glow if prompt.visible else null
 if prompt.visible:
  prompt.text = "[E] Salir" if inside else "[E] Entrar"
  var camera = player.rig.camera
  var target = door.position + Vector3(0,2.1,.2)
  var size := get_viewport().get_visible_rect().size
  var pos = size * Vector2(.5,.2) if camera.is_position_behind(target) else camera.unproject_position(target)
  prompt.position = (pos-prompt.size*.5).clamp(Vector2(16,65),size-prompt.size-Vector2(16,16))

func cross_door() -> void:
 switching = true
 set_control(session.controlled)
 update_prompt()
 await create_tween().tween_property($HUD/Fade,"color:a",1.0,.16).finished
 if not inside:
  exterior_zoom = player.rig.desired_distance
 inside = not inside
 arrive(Brisa.RETURN if inside else Brisa.STREET_SPAWN,PI if inside else -2.0)
 await get_tree().physics_frame
 await get_tree().physics_frame
 await create_tween().tween_property($HUD/Fade,"color:a",0.0,.18).finished
 switching = false
 set_control(session.controlled)
