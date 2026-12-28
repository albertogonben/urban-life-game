extends "res://tests/mvp/mail_route.gd"

const UrgentTrial = preload("res://tests/mvp/urgent.gd")

func run() -> void:
 var saves := Data.service(Data.Store.new())
 await saves.start(Data.Format.new_game(1,"nico","Álex"))
 var session := saves.session
 MailTrial.after_tutorial(session)
 session.mail_wait = 50.0
 session.inventory.receive("water",session.capacity)
 var points := session.Urgent.POINTS
 UrgentTrial.set_offer(session,points)
 main = load("res://scenes/mvp/main.tscn").instantiate()
 root.add_child(main)
 main.enter_studio(saves)
 main.set_process(false)
 main.inside = false
 main.set_control(true)
 var loading: Vector3 = Routes.POINTS[&"loading_yard"]
 session.minutes = 1380
 await aim(loading,-2.40)
 press(KEY_E)
 expect(main.hud.speech.text.begins_with("Próximo reparto en "),"mail wait at courier")
 press(KEY_RIGHT)
 expect(main.hud.dialog == main.Dialog.URGENT_OFFER and main.hud.speech.text.contains("Huecos libres: 0"),"urgent offer during mail wait")
 await capture("oferta-llena","urgent")
 press(KEY_ENTER)
 expect(session.urgent_total == 4 and main.world.urgent_bags.all(func(bag): return bag.mesh.visible),"four bags spawn")
 var home: Vector3 = Routes.POINTS[&"arcade_collection"]
 await aim(home,0.0)
 expect(main.selected and main.selected.id == &"arcade_collection","arcade bag reachable")
 press(KEY_E)
 expect(main.selected.mesh.visible and main.hud.notice_text.begins_with("Mochila llena"),"full pickup keeps bag")
 await capture("mochila-llena","urgent")
 press(KEY_I)
 var before: float = session.urgent_remaining
 for frame in 15:
  await physics_frame
 expect(session.urgent_remaining == before,"inventory pauses active deadline")
 press(KEY_ESCAPE)
 var reversed := points.duplicate()
 reversed.reverse()
 for id: StringName in reversed:
  session.inventory.remove(session.inventory.units().front().id,"consume")
  await aim(Routes.POINTS[id],-PI/2 if id == &"terrace_collection" else 0.0)
  expect(main.selected and main.selected.id == id,"reachable bag at "+id)
  press(KEY_E)
  press(KEY_E)
  expect(id not in session.urgent_pending and main.destination().id != id,"collected point removed")
 await physics_frame
 await physics_frame
 expect(main.destination().id == &"courier" and main.hud.objective.text.contains("Bolsas 4/4"),"return guide after last bag")
 await aim(loading,-2.40)
 expect(main.get_node("HUD/Prompt").text == "[E] Entregar bolsas","courier return prompt")
 press(KEY_E)
 expect(session.urgent_wait == 120.0 and main.world.urgent_bags.all(func(bag): return not bag.mesh.visible),"successful return and cleanup")
 await capture("entrega","urgent")
 await aim(loading,-2.40)
 press(KEY_E)
 press(KEY_RIGHT)
 expect(main.hud.speech.text == "Próxima recogida en 2:00","120-second wait at courier")
 var wait: float = session.urgent_wait
 for frame in 15:
  await physics_frame
 expect(session.urgent_wait == wait,"wait pauses in offer")
 await capture("espera","urgent")
 press(KEY_ESCAPE)
 session.advance_time(wait)
 UrgentTrial.set_offer(session,points.slice(0,2))
 await aim(loading,-2.40)
 press(KEY_E)
 press(KEY_RIGHT)
 press(KEY_ENTER)
 session.urgent_remaining = .01
 await physics_frame
 await physics_frame
 expect(not session.mission_active and session.urgent_wait > 119.9 and main.world.urgent_bags.all(func(bag): return not bag.mesh.visible),"expiry cleans up scene")
 await capture("caducidad","urgent")
 main.free()
 print("urgent_route complete")
 quit()
