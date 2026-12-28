extends RefCounted

const Routes = preload("res://scripts/mvp/brisa_routes.gd")
const Brisa = preload("res://scripts/mvp/brisa.gd")
const Urgent = preload("res://scripts/mvp/session/urgent.gd")
const Points = Routes.POINTS
const MARKET_TURN := Vector3(64,0,2.5)
const PROMENADE := Vector3(64,0,9)
const LOADING_EXIT := Vector3(94.5,0,9)
const ARCADES := Vector3(94.5,0,156)
const ARCADE_TURN := Vector3(65,0,145)
const WEST_CROSSING := Vector3(94.5,0,140)
const CENTRAL_CROSSING := Vector3(152,0,140)
const EAST_CROSSING := Vector3(192,0,135)
const DOCK_CROSSING := Vector3(192,0,167)
const WAREHOUSE_TURN := Vector3(233,0,167)
const WEST_APPROACH := [ARCADES,Vector3(82,0,155),ARCADE_TURN]
const EAST_APPROACH := [LOADING_EXIT,Vector3(105,0,9),Vector3(108,0,6.35),Vector3(115,0,6.35),
 Vector3(119,0,9),Vector3(161,0,9),Vector3(161,0,34),Vector3(192,0,34)]

func urgent_paths() -> Array[Array]:
 var loading := &"loading_yard"
 var arcade := &"arcade_collection"
 var terrace := &"terrace_collection"
 var boulevard := &"boulevard_collection"
 var warehouse := &"warehouse_collection"
 var west_back := WEST_APPROACH.duplicate()
 west_back.reverse()
 var east_from_terraces := west_back + [WEST_CROSSING,CENTRAL_CROSSING,EAST_CROSSING]
 var docks := [DOCK_CROSSING,WAREHOUSE_TURN,warehouse]
 return [
  [loading,LOADING_EXIT] + WEST_APPROACH + [arcade],
  [loading,LOADING_EXIT] + WEST_APPROACH + [terrace],
  [loading] + EAST_APPROACH + [EAST_CROSSING,boulevard],
  [loading] + EAST_APPROACH + docks,
  [arcade,ARCADE_TURN,terrace],
  [arcade] + east_from_terraces + [boulevard],
  [arcade] + east_from_terraces + docks,
  [terrace] + east_from_terraces + [boulevard],
  [terrace] + east_from_terraces + docks,
  [boulevard,EAST_CROSSING] + docks,
 ]

func urgent_routes() -> void:
 for running in [false,true]:
  player.test_running = running
  for path: Array in urgent_paths():
   await place(point(path.front()))
   metres = 0.0
   ticks = 0
   for stop in path.slice(1):
    await walk(point(stop))
   if not running:
    var reference := Urgent.leg(Urgent.POINTS.find(path.front())+1,Urgent.POINTS.find(path.back())+1)
    check(absf(reference-metres) < .15,"urgent measured leg %s -> %s" % [path.front(),path.back()])
   print("MIS-005 %s %s -> %s: %.2f m %.2f s" % ["run" if running else "walk",
    path.front(),path.back(),metres,ticks/60.0])

# A new leg starts at the destination of a door transition. Intermediate vectors
# define the line actually walked, including bends around street furniture.
const WALKS := {
 "MIS-001": [
  [&"studio_start",&"studio_exit"],
  [&"home_promenade",&"market_entrance"],
  [Brisa.SHOP_SPAWN,&"market_counter",&"market_exit"],
  [&"market_promenade",MARKET_TURN,PROMENADE,&"plaza_neighbor"],
 ],
 "MIS-002": [
  [&"market_counter",&"market_exit"],
  [&"market_promenade",MARKET_TURN,PROMENADE,&"loading_yard",PROMENADE,MARKET_TURN,&"market_promenade",&"market_entrance"],
  [Brisa.SHOP_SPAWN,&"market_counter"],
 ],
 "MIS-003": [
  [&"plaza_neighbor",Vector3(82.5,0,9),Vector3(82.5,0,2.5),&"bank_window",&"market_promenade",&"market_entrance"],
  [Brisa.SHOP_SPAWN,&"market_counter",&"market_exit"],
  [&"market_promenade",MARKET_TURN,PROMENADE,&"plaza_neighbor"],
 ],
 "MIS-004": [
  [&"loading_yard",LOADING_EXIT,Vector3(105,0,9),Vector3(108,0,6.35),Vector3(115,0,6.35),
   Vector3(119,0,9),Vector3(161,0,9),Vector3(161,0,34),Vector3(192,0,34),
   Vector3(208,0,23),Vector3(220,0,20),&"pond_mailbox"],
 ],
 "MIS-005": [
  [&"loading_yard",LOADING_EXIT,ARCADES,Vector3(82,0,155),Vector3(65,0,145),
   &"arcade_collection",Vector3(65,0,145),&"terrace_collection",Vector3(65,0,145),
   Vector3(82,0,155),ARCADES,Vector3(94.5,0,140),Vector3(152,0,140),
   Vector3(192,0,135),&"boulevard_collection",Vector3(192,0,135),
   Vector3(152,0,140),Vector3(94.5,0,140),LOADING_EXIT,&"loading_yard"],
 ],
 "MIS-006": [
  [&"plaza_neighbor",PROMENADE,MARKET_TURN,&"market_promenade",&"market_entrance"],
  [Brisa.SHOP_SPAWN,&"market_counter",&"market_exit"],
  [&"market_promenade",MARKET_TURN,PROMENADE,&"plaza_neighbor"],
 ],
}

