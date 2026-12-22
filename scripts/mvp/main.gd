extends Node3D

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
 var rig = player.rig
 rig.yaw = -1.32
 rig.rotation.y = rig.yaw
 rig.pitch = -0.035
 rig.camera.fov = 61
 player.visual.rotation.y = rig.yaw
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
 player.set_physics_process(enabled)
 player.rig.set_process_unhandled_input(enabled)
 session.controlled = enabled
 $HUD/Status.text = "MVP   ·   " + session.time_label()
 if not enabled:
  $HUD/Status.text += "     Pausa   ·   Clic para jugar"

func _notification(what: int) -> void:
 if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
  pause_game()

func _input(event: InputEvent) -> void:
 if event.is_action_pressed("pause"):
  pause_game()
  get_viewport().set_input_as_handled()
 elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not session.controlled:
  if OS.has_feature("web"):
   JavaScriptBridge.eval("window.mvpLost = false")
  requesting_lock = true
  Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(_delta: float) -> void:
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
