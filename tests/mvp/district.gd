extends "res://tests/mvp/selector.gd"

const Data = preload("res://tests/mvp/saves.gd")
const Routes = preload("res://scripts/mvp/brisa_routes.gd")

func run() -> void:
 var saves := Data.service(Data.Store.new())
 await saves.start(Data.Format.new_game(1,"nico","Álex"))
 var session := saves.session
 main = load("res://scenes/mvp/main.tscn").instantiate()
 root.add_child(main)
 main.enter_studio(saves)
 main.set_process(false)
 main.set_control(true)
 main.in_shop = true
 session.crossed(&"leave_home")
 session.crossed(&"market")
 for at in [Vector3(20,-20,4.25),Routes.POINTS[&"market_counter"]]:
  main.arrive(at,0)
  for i in 12:
   await physics_frame
  await capture("mercado" if at.z > 3 else "mostrador","district")
 main.in_shop = false
 preload("res://tests/mvp/list_mission.gd").after_boxes(session)
 session.inventory.receive("bread",1)
 session.inventory.receive("milk",1)
 session.accept_list()
 if not session.deliver_list():
  push_error("Could not complete the tutorial fixture")
  quit(1)
  return
 main.world.update_route(session.has_package,session.completed,session.tutorial_complete)
 main.inside = false
 main.set_control(true)
 var views := {
  "plaza": [Vector3(103,0,9),-PI/2],
  "jardines": [Vector3(215,0,21),-.12],
  "cruce": [Vector3(184,0,105),-PI/2],
  "pasarela": [Vector3(222,0,20),-PI/2],
  "buzon": [Routes.POINTS[&"pond_mailbox"]+Vector3(3,0,2.2),.98],
  "terrazas": [Vector3(63,0,158),.05],
  "muelles": [Vector3(233,0,168),0],
 }
 for id: StringName in Routes.CLOSURES:
  var ends: Array = Routes.CLOSURES[id]
  var at: Vector3 = ends[0]
  var direction: Vector3 = ends[1]-at
  views[String(id).to_lower()] = [at,atan2(-direction.x,-direction.z)]
 for phase in ["dia","noche"]:
  for view: String in views:
   session.minutes = 600 if phase == "dia" else 1380
   main.arrive(views[view][0],views[view][1])
   for i in 12:
    await physics_frame
   await capture(view+"-"+phase,"district")
 main.free()
 print("district complete")
 quit()
