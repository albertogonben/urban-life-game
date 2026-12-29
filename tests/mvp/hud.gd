extends "res://tests/mvp/mail_route.gd"

const UrgentTrial = preload("res://tests/mvp/urgent.gd")

func check_health(shown: bool, context: String) -> void:
 var hud = main.hud
 expect(hud.health.is_visible_in_tree() == shown and hud.phone_hint.is_visible_in_tree() == shown,context)

func run() -> void:
 var saves := Data.service(Data.Store.new())
 await saves.start(Data.Format.new_game(1,"nico","Nico"))
 var session := saves.session
 main = load("res://scenes/mvp/main.tscn").instantiate()
 root.add_child(main)
 await physics_frame
 check_health(false,"main menu")
 main.enter_studio(saves)
 main.set_process(false)
 main.set_control(true)
 await physics_frame
 await physics_frame
 check_health(true,"studio")

 main.cross_door(&"leave_home")
 await physics_frame
 await physics_frame
 check_health(false,"door fade")
 expect(main.get_node("HUD/Fade").color.a > 0.0,"door fade active")
 while main.switching:
  await physics_frame
 await physics_frame
 await physics_frame
 check_health(true,"after door fade")

 MailTrial.after_tutorial(session)
 main.world.update_route(session.has_package,session.completed,session.tutorial_complete)
 session.inventory.receive("water",session.free_slots)
 UrgentTrial.set_offer(session,session.Urgent.POINTS)
 expect(session.accept_urgent(),"four-stop objective")
 var hud = main.hud
 await aim(main.Brisa.PLAZA+Vector3(-7,0,1.3),-PI/2)
 for phase: String in ["dia","noche"]:
  session.minutes = 600 if phase == "dia" else 1380
  for i in 2:
   await physics_frame
  hud.urgent_pickup_notice(false)
  await physics_frame
  await physics_frame
  check_health(true,phase)
  expect(hud.health.text == "Salud 100 %" and hud.health.position.y == hud.phone_hint.position.y
   and hud.health.position.x > hud.phone_hint.get_rect().end.x,"health next to phone")
  expect(hud.objective.visible and hud.objective.text.contains("Bolsas 0/4")
   and hud.notice.visible and hud.notice.text.begins_with("Mochila llena")
   and not hud.objective.get_rect().intersects(hud.notice.get_rect()),"objective and notice")
  expect(main.world.lamps[0].visible == (phase == "noche"),"day and night lighting")
  await capture(phase,"hud")

 main.open_phone()
 check_health(false,"phone")
 press(KEY_ENTER)
 expect(hud.phone.detail.text.contains("Salud   100 %"),"agrees with profile")
 main.close_phone()
 main.set_control(true)
 await physics_frame
 await physics_frame
 check_health(true,"after phone")
 main.open_map()
 check_health(false,"map")
 main.close_map()
 main.set_control(true)
 main.open_inventory()
 await physics_frame
 await physics_frame
 check_health(false,"inventory")
 hud.show_dialog(hud.Dialog.NONE)
 main.set_control(true)
 main.open_pause()
 check_health(false,"pause menu")
 main.resume_pause()
 main.set_control(true)
 await physics_frame
 await physics_frame
 check_health(true,"after pause")

 # Clean view of the plaza for the static web artwork.
 session.minutes = 600
 await physics_frame
 await physics_frame
 main.set_physics_process(false)
 hud.hide()
 main.player.hide()
 var camera := Camera3D.new()
 main.add_child(camera)
 camera.position = main.Brisa.PLAZA+Vector3(-12,4.0,2.4)
 camera.look_at(main.Brisa.PLAZA+Vector3(2,1.3,-.6))
 camera.fov = 61
 camera.make_current()
 await capture("plaza","hud")
 await process_frame
 main.free()
 await process_frame
 print("hud complete")
 quit()
