extends SceneTree

const Cast = preload("res://scripts/mvp/protagonists.gd")
var main

func _initialize() -> void:
 run.call_deferred()

func press(code: Key, echo := false) -> void:
 for down in [true,false]:
  var event := InputEventKey.new()
  event.keycode = code
  event.physical_keycode = code
  event.pressed = down
  event.echo = down and echo
  root.push_input(event)

func capture(label: String, prefix := "selector", fullscreen := false) -> void:
 for i in 6:
  await RenderingServer.frame_post_draw
 var image := root.get_texture().get_image()
 if (not fullscreen and image.get_size() != Vector2i(1280,720)) or image.save_png("res://builds/qa/"+prefix+"-"+label+".png") != OK:
  push_error("Capture failed")

func run() -> void:
 for id in Cast.IDS:
  var resource: PackedScene = Cast.PEOPLE[id].scene
  for changed in [false,true]:
   # Repack only the in-memory resource. Never touch the scene or GLB on disk.
   if changed:
    var copy := resource.instantiate()
    copy.model_scale = .91
    if resource.pack(copy) != OK:
     push_error("Cannot repack trial")
    copy.free()
   main = load("res://scenes/mvp/main.tscn").instantiate()
   root.add_child(main)
   await process_frame
   var ui = main.selector
   press(KEY_N)
   if id == "diego":
    press(KEY_DOWN)
   var portrait = ui.portraits[ui.index].get_child(0).get_child(0).get_node("Visual")
   var expected := .91 if changed else 1.0
   var glb: PackedScene = portrait.model_scene
   for visual in [portrait,ui.model]:
    if visual.character_id != StringName(id) or visual.model_scene != glb or visual.current_state != "idle" or not is_equal_approx(visual.model_scale,expected):
     push_error("Preview mismatch")
   if not changed:
    for side in ["front","side","back"]:
     await capture(id+"-"+side)
     for i in 3:
      press(KEY_RIGHT)
   press(KEY_ENTER)
   press(KEY_ENTER,true)
   if ui.step != ui.Step.EDIT or main.player.is_physics_processing():
    push_error("Control leak")
   press(KEY_ENTER)
   press(KEY_ENTER)
   for frame in 4:
    if main.selector == null:
     break
    await process_frame
   if main.selector != null:
    push_error("Preparation did not finish")
   var player = main.player.visual
   if player.character_id != StringName(id) or not is_equal_approx(player.model_scale,expected) or player.model_scene != glb:
    push_error("Player mismatch")
   if not changed:
    await capture(id+"-studio")
   print(id," model_scale=",expected," preview, portrait, player")
   main.free()
 print("Selector complete")
 quit()