var tree: SceneTree
var main: Node3D
var player: CharacterBody3D
var metres := 0.0
var ticks := 0

func _init(trial: SceneTree, game: Node3D) -> void:
 tree = trial
 main = game
 player = game.player

func check(ok: bool, message: String) -> void:
 if not ok:
  tree.check(false,message)

func walk(at: Vector3) -> void:
 var previous := player.position
 var start := previous
 var speed: float = player.RUN_SPEED if player.test_running else player.WALK_SPEED
 for i in ceili((at.distance_to(start)/speed+2)*60):
  var distance := at-player.position
  distance.y = 0
  if distance.length() < .08:
   return
  var direction := distance.normalized().rotated(Vector3.UP,-player.rig.rotation.y)
  player.test_direction = Vector2(direction.x,direction.z)
  await tree.physics_frame
  var displacement := player.position-previous
  metres += Vector2(displacement.x,displacement.z).length()
  ticks += 1
  previous = player.position
  if absf(previous.y-at.y) > .06 or not player.is_on_floor():
   check(false,"floor from %s to %s at %s" % [start,at,previous])
   return
 check(false,"blocked from %s to %s at %s" % [start,at,player.position])

func place(at: Vector3, yaw := 0.0) -> void:
 player.test_direction = Vector2.ZERO
 player.velocity = Vector3.ZERO
 main.inside = at.y < 0
 main.in_shop = main.inside and at.x > 10
 main.arrive(at,yaw)
 for i in 12:
  await tree.physics_frame

func point(p: Variant) -> Vector3:
 return Points[p] if p is StringName else p

func measure(id: String, running: bool) -> void:
 player.test_running = running
 var distances := PackedStringArray()
 var times := PackedStringArray()
 for leg: Array in WALKS[id]:
  await place(point(leg[0]))
  metres = 0.0
  ticks = 0
  for index in range(1,leg.size()):
   await walk(point(leg[index]))
   if leg[index] is StringName:
    if leg[index] == &"pond_mailbox" and id == "MIS-004" and not running:
     check(absf(main.Session.MAIL_METRES[&"pond_mailbox"]-metres) < .15,"mail reference metres for pond")
    distances.append("%s=%.2f" % [leg[index],metres])
    times.append("%.2f" % (ticks/60.0))
    metres = 0.0
    ticks = 0
 print("%s %s metres=%s seconds=%s" % [id,"run" if running else "walk",",".join(distances),",".join(times)])

func barrier(at: Vector3, direction: Vector3) -> void:
 player.test_direction = Vector2(direction.x,direction.z)
 for i in 132:
  await tree.physics_frame
 player.test_direction = Vector2.ZERO
 check((at-player.position).dot(direction) >= .15 and player.is_on_floor(),
  "stopped inside %s at %s" % [at,player.position])

func tutorial_gates() -> void:
 await place(Vector3(126,0,9))
 await barrier(Brisa.Extension.EAST_GATE,Vector3.RIGHT)
 await place(Vector3(94.5,0,17))
 await barrier(Brisa.Extension.SOUTH_GATE,Vector3.BACK)
 check(main.session.time_label()=="10:00" and main.session.unlocked_repeatables.is_empty(),"tutorial lock")

func mail_routes() -> void:
 var to_olmos: Array = WALKS["MIS-004"][0].slice(0,9)
 to_olmos.append(&"olmos_mailbox")
 var routes := {
  &"neighbor":[&"loading_yard",LOADING_EXIT,&"plaza_neighbor"],
  &"bank":[&"loading_yard",Vector3(82.5,0,9),Vector3(82.5,0,2.5),&"bank_window"],
  &"olmos_mailbox":to_olmos,
 }
 player.test_running = false
 var calibrated := true
 for id: StringName in routes:
  var leg: Array = routes[id]
  await place(point(leg[0]))
  metres = 0.0
  ticks = 0
  for index in range(1,leg.size()):
   await walk(point(leg[index]))
  print("MIS-004 walk %s=%.2f m %.2f s" % [id,metres,ticks/60.0])
  calibrated = calibrated and absf(main.Session.MAIL_METRES[id]-metres) < .15
 check(calibrated,"mail reference metres")

