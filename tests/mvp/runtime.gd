extends SceneTree

const Brisa = preload("res://scripts/mvp/brisa.gd")

func press(main, echo := false, code := KEY_E) -> void:
 var key := InputEventKey.new()
 key.physical_keycode = code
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

func face(main, yaw: float) -> void:
 main.player.rig.yaw = yaw
 for i in 22:
  await physics_frame

func crossing(main, id: StringName, yaw := 0.0) -> void:
 await face(main,yaw)
 check(main.selected != null and main.selected.id == id,"door range "+id)
 press(main,true)
 check(not main.switching,"held E")
 var before = main.inside
 press(main)
 press(main)
 check(main.switching and not main.player.is_physics_processing(),"lock")
 for i in 36:
  await physics_frame
 check(main.inside != before and not main.switching and main.selected == null,"single crossing")
 check(main.player.is_on_floor(),"safe spawn")

func talk(main, id: StringName) -> void:
 var npc = main.selected
 check(npc != null and npc.id == id and npc.mesh.material_overlay != null,"selected "+id)
 var calls := []
 var listen := func(key): calls.append(key)
 main.talk_requested.connect(listen)
 npc.available = false
 press(main)
 main.update_prompt()
 check(main.selected == null and npc.mesh.material_overlay == null,"unavailable")
 npc.available = true
 main.update_prompt()
 press(main)
 press(main,true)
 press(main)
 main.talk_requested.disconnect(listen)
 check(calls == [id] and not main.switching,"one request")
 main.update_prompt()

func rules() -> void:
 var state = preload("res://scripts/mvp/session/session.gd").new()
 check(state.free_slots == 10 and state.balance == 0 and state.xp == 0,"initial")
 check(not state.accept() and not state.deliver(),"out of order")
 state.crossed(&"leave_home")
 state.crossed(&"market")
 state.crossed(&"leave_market")
 state.crossed(&"home")
 state.crossed(&"leave_home")
 check(state.step == state.Step.MERCHANT and state.free_slots == 10,"guide preserved before acceptance")
 state.crossed(&"market")
 check(not state.deliver() and not state.can_talk(&"neighbor"),"no parcel")
 check(state.accept() and not state.accept(),"one parcel")
 check(state.has_package and state.free_slots == 9 and state.balance == 0 and state.xp == 0,"protected")
 check(not state.shopping_unlocked and not state.mis002_unlocked,"locked")
 check(state.deliver(),"first delivery")
 for door in [&"home",&"leave_home",&"market",&"leave_market"]:
  state.crossed(door)
  check(not state.accept() and not state.deliver(),"no replay")
 check(state.completed and state.free_slots == 10 and state.balance == 20 and state.xp == 10,"single payment")
 check(state.shopping_unlocked and state.mis002_unlocked and state.time_label()=="10:00","unlocks")
 print("MIS-001 rules OK")

func offer(main) -> void:
 var dialog = main.Dialog
 var camera = main.player.rig.camera.global_transform
 talk(main,&"merchant")
 press(main,false,KEY_ENTER)
 press(main,true,KEY_ENTER)
 press(main)
 check(main.hud.dialog == dialog.OFFER and not main.session.has_package,"held confirm")
 press(main,false,KEY_TAB)
 main.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
 press(main,false,KEY_ENTER)
 check(main.hud.dialog == dialog.DETAILS and not main.session.controlled,"focus")
 main.set_control(true)
 await physics_frame
 check(camera == main.player.rig.camera.global_transform and not main.player.is_physics_processing(),"frozen view")
 press(main,false,KEY_ESCAPE)
 check(main.hud.dialog == dialog.OFFER,"details back")
 press(main,false,KEY_ESCAPE)
 check(main.hud.dialog == dialog.NONE and main.session.free_slots == 10,"close offer")
 main.update_prompt()
 talk(main,&"merchant")
 for i in 4:
  press(main,false,KEY_ENTER)
 main.update_prompt()
 press(main)
 check(not main.selected and main.session.free_slots == 9 and main.destination().id == &"leave_market","collected")

