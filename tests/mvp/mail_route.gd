extends "res://tests/mvp/selector.gd"

const Data = preload("res://tests/mvp/saves.gd")
const MailTrial = preload("res://tests/mvp/mail.gd")
const Routes = preload("res://scripts/mvp/brisa_routes.gd")

func aim(at: Vector3, yaw: float) -> void:
 main.arrive(at,yaw)
 for i in 12:
  await physics_frame

func expect(condition: bool, message: String) -> void:
 if not condition:
  push_error(message)
  quit(1)

func run() -> void:
 var saves := Data.service(Data.Store.new())
 await saves.start(Data.Format.new_game(1,"nico","Álex"))
 var session := saves.session
 MailTrial.after_tutorial(session)
 main = load("res://scenes/mvp/main.tscn").instantiate()
 root.add_child(main)
 main.enter_studio(saves)
 main.set_process(false)
 main.inside = false
 main.set_control(true)
 var loading: Vector3 = Routes.POINTS[&"loading_yard"]
 for phase: String in ["dia","noche"]:
  var day := phase == "dia"
  var id := &"neighbor" if day else &"pond_mailbox"
  session.minutes = 600 if day else 1380
  session.mail_offer = id
  await aim(loading,-2.40)
  expect(main.selected and main.selected.id == &"courier","courier reachable")
  press(KEY_E)
  expect(main.hud.dialog == main.Dialog.MAIL_OFFER and main.hud.speech.text.contains(
   "Recompensa: %d urbanitos" % (8 if day else 20)),"offered pay "+phase)
  await capture("oferta-"+phase,"mail")
  press(KEY_ESCAPE)
  await aim(loading,-2.40)
  press(KEY_E)
  expect(main.hud.dialog == main.Dialog.MAIL_OFFER and session.mail_offer == id,"offer survives closing")
  press(KEY_ENTER)
  expect(session.mail_destination == id and session.free_slots == 9,"envelope accepted "+phase)
  var wrong: Vector3 = Routes.POINTS[&"olmos_mailbox"]
  await aim(wrong,0)
  expect(not main.selected and main.destination().id == id,"wrong mailbox has no interaction")
  press(KEY_E)
  var at: Vector3 = Routes.POINTS[&"plaza_neighbor" if day else &"pond_mailbox"]
  await aim(at,-.45 if day else 0.0)
  expect(main.selected and main.selected.id == id,"recipient reachable "+phase)
  expect(main.get_node("HUD/Prompt").text == ("[E] Entregar" if day else "[E] Depositar"),"delivery prompt "+phase)
  await capture("destino-"+phase,"mail")
  press(KEY_E)
  press(KEY_E)
  expect(session.balance == (8 if day else 28) and session.xp == (50 if day else 55)
   and session.free_slots == 10 and session.mail_deliveries == (1 if day else 2),"deliver exactly once "+phase)
  await capture("entrega-"+phase,"mail")
  await aim(loading,-2.40)
  press(KEY_E)
  expect(main.hud.speech.text.begins_with("Próximo reparto en "), "cooldown dialogue")
  var left := session.mail_wait
  for i in 30:
   await physics_frame
  expect(session.mail_wait == left,"dialogue pauses wait")
  if not day:
   await capture("espera","mail")
  press(KEY_ESCAPE)
  session.advance_time(left)
 main.free()
 print("mail_route complete")
 quit()
