extends SceneTree
var failures := 0
var checks := 0
var game: Node3D
var player: CharacterBody3D

func _initialize() -> void:
 call_deferred("run")

func check(condition: bool, message: String) -> void:
 checks += 1
 if not condition:
  failures += 1
  print("FAIL: ",message)
 else:
  print("PASS: ",message)

func frames(count: int) -> void:
 for i in count:
  await physics_frame

func reset_player(at: Vector3) -> void:
 player.global_position = at
 player.velocity = Vector3.ZERO
 player.test_direction = Vector2.ZERO
 player.test_running = false
 player.rig.yaw = 0.0
 player.rig.rotation.y = 0.0
 await frames(30)

func obstacle(at: Vector3, direction: Vector2, axis: int, maximum: float, description: String) -> void:
 await reset_player(at)
 player.test_direction = direction
 player.test_running = true
 await frames(100)
 check(player.position[axis] < maximum and player.position[axis] > maximum-0.7,description)
 player.test_direction = Vector2.ZERO

func run() -> void:
 game = load("res://scenes/main/main.tscn").instantiate()
 root.add_child(game)
 player = game.get_node("Player")
 player.input_override = true
 await frames(40)
 check(player.is_on_floor(),"Gravity and ground contact")
 check(game.get_node("Neighborhood").building_count == 8,"Eight building assemblies")
 check(get_nodes_in_group("npc").size() == 1,"One static resident")
 var imported_only := true
 for mesh: MeshInstance3D in game.find_children("*","MeshInstance3D",true,false):
  if mesh.mesh is PrimitiveMesh:
   imported_only = false
 check(imported_only,"All 3D meshes imported from Blender; no runtime primitive meshes")
 check(RivermontAssets.cache.size() == 19,"Complete Rivermont environment library instanced")
 check(player.visual.animation_state() == "idle","Idle animation")
 check(player.visual.skeleton.get_bone_count() == 22,"Rivermont v5 skeleton: 22 bones")
 for state in ["idle","walk","run"]:
  check(player.visual.animator.has_animation(player.visual.clips[state]),"Imported animation: " + state)
 var animator: AnimationPlayer = player.visual.animator
 var skeleton: Skeleton3D = player.visual.skeleton
 animator.play(player.visual.clips["walk"])
 animator.advance(0.0)
 var bone := skeleton.find_bone("shin.L")
 var pose := skeleton.get_bone_pose(bone)
 animator.advance(0.25)
 check(not pose.is_equal_approx(skeleton.get_bone_pose(bone)),"Imported walk deforms leg bone")
 check(get_nodes_in_group("npc")[0].get_node("Visual").skeleton.get_bone_count() == 22,"NPC shares Rivermont model")
 await reset_player(Vector3(0,0.2,12))
 var start := player.position
 player.test_direction = Vector2(0,-1)
 await frames(120)
 var walking: float = start.distance_to(player.position)
 check(walking > 2.6 and walking < 3.5,"Walk distance at 60 physics Hz")
 check(player.visual.animation_state() == "walk","Walk animation")
 await reset_player(Vector3(0,0.2,12))
 player.test_running = true
 player.test_direction = Vector2(0,-1)
 await frames(120)
 check(start.distance_to(player.position) > walking*1.6,"Sprint faster than walk")
 check(player.visual.animation_state() == "run","Run animation")
 await obstacle(Vector3(8,0.2,24),Vector2.RIGHT,0,10.05,"Building collision")
 await obstacle(Vector3(6,0.2,8),Vector2.RIGHT,0,7.85,"Tree trunk collision")
 await obstacle(Vector3(-5,0.2,3),Vector2.RIGHT,0,-4.1,"Decorative car collision")
 await obstacle(Vector3(5.5,0.2,15),Vector2.RIGHT,0,7.1,"Bench collision")
 await obstacle(Vector3(2,0.2,23),Vector2.RIGHT,0,4.9,"Streetlamp collision")
 await obstacle(Vector3(0,0.2,37),Vector2.DOWN,2,39.6,"Boundary collision")
 await obstacle(Vector3(8,0.2,9),Vector2.RIGHT,0,10.05,"Pharmacy facade collision")
 await obstacle(Vector3(8,0.2,-6),Vector2.RIGHT,0,10.05,"Market facade collision")
 await obstacle(Vector3(-11,0.2,25),Vector2.RIGHT,0,-9.4,"Terrace collision")
 await obstacle(Vector3(-8,0.2,21),Vector2.RIGHT,0,-7.1,"Shop board collision")
 # Facing away from the building, the arm behind the player hits its facade.
 await reset_player(Vector3(9.4,0.2,24))
 player.rig.yaw = PI/2
 await frames(80)
 check(player.rig.arm.get_hit_length() < 2.0,"Camera spring arm retracts at facade")
 await reset_player(Vector3(0,0.2,12))
 await frames(80)
 check(absf(player.rig.arm.get_hit_length()-player.rig.DEFAULT_DISTANCE)<0.05,"Camera recovers desired distance in open street")
 player.rig.zoom(-100.0)
 await frames(60)
 check(is_equal_approx(player.rig.desired_distance,1.8) and absf(player.rig.arm.get_hit_length()-1.8)<0.05,"Zoom minimum and smooth convergence")
 player.rig.zoom(100.0)
 await frames(60)
 check(is_equal_approx(player.rig.desired_distance,6.0) and player.rig.arm.get_hit_length()>5.9,"Zoom maximum and convergence")
 await reset_player(Vector3(9.4,0.2,24))
 player.rig.yaw = PI/2
 await frames(80)
 check(player.rig.arm.get_hit_length()<2.0 and is_equal_approx(player.rig.desired_distance,6.0),"Obstacle preserves requested zoom")
 await reset_player(Vector3(0,0.2,12))
 await frames(80)
 check(player.rig.arm.get_hit_length()>5.9,"Full zoom recovers after obstacle")
 player.rig.reset_view()
 await frames(80)
 check(is_equal_approx(player.rig.desired_distance,player.rig.DEFAULT_DISTANCE) and absf(player.rig.arm.rotation.x-player.rig.DEFAULT_PITCH)<0.01,"Reset restores distance and pitch")
 # Headless cannot capture the mouse; test look mathematics directly.
 var mouse := InputEventMouseMotion.new()
 Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
 mouse.relative = Vector2(0,10000)
 player.rig.rotate_from_mouse(mouse.relative)
 check(is_equal_approx(player.rig.pitch,-0.85),"Camera lower pitch clamp")
 mouse.relative = Vector2(0,-10000)
 player.rig.rotate_from_mouse(mouse.relative)
 check(is_equal_approx(player.rig.pitch,0.38),"Camera upper pitch clamp")
 Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
 player.input_override = false
 player.velocity = Vector3.ZERO
 var paused_start := player.position
 Input.action_press("move_forward")
 await frames(30)
 Input.action_release("move_forward")
 check(player.position.distance_to(paused_start)<0.1,"Movement suspended when mouse released")
 print("RESULT: %d checks; %d failures. Headless logic/physics only; browser testing separate." % [checks,failures])
 game.queue_free()
 await process_frame
 quit(1 if failures else 0)
