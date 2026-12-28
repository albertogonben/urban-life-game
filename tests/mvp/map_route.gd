extends "res://tests/mvp/mail_route.gd"

const WeeklyTrial = preload("res://tests/mvp/weekly.gd")
const UrgentTrial = preload("res://tests/mvp/urgent.gd")
const Brisa = preload("res://scripts/mvp/brisa.gd")

func mapped(id: StringName, approach := &"") -> void:
 await physics_frame
 await physics_frame
 var navigation = main.navigation
 var target: Brisa.Target = main.destination()
 expect(target != null and target.id == id and navigation.objective == id,"shared target "+id)
 var interior := id in [&"leave_home",&"leave_market",&"merchant"]
 expect(navigation.markers[id] == navigation.map_position(target.point,interior,interior and id != &"leave_home"),
  "marker at the world target "+id)
 expect(navigation.path.size() >= 2,"walkable route to "+id)
 if approach != &"":
  expect(navigation.path[-1] == navigation.project(Routes.POINTS[approach]),"path reaches the approach "+id)
 print("map objective ",id," via ",navigation.path.size()," points")

func locate(at: Vector3, interior := false, shop := false) -> void:
 main.inside = interior
 main.in_shop = shop
 await aim(at,0.0)

func run() -> void:
 var saves := Data.service(Data.Store.new())
 await saves.start(Data.Format.new_game(1,"nico","Álex"))
 var session := saves.session
 main = load("res://scenes/mvp/main.tscn").instantiate()
 root.add_child(main)
 main.enter_studio(saves)
 main.set_process(false)
 main.set_control(true)
 var map = main.hud.district_map
 var navigation = main.navigation
 await mapped(&"leave_home")
 await capture("estudio-dia","map")
 press(KEY_M)
 expect(map.visible and map.view.selected == &"leave_home" and map.places.has_focus(),"focus active objective")
 expect(not session.controlled and not main.player.rig.is_physics_processing(),"map pauses player and camera")
 press(KEY_DOWN)
 press(KEY_ENTER)
 expect(map.view.selected == &"market" and navigation.waypoint == &"" and not map.mark.visible,"tutorial route cannot be replaced")
 press(KEY_KP_ADD)
 var center: Vector2 = map.view.center
 press(KEY_D)
 expect(map.view.zoom > 1 and map.view.center != center,"keyboard zoom and pan")
 press(KEY_0)
 expect(map.view.zoom == 1 and map.view.center == map.View.DISTRICT_CENTER,"reset view")
 press(KEY_ESCAPE)
 main.set_control(true)
 await locate(Brisa.STREET_SPAWN)
 await mapped(&"market",&"market_entrance")
 await locate(Brisa.SHOP_SPAWN,true,true)
 await mapped(&"merchant")
 session.step = session.Step.DELIVERY
 await mapped(&"leave_market")
 await locate(Brisa.MARKET)
 await mapped(&"neighbor",&"plaza_neighbor")
 session.step = session.Step.EXIT
 MailTrial.ListTrial.after_boxes(session)
 session.balance = 0
 expect(session.accept_list(),"accept tutorial shopping")
 session.advance_time(5)
 await mapped(&"bank",&"bank_window")
 expect(session.request_credit(),"finance tutorial shopping")
 await mapped(&"market",&"market_entrance")
 await locate(Brisa.SHOP_SPAWN,true,true)
 await mapped(&"merchant")
 expect(session.buy_item("bread") and session.buy_item("milk"),"complete tutorial shopping")
 await mapped(&"leave_market")
 await locate(Brisa.MARKET)
 await mapped(&"neighbor",&"plaza_neighbor")
 expect(session.deliver_list(),"finish tutorial shopping")
 main.world.update_route(false,true,true)
 await physics_frame
 await locate(Routes.POINTS[&"loading_yard"])
 press(KEY_M)
 expect(map.view.selected == &"market" and map.mark.visible,"initial place in free exploration")
 press(KEY_DOWN)
 press(KEY_DOWN)
 press(KEY_ENTER)
 expect(navigation.waypoint == &"home","free destination selected")
 press(KEY_ENTER)
 expect(navigation.waypoint == &"","free destination removed")
 press(KEY_ENTER)
 press(KEY_ESCAPE)
 main.set_control(true)
 await physics_frame
 expect(navigation.active_destination() == &"home" and not navigation.path.is_empty(),"waypoint shared by both views")
 await capture("libre-dia","map")
 press(KEY_M)
 expect(map.view.selected == &"home","reopening focuses the free destination")
 press(KEY_ESCAPE)
 main.set_control(true)

 session.minutes = 1380
 for id: StringName in session.MAIL_METRES:
  session.mail_destination = id
  await mapped(id,navigation.APPROACHES.get(id,id))
  expect(navigation.active_destination() == id,"mail takes priority over waypoint")
  if id == &"pond_mailbox":
   expect(Vector2(220,20) in navigation.path,"pond route follows the boardwalk")
   await capture("minimapa-noche","map")
   press(KEY_M)
   expect(map.view.selected == id and not map.mark.visible,"mail destination focused")
   await capture("correo-noche","map")
   press(KEY_ESCAPE)
   main.set_control(true)
 session.mail_destination = &""
 session.box_step = session.BoxStep.COLLECT
 await mapped(&"box",&"loading_yard")
 session.box_step = session.BoxStep.RETURN
 await mapped(&"box_drop",&"market_returns")
 session.minutes = 600
 await mapped(&"market",&"market_entrance")
 session.box_step = session.BoxStep.INACTIVE

 var points: Array = session.Urgent.POINTS.duplicate()
 UrgentTrial.set_offer(session,points)
 expect(session.accept_urgent(),"accept collection contract")
 main.world.update_urgent_bags(session.urgent_pending)
 await physics_frame
 expect(navigation.stops == points,"all pending stops shown")
 for id: StringName in points:
  session.urgent_pending.assign([id])
  await mapped(id,id)
 session.urgent_pending.assign(points)
 await physics_frame
 await physics_frame
 await capture("minimapa-recogidas","map")
 press(KEY_M)
 await capture("recogidas-dia","map")
 press(KEY_ESCAPE)
 main.set_control(true)
 for id: StringName in points:
  await locate(Routes.POINTS[id])
  await mapped(id,id)
  expect(session.collect_urgent(id),"collect at "+id)
  main.world.update_urgent_bags(session.urgent_pending)
  await physics_frame
  await physics_frame
  expect(id not in navigation.stops and navigation.objective != id,"removed pickup marker "+id)
 await mapped(&"courier",&"loading_yard")
 expect(session.deliver_urgent(),"complete urgent return")
 expect(session.inventory.receive("apple",1) and session.inventory.receive("bread",1),"weekly supplies")
 session.balance = 3
 session.weekly_offer = WeeklyTrial.Partial.duplicate()
 expect(session.accept_weekly(),"accept weekly order")
 await locate(Routes.POINTS[&"plaza_neighbor"])
 await mapped(&"bank",&"bank_window")
 var time: float = session.weekly_remaining
 press(KEY_M)
 for frame in 15:
  await physics_frame
 expect(session.weekly_remaining == time,"map pauses the deadline")
 press(KEY_ESCAPE)
 main.set_control(true)
 session.balance = 4
 await mapped(&"market",&"market_entrance")
 await locate(Brisa.SHOP_SPAWN,true,true)
 await mapped(&"merchant")
 expect(session.buy_item("apple",2),"complete weekly shopping")
 await mapped(&"leave_market")
 await locate(Brisa.MARKET)
 await mapped(&"neighbor",&"plaza_neighbor")
 expect(session.deliver_weekly(),"finish weekly delivery")
 await physics_frame
 await physics_frame
 expect(navigation.active_destination() == &"home" and navigation.objective == &"","free route resumes")
 main.free()
 print("map_route complete")
 quit()
