extends SceneTree
## Native rendering is required to bake the deformed vertices (D1-T03).
const Brisa = preload("res://scripts/mvp/brisa.gd")
var model := "diego" if "--diego" in OS.get_cmdline_user_args() else "nico"
var main
var player: CharacterBody3D
var visual: Node3D
var mesh: MeshInstance3D
var soles := [[],[]]
var failed := false

func _initialize() -> void:
 run.call_deferred()

func check(ok: bool, message: String) -> void:
 if not ok:
  failed = true
  push_error(message)

func capture(label: String) -> void:
 var path := "res://builds/qa/"+model+"-"+label+".png"
 check(root.get_texture().get_image().save_png(path) == OK,"capture "+label)

func vertices() -> PackedVector3Array:
 var baked := mesh.bake_mesh_from_current_skeleton_pose()
 return mesh.global_transform * baked.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]

func cycle(state: String) -> void:
 var animator: AnimationPlayer = visual.animator
 visual.set_process(false)
 animator.stop()
 animator.play(visual.clips[state])
 animator.speed_scale = 0
 var support := []
 var heights := []
 var hips := []
 var turns := []
 var drops := []
 for i in 48:
  animator.seek(animator.current_animation_length*i/48.0,true)
  await RenderingServer.frame_post_draw
  var points := vertices()
  var low := INF
  var high := -INF
  for j in points.size():
   var local := points[j]-player.global_position
   low = minf(low,local.y)
   high = maxf(high,local.y)
   if state == "idle" and i == 0 and local.y < .03:
    soles[int(local.x>0)].append(j)
  support.append(roundi(low*1000))
  heights.append(roundi(high*1000))
  if model == "diego" and state == "idle":
   var rig: Skeleton3D = visual.skeleton
   turns.append(rig.get_bone_pose_rotation(rig.find_bone("Cabeca")))
   drops.append(rig.get_bone_global_pose(rig.find_bone("Braco_E")).origin.y)
  hips.append(roundi(visual.skeleton.get_bone_global_pose(0).origin.x*1000))
 print(state," height mm=",heights.min(),"..",heights.max()," support mm=",support)
 check(support.min() >= -6 and support.min() <= 6,state+" contact")
 if state == "run":
  check(support.max()>50 and support[12]<=6 and support[36]<=6,"flight and stance")
 else:
  check(support.max()<=6,state+" continuous support")
 if state == "idle":
  print("hip X mm=",hips.min(),"..",hips.max()," soles=",soles[0].size(),"/",soles[1].size())
  check(heights.min()>1660 and heights.max()<1730,"idle")
  if model == "nico":
   check(hips.min()<-35 and hips.max()>35,"shift")
  else:
   var arc := rad_to_deg(turns[12].angle_to(turns[36]))
   var drop := float(drops.max()-drops.min())*1000
   print("head arc deg=",arc," shoulder travel mm=",drop)
   check(arc>15 and arc<30 and drop>8 and drop<25,"relax")
  for foot in soles:
   check(not foot.is_empty(),"sole vertices")

# Follow the same material point across consecutive frames in ground contact.
# Re-select the lowest vertex as the sole rolls from heel to toe.
func travel(state: String, frames: int, speed: float) -> void:
 player.test_running = state == "run"
 player.test_direction = Vector2.ZERO if state == "idle" else Vector2.UP
 for i in 25:
  await RenderingServer.frame_post_draw
 var start := player.global_position
 var prev := vertices()
 var distances := [0.0,0.0]
 var steps := [0,0]
 var peak := 0.0
 var bounds := []
 for i in frames:
  await RenderingServer.frame_post_draw
  var points := vertices()
  var floor_y := player.global_position.y
  var lowest := INF
  for side in 2:
   var index: int = soles[side][0]
   for j in soles[side]:
    if prev[j].y < prev[index].y:
     index = j
    lowest = minf(lowest,points[j].y-floor_y)
   if maxf(prev[index].y,points[index].y)-floor_y < .006:
    var delta := points[index]-prev[index]
    var mm := 1000*Vector2(delta.x,delta.z).length()
    distances[side] += mm
    steps[side] += 1
    peak = maxf(peak,mm)
  bounds.append(roundi(lowest*1000))
  prev = points
  if i in [0,8,16,24,32,40,48,56]:
   capture(state+"-"+str(i))
 var distance := start.distance_to(player.global_position)
 print(state," distance=",distance," frames=",frames," support mm=",bounds.min(),"..",bounds.max(),
  " contact pairs=",steps," cumulative mm=",distances," peak mm/frame=",peak)
 check(visual.current_state==state and absf(distance-speed*frames/60.0)<.01,state+" speed")
 check(steps.min()>5 and peak<12 and bounds.min()>=-6,state+" planted feet")
 if state!="run":
  check(bounds.max()<=6,state+" grounded")
 if state!="idle":
  var forward: Vector3 = visual.get_node("CharacterModel").global_basis.z
  check(forward.dot(start.direction_to(player.global_position))>.999,state+" orientation")

func run() -> void:
 main = load("res://scenes/mvp/main.tscn").instantiate()
 root.add_child(main)
 main.set_process(false)
 main.set_control(true)
 player = main.player
 player.input_override = true
 visual = player.visual
 mesh = visual.find_children("*","MeshInstance3D",true,false)[0]
 check(visual.character_id==model and visual.skeleton.get_bone_count()==19,model+" rig")
 check(mesh.mesh.get_surface_count()==1 and visual.clips.size()==3,model+" surface and clips")
 for i in 12:
  await RenderingServer.frame_post_draw
 capture("studio")
 for state in ["idle","walk","run"]:
  await cycle(state)
 visual.animator.stop()
 visual.current_state = ""
 visual.set_process(true)
 main.inside = false
 main.session.crossed(&"leave_home")
 main.arrive(Vector3(29,0,2.5),-PI/2)
 for i in 25:
  await RenderingServer.frame_post_draw
 capture("game")
 player.rig.desired_distance = 2.0
 player.rig.pitch = -.35
 for view in [["front",PI/2],["profile",0.0],["back",-PI/2]]:
  player.rig.yaw = view[1]
  for i in 36:
   await RenderingServer.frame_post_draw
  capture(view[0])
 player.rig.reset_view()
 await travel("idle",240,0.0)
 await travel("walk",120,1.6)
 await travel("run",90,4.5)
 player.test_direction = Vector2.LEFT
 for i in 34:
  await RenderingServer.frame_post_draw
  if i in [6,14,30]:
   capture("turn-"+str(i))
 check(absf(angle_difference(visual.rotation.y,0))<.01,"quarter turn")
 player.test_direction = Vector2.ZERO
 for i in 32:
  await RenderingServer.frame_post_draw
 check(visual.current_state=="idle","stop")
 main.inside = true
 main.in_shop = true
 main.session.crossed(&"market")
 main.arrive(Brisa.SHOP_SPAWN,0)
 for i in 18:
  await RenderingServer.frame_post_draw
 capture("market")
 if not failed:
  print(model+" complete")
 quit(int(failed))
