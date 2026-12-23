extends SceneTree
## Native-only fixture. Configure the same Visual before it enters the tree.
const Brisa = preload("res://scripts/mvp/brisa.gd")

func _initialize() -> void:
 run.call_deferred()

func run() -> void:
 var main = load("res://scenes/mvp/main.tscn").instantiate()
 var visual = main.get_node("Player/Visual")
 visual.character_id = &"rig_trial"
 visual.display_name = "Ensayo Quaternius"
 visual.model_scene = preload("res://tests/mvp/rig_trial.glb")
 visual.model_scale = .39
 visual.clip_names = {"idle":"rest","walk":"step","run":"dash"}
 # Skin samples adjusted after Godot import. Preserve airborne run frames.
 visual.support_mm = {
  "idle":[2,2,2,3,3,4,6,7,8,9,9,10,9,8,7,6,4,3,3,2],
  "walk":[1,-1,-1,-1,1,6,5,8,1,7,18,5,9,-4,-2,9,12,14,3,2],
  "run":[0,0,0,0,0,-5,9,11,0,0,0,0,0,0,0,5,12,0,0,0]}
 root.add_child(main)
 var mesh: MeshInstance3D = visual.find_children("*","MeshInstance3D",true,false)[0]
 print("bones=",visual.skeleton.get_bone_count()," surfaces=",mesh.mesh.get_surface_count()," clips=",visual.clips)
 if visual.skeleton.get_bone_count() != 31 or mesh.mesh.get_surface_count() != 6 or visual.clips.size() != 3:
  push_error("Unexpected rig")
  quit(1)
  return
 for room in ["studio","market"]:
  main.arrive(Brisa.START if room == "studio" else Brisa.SHOP_SPAWN,0)
  main.player.position.y -= .03
  for speed in [0.0,1.6,4.5]:
   visual.motion_speed = speed
   for i in 12:
    await process_frame
   var state: String = visual.current_state
   var animator: AnimationPlayer = visual.animator
   if state != {0.0:"idle",1.6:"walk",4.5:"run"}[speed] or not animator.is_playing():
    push_error("Motion mismatch")
    quit(1)
    return
   var support := []
   var heights := []
   animator.speed_scale = 0
   visual.set_process(false)
   for i in 20:
    animator.seek(animator.current_animation_length*i/20.0,true)
    await RenderingServer.frame_post_draw
    var baked := mesh.bake_mesh_from_current_skeleton_pose()
    var bounds: AABB = (main.player.global_transform.affine_inverse()*mesh.global_transform)*baked.get_aabb()
    support.append(roundi(bounds.position.y*1000))
    heights.append(roundi(bounds.size.y*1000))
    if i == 5:
     var path: String = "res://builds/qa/native-rig-"+room+"-"+state+".png"
     if root.get_texture().get_image().save_png(path) != OK:
      push_error("Trial capture failed")
   print(room," ",state," height mm=",heights.min(),"..",heights.max()," support mm=",support)
   if support.min() < -6 or support.min() > 6 or (state != "run" and support.max() > 6):
    push_error("Sole outside contact tolerance")
   visual.set_process(true)
 for npc in main.world.targets:
  if npc.body:
   var skin = npc.mesh.bake_mesh_from_current_skeleton_pose()
   var bounds: AABB = (npc.body.global_transform.affine_inverse()*npc.mesh.global_transform)*skin.get_aabb()
   print(npc.id," height=",bounds.size.y," support=",bounds.position.y)
 print("Rig trial complete")
 quit()
