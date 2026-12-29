extends SceneTree

# Load the world only for the route. Logic and storage need no imported meshes.
var Brisa
const Session = preload("res://scripts/mvp/session/session.gd")
const Autosave = preload("res://scripts/mvp/storage/autosave.gd")
const Checkpoint = preload("res://scripts/mvp/storage/checkpoint.gd")

class Storage:
 var data := {"primary":null,"backup":null,"candidate":null}
 var writes := []
 var fail := ""

 func exclusive(action: Callable, _unavailable: int) -> int:
  return action.call()

 func read() -> Dictionary:
  return {} if fail == "read" else data.duplicate()

 func replace(key: String, previous: Variant, value: Variant) -> bool:
  writes.append(key)
  if key == fail or data[key] != previous:
   return false
  data[key] = value
  if key == "candidate" and fail == "truncate":
   data[key] = value.left(40)
  return key != "primary" or fail != "verification"

func persistence() -> void:
 var store := Storage.new()
 var save := Autosave.new(store)
 var state := Session.new()
 save.start(state)
 var initial: String = store.data.primary
 check(store.writes.count("primary") == 1 and store.data.backup == initial,"first point")
 var before := store.writes.size()
 save = Autosave.new(store)
 save.start(state)
 state.crossed(&"leave_home")
 state.crossed(&"market")
 save.save_result(state)
 state.accept()
 save.save_result(state)
 save.retry(state)
 check(Checkpoint.encode(state) == "" and store.writes.size() == before,"no write in guide or delivery")
 state.deliver()
 store.fail = "primary"
 save.save_result(state)
 var result := save.pending
 check(save.status == Autosave.Status.WRITE_FAILED and store.data.primary == initial,"interrupted promotion")
 check(store.data.candidate == result and store.data.backup == initial,"staged only")
 var recovered := Session.new()
 Autosave.new(store).start(recovered)
 check(not recovered.completed and recovered.balance == 0,"ignore uncommitted candidate")
 store.fail = ""
 save.retry(state)
 before = store.writes.size()
 save.retry(state)
 save.save_result(state)
 check(not state.deliver() and store.writes.size() == before,"no duplicate promotion")
 check(store.data.primary == result and store.data.backup == initial and store.data.candidate == null,"retry identical point")
 for i in 3:
  recovered = Session.new()
  Autosave.new(store).start(recovered)
  check(recovered.completed and recovered.balance == 20 and recovered.xp == 10 and recovered.free_slots == 10,"load result")
  check(not recovered.deliver() and not recovered.accept() and store.writes.size() == before,"no replay on load")
 store.data.primary = "{"
 save = Autosave.new(store)
 recovered = Session.new()
 save.start(recovered)
 check(save.status == Autosave.Status.RECOVERED and not recovered.completed,"previous copy")
 store.data.backup = null
 var future := result.replace('"version":1','"version":2')
 for bad in ["","{",result.left(-1),future,result.replace('"version":1','"version":"1"'),
  result.replace("MIS-001","MIS-002"),result.replace('"completed":["MIS-001"]','"completed":true'),
  result.replace("lu_arantes","other"),result.replace("2027-01-01","2027-02-01"),
  result.replace("600","601"),result.replace('"xp":10','"xp":"10"'),
  result.replace('"balance":20','"balance":-2'),result.replace('"capacity":10','"capacity":9'),
  result.replace('"completed":["MIS-001"]','"completed":[]'),result.replace("{",'{"parcel":true,')]:
  store.data.primary = bad
  save = Autosave.new(store)
  recovered = Session.new()
  save.start(recovered)
  check(save.status == (Autosave.Status.INCOMPATIBLE if bad == future else Autosave.Status.INVALID),"reject malformed point")
  save.save_result(state)
  check(store.writes.size() == before and not recovered.completed and store.data.primary == bad,"preserve unknown")
 for auxiliary in ["backup","candidate"]:
  store.data = {"primary":initial,"backup":initial,"candidate":null}
  store.data[auxiliary] = future
  var protected_records := store.data.duplicate()
  recovered = Session.new()
  save = Autosave.new(store)
  save.start(recovered)
  check(save.status == Autosave.Status.INCOMPATIBLE,"unknown "+auxiliary)
  recovered.crossed(&"leave_home")
  recovered.crossed(&"market")
  recovered.accept()
  recovered.deliver()
  save.save_result(recovered)
  save.retry(recovered)
  check(store.data == protected_records and store.writes.size() == before,"protect "+auxiliary)
 for failure in ["candidate","truncate","backup","read","verification"]:
  store = Storage.new()
  store.fail = failure
  save = Autosave.new(store)
  recovered = Session.new()
  save.start(recovered)
  check(save.status != Autosave.Status.OK and store.data.primary == (save.pending if failure == "verification" else null),"failure "+failure)
  if failure == "truncate":
   continue
  store.fail = ""
  save.retry(recovered)
  check(save.status == Autosave.Status.OK and store.writes.count("primary") == 1,"verified retry "+failure)
 for failure in ["primary","read","verification"]:
  store = Storage.new()
  store.fail = failure
  save = Autosave.new(store)
  recovered = Session.new()
  save.start(recovered)
  initial = save.pending
  recovered.crossed(&"leave_home")
  recovered.crossed(&"market")
  recovered.accept()
  before = store.writes.size()
  store.fail = ""
  save.retry(recovered)
  check(store.writes.size() == before,"retry blocked until delivery")
  recovered.deliver()
  save.save_result(recovered)
  check(save.status == Autosave.Status.OK and store.data.backup == initial,"storage recovered at delivery")
  check(Checkpoint.decode(store.data.primary).balance == 20,"saved after first write failure")
 print("MIS-001 autosave OK")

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
 var start_tick := Engine.get_physics_frames()
 press(main)
 press(main)
 check(main.switching and not main.player.is_physics_processing(),"lock")
 while main.switching and Engine.get_physics_frames()-start_tick < 36:
  await physics_frame
 print("door ",id," seconds=",snappedf((Engine.get_physics_frames()-start_tick)/60.0,.01))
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
 press(main,false,KEY_I)
 var stock = main.hud.stock
 check(main.hud.dialog == dialog.INVENTORY and stock.rows.item_count == 1,"backpack from play")
 press(main,false,KEY_DELETE)
 check(stock.action == stock.Action.NONE,"protected discard unavailable")
 press(main,false,KEY_ENTER)
 check(stock.mission_detail and "vecina" in stock.detail.text,"protected unit opens its mission")
 press(main,false,KEY_ESCAPE)
 check(not stock.mission_detail and stock.rows.is_selected(0),"return to selected unit")
 press(main,false,KEY_ESCAPE)
 check(main.hud.dialog == dialog.NONE and main.session.has_package and main.player.is_physics_processing(),"return with parcel")

