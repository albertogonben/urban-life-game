extends CanvasLayer

var qa := false
var timer := 0.0
var panel := Label.new()

func _ready() -> void:
 panel.position = Vector2(20, 56)
 panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
 panel.hide()
 add_child(panel)
 if OS.has_feature("web"):
  qa = bool(JavaScriptBridge.eval("new URLSearchParams(location.search).get('qa') === '1'"))

 elif "--capture-mvp" in OS.get_cmdline_user_args():
  await get_tree().physics_frame
  await get_tree().physics_frame
  await RenderingServer.frame_post_draw
  var error := get_viewport().get_texture().get_image().save_png("res://builds/qa/native.png")
  if error != OK:
   push_error("Native capture failed")

func _unhandled_input(event: InputEvent) -> void:
 if event.is_action_pressed("toggle_fps"):
  panel.visible = not panel.visible

func _process(delta: float) -> void:
 timer += delta
 if timer < 0.1:
  return
 timer = 0
 if panel.visible:
  panel.text = "%d FPS" % Engine.get_frames_per_second()
 if qa:
  var main = get_parent()
  var p = main.player
  var stats := {"scene":main.scene_file_path,"players":get_tree().get_nodes_in_group("player").size(),
   "time":main.session.time_label(),"active":main.session.controlled,"x":p.position.x,"z":p.position.z,
   "speed":p.velocity.length(),"yaw":p.rig.yaw,"zoom":p.rig.desired_distance,"metrics":panel.visible}
  JavaScriptBridge.eval("window.mvpQA = " + JSON.stringify(stats))