func push_limit(main, direction: Vector2, edge: float) -> void:
 var player = main.player
 await face(main,0)
 player.test_direction = direction
 for i in 150:
  await physics_frame
 player.test_direction = Vector2.ZERO
 check(abs(player.position.x-edge)<.45 and main.hud.hint.visible,"route limit "+str(player.position))

func competition(main) -> void:
 var origin: Vector3 = main.player.position+Vector3.UP*1.48
 var mesh := MeshInstance3D.new()
 main.add_child(mesh)
 var rival := Brisa.Target.new(&"rival",mesh,origin+Vector3(.38,0,-.8))
 main.world.targets.append(rival)
 main.update_prompt()
 var merchant = main.selected
 check(merchant.id == &"merchant","frontal priority")
 rival.point = origin.direction_to(merchant.point)*.9+origin
 main.update_prompt()
 check(main.selected == rival and not merchant.mesh.material_overlay,"nearest tie")
 mesh.hide()
 main.update_prompt()
 check(main.selected == merchant and not mesh.material_overlay,"hidden rival")
 main.world.targets.erase(rival)
 main.update_prompt()
 mesh.free()
 var barrier := StaticBody3D.new()
 var collider := CollisionShape3D.new()
 var box := BoxShape3D.new()
 box.size = Vector3(1,1,.05)
 collider.shape = box
 barrier.add_child(collider)
 barrier.position = origin.lerp(merchant.point,.5)
 main.add_child(barrier)
 await physics_frame
 await physics_frame
 check(main.selected == null and not main.get_node("HUD/Prompt").visible,"blocked")
 barrier.queue_free()
 await face(main,PI)
 check(main.selected == null,"looking away")
 await face(main,0)
 check(main.selected == merchant,"visible again")

func _initialize() -> void:
 run.call_deferred()

func check(ok: bool, message: String) -> void:
 if not ok:
  push_error(message)
  quit(1)