func shopping(main) -> void:
 var stock = main.hud.stock
 var session = main.session
 var player = main.player
 var camera = player.rig.camera.global_transform
 talk(main,&"merchant")
 check(main.hud.speech.text == "Comprar" and session.balance == 20,"merchant menu after MIS-001")
 press(main,false,KEY_ENTER)
 check(main.hud.dialog == main.Dialog.SHOP and stock.rows.item_count == 6,"six products from the counter")
 for i in 12:
  await physics_frame
 check(player.rig.camera.global_transform == camera and not player.is_physics_processing(),"shopping freezes camera and movement")
 press(main,false,KEY_RIGHT)
 press(main,false,KEY_ENTER)
 press(main,true,KEY_ENTER)
 check(stock.action == stock.Action.BUY and not stock.confirm and session.balance == 20,"safe default")
 press(main,false,KEY_ENTER)
 check(session.balance == 20 and session.free_slots == 10,"cancel purchase")
 press(main,false,KEY_ENTER)
 press(main,false,KEY_RIGHT)
 press(main,false,KEY_ENTER)
 press(main,true,KEY_ENTER)
 check(session.balance == 14 and session.free_slots == 8 and "2 × Pan" in stock.message.text,"one payment for two units")
 for i in 4:
  press(main,false,KEY_RIGHT)
 press(main,false,KEY_ENTER)
 check("Saldo insuficiente" in stock.detail.text and stock.action == stock.Action.NONE and session.balance == 14,"no quote with insufficient funds")
 press(main,false,KEY_I)
 check(main.hud.dialog == main.Dialog.INVENTORY and stock.rows.item_count == 2,"separate rows from shop")
 press(main,false,KEY_ENTER)
 press(main,true,KEY_ENTER)
 check(session.free_slots == 9 and stock.rows.item_count == 1,"consume one unit")
 press(main,false,KEY_DELETE)
 press(main,false,KEY_ESCAPE)
 check(session.free_slots == 9,"cancel discard")
 press(main,false,KEY_DELETE)
 press(main,false,KEY_RIGHT)
 press(main,false,KEY_ENTER)
 press(main,true,KEY_ENTER)
 check(session.free_slots == 10 and stock.rows.item_count == 0,"discard one unit")
 press(main,false,KEY_ESCAPE)
 check(main.hud.dialog == main.Dialog.SHOP and stock.quantity == 5 and "2 × Pan" in stock.message.text,"return to same quote and receipt")
 # Exercise a full backpack and the expansion price with a funded fixture.
 session.balance = 85
 check(session.inventory.receive("apple",10),"full backpack fixture")
 press(main,false,KEY_ENTER)
 check("Libera" in stock.detail.text and stock.action == stock.Action.NONE and session.balance == 85,"full backpack blocks purchase")
 press(main,false,KEY_I)
 press(main,false,KEY_SPACE)
 press(main,false,KEY_ENTER)
 check(session.balance == 85 and session.capacity == 10,"cancel expansion")
 press(main,false,KEY_SPACE)
 press(main,false,KEY_RIGHT)
 press(main,false,KEY_ENTER)
 press(main,true,KEY_ENTER)
 check(session.balance == 55 and session.capacity == 11 and session.free_slots == 1,"expand full backpack once")
 press(main,false,KEY_SPACE)
 press(main,false,KEY_RIGHT)
 press(main,false,KEY_ENTER)
 check(session.balance == 10 and session.capacity == 12 and session.free_slots == 2,"successive price and capacity")
 press(main,false,KEY_ESCAPE)
 press(main,false,KEY_ESCAPE)
 check(main.hud.dialog == main.Dialog.NONE and main.in_shop and player.is_physics_processing(),"return to market")
 # Keep the existing route assertions on the original MIS-001 reward.
 session.inventory.restore({"items":[],"xp_slots":0,"bought_slots":0})
 session.balance = 20
 print("Stock UI OK")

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
 var rival = Brisa.Target.new(&"rival",mesh,origin+Vector3(.38,0,-.8))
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
 var args := OS.get_cmdline_user_args()
 var scope := "all"
 for arg in args:
  if arg.begins_with("--scope="):
   scope = arg.trim_prefix("--scope=")
 if scope not in ["all","rules","storage","route"]:
  push_error("Unknown test scope")
  quit(1)
  return
 if scope in ["all","rules"]:
  print("BEGIN Rules")
  rules()
  preload("res://tests/mvp/inventory.gd").rules(check)
  preload("res://tests/mvp/credit.gd").rules(check)
  preload("res://tests/mvp/credit.gd").calendar_rules(check)
  preload("res://tests/mvp/list_mission.gd").rules(check)
  preload("res://tests/mvp/mail.gd").rules(check)
  preload("res://tests/mvp/urgent.gd").rules(check)
  preload("res://tests/mvp/weekly.gd").rules(check)
 if scope in ["all","storage"]:
  print("BEGIN Storage")
  persistence()
  await preload("res://tests/mvp/slots.gd").run(check,Storage)
  await preload("res://tests/mvp/saves.gd").run(check)
  await preload("res://tests/mvp/migration.gd").run(check)
  await preload("res://tests/mvp/inventory.gd").storage(check)
  await preload("res://tests/mvp/inventory.gd").box_storage(check)
  await preload("res://tests/mvp/credit.gd").storage(check)
  await preload("res://tests/mvp/credit.gd").calendar_storage(check)
  await preload("res://tests/mvp/list_mission.gd").storage(check)
  await preload("res://tests/mvp/mail.gd").storage(check)
  await preload("res://tests/mvp/urgent.gd").storage(check)
  await preload("res://tests/mvp/weekly.gd").storage(check)
 if scope in ["rules","storage"]:
  print("MVP OK ",scope)
  quit()
  return
 print("BEGIN Route")
 await load("res://tests/mvp/audio_route.gd").run(self,check)
 Brisa = load("res://scripts/mvp/brisa.gd")
 var main = load("res://scenes/mvp/main.tscn").instantiate()
 var store := Storage.new()
 main.autosave = Autosave.new(store)
 root.add_child(main)
 # The dedicated trial above owns playback. The accelerated physics route
 # otherwise queues hours of footsteps against the real-time dummy mixer.
 main.audio.set_physics_process(false)
 main.hud.cue_requested.disconnect(main.audio.notify)
 var initial := store.data.duplicate()
 check(Brisa.DISTRICT.encloses(Brisa.CORE),"district")
 check(Brisa.CORE.encloses(Rect2(-6,-6,138,30)),"D1 footprint")
 var session = main.session
 var player = main.player
 check(get_nodes_in_group("player").size() == 1 and not session.controlled, "startup")
 var model := &"nico" if "--nico" in OS.get_cmdline_user_args() else &"lu_arantes"
 if "--diego" in OS.get_cmdline_user_args():
  model = &"diego"
 check(player.visual.character_id == model and player.visual.skeleton != null, "protagonist")
 print("model=",model)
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
   await shopping(main)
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
   press(main,false,KEY_G)
   check(store.data == initial and store.writes.count("primary") == 1,"doors and focus never save")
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
   check(store.writes.count("primary") == 2 and Checkpoint.decode(store.data.primary).balance == 20,"saved before thanks")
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
 for segment in [[Vector3(1,1,9),Vector3(-1,1,9)],[Vector3(126,.25,9),Vector3(131,.25,9)],
  [Brisa.STREET_SPAWN,Brisa.HOME],[Brisa.MARKET,Vector3(58.5,0,-1)],
  [Vector3(63,1,17),Vector3(63,1,19)],[Brisa.PLAZA,Brisa.PLAZA+Vector3.RIGHT*3],
  [Brisa.SHOP_SPAWN,Brisa.MERCHANT],[Brisa.SHOP_SPAWN,Brisa.SHOP_SPAWN+Vector3.RIGHT*3.9],
  [Brisa.PLAZA,Brisa.NEIGHBOR],[Brisa.START,Brisa.ROOM],[Brisa.START,Brisa.START+Vector3.LEFT*4],
  [Brisa.BANK+Vector3.BACK*3,Brisa.CLERK],[Brisa.BANK+Vector3(3,0,3),Brisa.BANK+Vector3.RIGHT*3]]:
  var lift := Vector3.UP*.5
  check(not space.intersect_ray(PhysicsRayQueryParameters3D.create(segment[0]+lift,segment[1]+lift,1)).is_empty(),"boundary "+str(segment))
 player.position.y -= 15
 await physics_frame
 check(player.position.distance_to(Brisa.RETURN)<.1,"recovery")
 check(store.writes.count("primary") == 2,"no other autosaves")
 var district_trial = load("res://tests/mvp/district_route.gd").new(self,main)
 await district_trial.run()
 print("MVP OK")
 quit()