func perimeter() -> void:
 for running in [false,true]:
  player.test_running = running
  for id: StringName in Routes.CLOSURES:
   var stops: Array = Routes.CLOSURES[id]
   var direction: Vector3 = (stops[1]-stops[0]).normalized()
   await place(stops[1]-direction*1.6)
   await barrier(stops[1],direction)
   await walk(stops[0])
   await walk(stops[2])
   await walk(stops[0])
  for corner in [Vector3(-12,0,-50),Vector3(288,0,-50),Vector3(288,0,250),Vector3(-12,0,250)]:
   var outward := Vector3(signf(corner.x-138),0,signf(corner.z-100))
   await place(corner-outward*2)
   await barrier(corner,outward.normalized())
   check(Brisa.DISTRICT.has_point(Vector2(player.position.x,player.position.z)),"corner inside")
  for edge: Vector3 in [Vector3(70,0,-50),Vector3(288,0,61),Vector3(85,0,250),Vector3(-12,0,132)]:
   var outward := (edge-Vector3(138,0,100)).sign()
   if edge.x == -12 or edge.x == 288:
    outward.z = 0
   else:
    outward.x = 0
   await place(edge-outward*1.6)
   await barrier(edge,outward)
 print("District perimeter and four returns OK")

func population() -> void:
 var world: Brisa = main.world
 check(world.residents.size() == 15,"default population")
 var services := []
 for target in world.targets:
  if target.body and target.id in [&"neighbor",&"courier",&"merchant",&"bank"]:
   services.append(target.id)
 check(services.size() == 4,"four services")
 # Test the union of all three layouts on every measured route.
 world.populate(20)
 await tree.physics_frame
 check(world.residents.size() == 20,"maximum population")
 var space := world.get_world_3d().direct_space_state
 var query := PhysicsShapeQueryParameters3D.new()
 query.collision_mask = 1
 for body in world.residents:
  var collider := body.get_child(0) as CollisionShape3D
  query.shape = collider.shape
  query.transform = collider.global_transform.translated(Vector3.UP*.04)
  query.exclude = [body.get_rid()]
  check(space.intersect_shape(query).is_empty(),"resident clearance "+body.name)
  for target in world.targets:
   check(target.body != body and body.position.distance_to(target.point-Vector3.UP) > 1.2,"target clearance "+body.name)
  var animator := body.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
  check(animator.is_playing() and not main.Session.MAIL_METRES.has(body.name),"idle outside MIS-004 "+body.name)
 await place(Vector3(61,0,155.2))
 check(not main.selected and not main.hud.marker.visible,"no interaction in terrace group")
 print("Population OK: 15 default, 20 clear, four services, no decorative mail or interaction")

func run() -> void:
 await population()
 await tutorial_gates()
 for id in ["MIS-001","MIS-002","MIS-003"]:
  for running in [false,true]:
   await measure(id,running)
 check(main.session.accept_box() and main.session.collect_box() and main.session.deliver_box(),"box setup")
 await tutorial_gates()
 check(main.session.accept_list(),"list setup")
 main.session.inventory.receive("bread",1)
 main.session.inventory.receive("milk",1)
 main.session._update_list_purchase()
 await tutorial_gates()
 await place(Points[&"plaza_neighbor"],-.45)
 check(main.selected and main.selected.id == &"neighbor","list delivery attainable")
 tree.press(main)
 await tree.physics_frame
 check(main.session.tutorial_complete and main.session.unlocked_repeatables.size() == 3
  and main.session.time_label() == "10:00","MIS-003 releases the two passages at 10:00")
 for running in [false,true]:
  main.session.minutes = 1380 if running else 600
  for id in ["MIS-004","MIS-005","MIS-006"]:
   if id == "MIS-006":
    main.session.minutes = 600
   await measure(id,running)
 await mail_routes()
 await urgent_routes()
 await place(Points[&"olmos_mailbox"])
 await walk(Vector3(192,0,34))
 await walk(Vector3(192,0,167))
 await walk(Vector3(233,0,167))
 await walk(Points[&"warehouse_collection"])
 await walk(Vector3(229,0,167))
 await walk(Vector3(229,0,211))
 await walk(Vector3(152,0,211))
 await walk(Vector3(152,0,246))
 await perimeter()
 check(not main.session.mission_active and main.destination() == null,"no repeatable mission on arrival")
