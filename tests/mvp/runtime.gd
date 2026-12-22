extends SceneTree

const Brisa = preload("res://scripts/mvp/brisa.gd")

func press(main, echo := false) -> void:
 var key := InputEventKey.new()
 key.physical_keycode = KEY_E
 key.pressed = true
 key.echo = echo
 main._input(key)

func walk(player, at: Vector3) -> void:
 for i in 2400:
  var offset: Vector3 = at-player.position
  offset.y = 0
  if offset.length() < .09:
   player.test_direction = Vector2.ZERO
   return
  var local = offset.rotated(Vector3.UP,-player.rig.rotation.y).normalized()
  player.test_direction = Vector2(local.x,local.z)
  await physics_frame
  check(abs(player.position.y-at.y)<.06,"floor at "+str(player.position))
 check(false,"blocked "+str(player.position))

func crossing(main) -> void:
 check(main.reachable(),"door range")
 var before = main.inside
 press(main)
 press(main)
 check(main.switching and not main.player.is_physics_processing(),"lock")
 for i in 36:
  await physics_frame
 check(main.inside != before and not main.switching and not main.reachable(),"single crossing")
 check(main.player.is_on_floor(),"safe spawn")

func _initialize() -> void:
 run.call_deferred()

func check(ok: bool, message: String) -> void:
 if not ok:
  push_error(message)
  quit(1)

func run() -> void:
 var main = load("res://scenes/mvp/main.tscn").instantiate()
 root.add_child(main)
 check(Brisa.DISTRICT.encloses(Brisa.CORE),"district")
 check(Brisa.CORE.encloses(Rect2(-6,-6,138,30)),"D1 footprint")
 var session = main.session
 var player = main.player
 check(get_nodes_in_group("player").size() == 1 and not session.controlled, "startup")
 check(player.visual.character_id == &"lu_arantes" and player.visual.skeleton != null, "Lu")
 main.set_process(false) # No pointer lock on the headless display.
 main.set_control(true)
 press(main)
 check(not main.switching,"out of range")
 player.input_override = true
 player.test_direction = Vector2.UP
 var start: Vector3 = player.position
 for i in 30:
  await physics_frame
 check(player.position.distance_to(start) > 0.4 and player.is_on_floor(), "walk")
 player.test_running = true
 for i in 20:
  await physics_frame
 check(player.velocity.length() > 4, "run")
 main.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
 main.pause_game()
 var stopped: Vector3 = player.position
 for i in 20:
  await physics_frame
 check(player.position == stopped and player.velocity == Vector3.ZERO, "pause")
 check(session == main.session and session.time_label() == "10:00", "session")
 main.set_control(true)
 for running in [false,true]:
  player.test_running = running
  await walk(player,Brisa.ROOM+Vector3.BACK)
  press(main,true)
  check(not main.switching,"held E")
  await crossing(main)
  check(is_equal_approx(player.rig.desired_distance,4.2 if running else 3.2),"exterior zoom")
  player.rig.zoom(1)
  var turn := Vector3(64,0,2.5)
  var corner := Vector3(64,0,9)
  for point in [Brisa.MARKET,turn,corner,Brisa.PLAZA,corner,turn,Brisa.MARKET,Brisa.STREET_SPAWN]:
   await walk(player,point)
  print("route running=",running," ",Brisa.STREET_SPAWN.distance_to(Brisa.MARKET)," + ",
   Brisa.MARKET.distance_to(turn)+turn.distance_to(corner)+corner.distance_to(Brisa.PLAZA))
  await walk(player,Brisa.HOME+Vector3.BACK)
  press(main,true)
  check(not main.switching,"held E on return")
  await crossing(main)
  player.rig.zoom(10)
  check(is_equal_approx(player.rig.desired_distance,2.8),"interior zoom")
  check(main.player == player and session == main.session,"identity")
 var space = player.get_world_3d().direct_space_state
 for segment in [[Vector3(1,1,9),Vector3(-1,1,9)],[Vector3(125,1,9),Vector3(127,1,9)],
  [Brisa.STREET_SPAWN,Brisa.HOME],[Brisa.MARKET,Vector3(58.5,0,-1)],
  [Vector3(63,1,17),Vector3(63,1,19)],[Brisa.PLAZA,Brisa.PLAZA+Vector3.RIGHT*3],
  [Brisa.START,Brisa.ROOM],[Brisa.START,Brisa.START+Vector3.LEFT*4]]:
  var lift := Vector3.UP*.5
  check(not space.intersect_ray(PhysicsRayQueryParameters3D.create(segment[0]+lift,segment[1]+lift,1)).is_empty(),"boundary "+str(segment))
 player.position.y -= 15
 await physics_frame
 check(player.position.distance_to(Brisa.RETURN)<.1,"recovery")
 print("MVP OK")
 quit()