func run() -> void:
 rules()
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
 check(main.destination().id == &"leave_home","start marker")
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
  await crossing(main,&"leave_home")
  check(is_equal_approx(player.rig.desired_distance,4.2 if running else 3.2),"exterior zoom")
  if not running:
   await push_limit(main,Vector2.LEFT,Brisa.WEST)
   check(main.destination().id == &"market","market marker")
   # Fixture behind the limit to exercise the premature interaction at full range.
   main.arrive(Brisa.PLAZA,-.45)
   await face(main,-.45)
   press(main)
   check(not main.selected and not session.completed,"premature neighbor")
   main.arrive(Brisa.STREET_SPAWN,-2.0)
  else:
   await walk(player,Vector3(8,0,2.5))
   check(not main.destination(),"free exploration")
  player.rig.zoom(1)
  var turn := Vector3(64,0,2.5)
  var corner := Vector3(64,0,9)
  await walk(player,Brisa.MARKET)
  if not running:
   await walk(player,Vector3(66,0,2.5))
   await push_limit(main,Vector2.RIGHT,Brisa.MARKET_END)
   await walk(player,Brisa.MARKET)
  await walk(player,Vector3(58.5,0,1.3))
  await crossing(main,&"market")
  check(player.position.distance_to(Brisa.SHOP_SPAWN)<.08,"market arrival")
  await walk(player,Brisa.SHOP+Vector3(0,0,2.58))
  await face(main,0)
  if not running:
   check(main.destination().id == &"merchant","merchant marker")
   await competition(main)
   await offer(main)
  else:
   press(main)
   check(not main.selected and session.completed,"merchant after completion")
  await walk(player,Brisa.SHOP_SPAWN)
  await face(main,0)
  check(not main.selected and not main.get_node("HUD/Prompt").visible,"lost range")
  await walk(player,Brisa.SHOP+Vector3(0,0,6))
  await crossing(main,&"leave_market",PI)
  check(player.position.distance_to(Brisa.MARKET)<.08,"market exit")
  if not running:
   await walk(player,Brisa.STREET_SPAWN)
   await walk(player,Brisa.HOME+Vector3.BACK)
   await crossing(main,&"home")
   check(main.destination().id == &"leave_home" and session.has_package,"home with parcel")
   await walk(player,Brisa.ROOM+Vector3.BACK)
   await crossing(main,&"leave_home")
   await walk(player,Brisa.MARKET)
   await walk(player,Vector3(58.5,0,1.3))
   await crossing(main,&"market")
   await walk(player,Brisa.SHOP+Vector3(0,0,2.58))
   await face(main,0)
   press(main)
   check(not main.selected and session.has_package and session.free_slots == 9,"merchant revisit")
   await walk(player,Brisa.SHOP+Vector3(0,0,6))
   await crossing(main,&"leave_market",PI)
   check(main.destination().id == &"neighbor","plaza marker")
   await walk(player,Vector3(112,0,2.5))
   await push_limit(main,Vector2.RIGHT,Brisa.PLAZA_END)
   await walk(player,Brisa.MARKET)
  for point in [turn,corner,Brisa.PLAZA]:
   await walk(player,point)
  await face(main,-.45)
  if not running:
   check(main.get_node("HUD/Prompt").text == "[E] Entregar","delivery prompt")
   talk(main,&"neighbor")
   check(main.hud.notice_left == 7 and main.hud.dialog == main.Dialog.THANKS,"result")
   for i in 12:
    await physics_frame
   check(main.hud.notice_left == 7 and not main.hud.notice.visible,"hold while speaking")
   press(main,false,KEY_ENTER)
   await physics_frame
   await physics_frame
   check(main.hud.notice.visible and not main.hud.objective.visible,"reward only")
   main.pause_game()
   var remaining = main.hud.notice_left
   for i in 20:
    await physics_frame
   check(main.hud.notice_left == remaining,"hold while paused")
   main.set_control(true)
  press(main)
  press(main,false,KEY_ENTER)
  check(session.completed and session.balance == 20 and session.xp == 10 and session.free_slots == 10,"reward")
  check(not main.destination() and session.time_label() == "10:00","guide closed")
  for point in [corner,turn,Brisa.MARKET,Brisa.STREET_SPAWN]:
   await walk(player,point)
  print("route running=",running," ",Brisa.STREET_SPAWN.distance_to(Brisa.MARKET)," + ",
   Brisa.MARKET.distance_to(turn)+turn.distance_to(corner)+corner.distance_to(Brisa.PLAZA))
  await walk(player,Brisa.HOME+Vector3.BACK)
  await crossing(main,&"home")
  player.rig.zoom(10)
  check(is_equal_approx(player.rig.desired_distance,2.8),"interior zoom")
  check(main.player == player and session == main.session,"identity")
 var space = player.get_world_3d().direct_space_state
 for segment in [[Vector3(1,1,9),Vector3(-1,1,9)],[Vector3(125,1,9),Vector3(127,1,9)],
  [Brisa.STREET_SPAWN,Brisa.HOME],[Brisa.MARKET,Vector3(58.5,0,-1)],
  [Vector3(63,1,17),Vector3(63,1,19)],[Brisa.PLAZA,Brisa.PLAZA+Vector3.RIGHT*3],
  [Brisa.SHOP_SPAWN,Brisa.MERCHANT],[Brisa.SHOP_SPAWN,Brisa.SHOP_SPAWN+Vector3.RIGHT*3.9],
  [Brisa.PLAZA,Brisa.NEIGHBOR],[Brisa.START,Brisa.ROOM],[Brisa.START,Brisa.START+Vector3.LEFT*4]]:
  var lift := Vector3.UP*.5
  check(not space.intersect_ray(PhysicsRayQueryParameters3D.create(segment[0]+lift,segment[1]+lift,1)).is_empty(),"boundary "+str(segment))
 player.position.y -= 15
 await physics_frame
 check(player.position.distance_to(Brisa.RETURN)<.1,"recovery")
 print("MVP OK")
 quit()
