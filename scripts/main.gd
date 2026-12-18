extends Node3D

func _enter_tree() -> void:
 for binding in [["move_forward",KEY_W],["move_back",KEY_S],["move_left",KEY_A],["move_right",KEY_D],["sprint",KEY_SHIFT],["toggle_fps",KEY_F3],["reset_camera",KEY_R]]:
  if not InputMap.has_action(binding[0]):
   InputMap.add_action(binding[0])
   var key := InputEventKey.new()
   key.physical_keycode = binding[1]
   InputMap.action_add_event(binding[0],key)

func _unhandled_input(event: InputEvent) -> void:
 if event.is_action_pressed("ui_cancel"):
  Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
 if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
  Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# Explicit local QA mode; no telemetry service or network transmission.
var web_qa_enabled := false
var qa_timer := 0.0

func _ready() -> void:
 var rig = $Player/CameraRig
 rig.yaw = -1.32
 rig.rotation.y = rig.yaw
 rig.pitch = -0.035
 rig.camera.fov = 61
 $Player/Visual.rotation.y = rig.yaw

 if OS.has_feature("web"):
  web_qa_enabled = bool(JavaScriptBridge.eval("new URLSearchParams(location.search).get('qa') === '1'"))
  # Cancel browser scrolling only while this canvas owns pointer lock.
  JavaScriptBridge.eval("document.getElementById('canvas').addEventListener('wheel', function(e) { if(document.pointerLockElement === e.currentTarget) e.preventDefault(); }, {passive:false});")

func _process(delta: float) -> void:
 if not web_qa_enabled:
  return
 qa_timer += delta
 if qa_timer < 0.25:
  return
 qa_timer = 0.0
 var player := $Player
 var stats := {"fps":Engine.get_frames_per_second(),"x":player.position.x,"y":player.position.y,"z":player.position.z,"animation":player.visual.animation_state(),"clip":String(player.visual.animator.current_animation),"bones":player.visual.skeleton.get_bone_count(),"yaw":player.rig.rotation.y,"pitch":player.rig.arm.rotation.x,"arm":player.rig.arm.get_hit_length(),"zoom":player.rig.desired_distance,"fps_visible":$HUD.panel.visible}
 JavaScriptBridge.eval("window.urbanLifeQA = " + JSON.stringify(stats))
