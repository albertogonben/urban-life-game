extends "res://tests/mvp/selector.gd"

const Data = preload("res://tests/mvp/saves.gd")
const Brisa = preload("res://scripts/mvp/brisa.gd")

func check(ok: bool, message: String) -> void:
 if not ok:
  push_error("FAIL: "+message)
  quit(1)

func frames(count: int) -> void:
 for i in count:
  await physics_frame
 main.update_prompt()

func open_window() -> void:
 await frames(2)
 press(KEY_E)
 press(KEY_E)
 check(main.hud.dialog == main.Dialog.BANK_GREETING,"E only opens the greeting")
 press(KEY_ENTER,true)
 check(main.hud.dialog == main.Dialog.BANK_GREETING,"held Enter cannot skip the greeting")
 press(KEY_ENTER)
 check(main.hud.bank.visible and not main.player.is_physics_processing(),"Enter opens the panel and locks movement")

func run() -> void:
 var store := Data.Store.new()
 var saves := Data.service(store)
 await saves.start(Data.Format.new_game(1,"nico","Álex"))
 Data.deliver(saves)
 await saves.save_mission_result()
 main = load("res://scenes/mvp/main.tscn").instantiate()
 root.add_child(main)
 main.enter_studio(saves)
 main.set_process(false)
 main.inside = false
 main.set_control(true)
 var state := saves.session
 state.minutes = 23*60
 main.arrive(Brisa.BANK+Vector3.BACK*5,0)
 await frames(18)
 check(main.selected == null,"bank interaction stays out of reach from the street")
 main.arrive(Brisa.CLERK+Vector3(-.84,0,1.72),-.15)
 await frames(18)
 check(main.selected != null and main.selected.id == &"bank"
  and main.get_node("HUD/Prompt").text == "[E] Hablar","24-hour bank prompt")
 await capture("window","bank")
 var position: Vector3 = main.player.global_position
 var camera: Transform3D = main.player.rig.camera.global_transform
 var bank = main.hud.bank
 await open_window()
 press(KEY_ENTER)
 check("requieren dinero" in bank.detail.text and not bank.reviewing and state.balance == 20,
  "no mission, no loan")
 press(KEY_ESCAPE)
 check(state.begin_mission({}, {}, true),"authorised credit test mission")
 await open_window()
 press(KEY_ENTER)
 check(bank.reviewing and not bank.confirmed and "Devuelves  11" in bank.detail.text
  and "Deuda total tras el préstamo  11" in bank.detail.text,"terms and cancel by default")
 await capture("review","bank")
 press(KEY_ENTER)
 press(KEY_ENTER)
 press(KEY_RIGHT)
 press(KEY_ESCAPE)
 check(state.balance == 20 and state.credit.total == 0 and not bank.reviewing,"Enter on Cancel and Esc leave credit unchanged")
 press(KEY_ENTER)
 press(KEY_RIGHT)
 press(KEY_ENTER)
 press(KEY_ENTER,true)
 check(state.balance == 30 and state.credit.total == 11 and "Has recibido" in bank.receipt.text
  and saves.current_game.auto.balance == 20,"confirmed once, no saving during mission")
 check(main.player.global_position.is_equal_approx(position)
  and main.player.rig.camera.global_transform.is_equal_approx(camera),"camera and street position preserved")
 press(KEY_ESCAPE)
 state.finish_mission(Data.Format.Session.Outcome.FAILURE, -20)
 await main.autosave.save_result(state)
 await open_window()
 press(KEY_DOWN)
 press(KEY_ENTER)
 check(not bank.reviewing and "Saldo insuficiente" in bank.detail.text and state.credit.total == 11,
  "full repayment blocked with 10 in balance")
 state.balance += 1
 press(KEY_ENTER)
 press(KEY_ENTER)
 check(state.balance == 11 and state.credit.total == 11,"cancel repayment")
 press(KEY_ENTER)
 press(KEY_RIGHT)
 await capture("repay","bank")
 press(KEY_ENTER)
 press(KEY_ENTER,true)
 await main.autosave.save_result(state)
 check(state.balance == 0 and state.credit.total == 0 and "liquidado" in bank.receipt.text
  and saves.current_game.auto.balance == 0 and saves.current_game.auto.credit.loans.is_empty(),
  "one repayment and automatic outside mission")
 await capture("receipt","bank")
 press(KEY_ESCAPE)
 await frames(2)
 check(main.hud.dialog == main.Dialog.NONE and main.player.is_physics_processing()
  and main.selected != null and main.selected.id == &"bank","closing restores exterior controls")
 await calendar(state)
 main.free()
 print("bank complete")
 quit()

func calendar(state: Data.Format.Session) -> void:
 const Session = Data.Format.Session
 state.minutes = Session.MINUTES
 state.accept_box()
 state.collect_box()
 state.deliver_box()
 state.accept_list()
 state.request_credit()
 state.buy_item("bread")
 state.buy_item("milk")
 state.deliver_list()
 state.advance_time((144*60-1)*Session.ACTIVE_SECONDS_PER_MINUTE + 2.3)
 await open_window()
 var before := state.clock_minute()
 await frames(20)
 check(state.clock_minute() == before and not main.hud.notice.visible,"bank panel freezes the calendar")
 press(KEY_ESCAPE)
 await frames(18)
 check(main.hud.notice.visible and "Préstamo más antiguo #2" in main.hud.notice.text
  and "Cobro en 24 h 00 min" in main.hud.notice.text and "puedes perder XP" in main.hud.notice.text,
  "late reminder shows the debt, remaining time and risk")
 await capture("calendar","bank")
 state.begin_mission()
 state.advance_time(24*60*Session.ACTIVE_SECONDS_PER_MINUTE)
 await frames(2)
 check("aplazado hasta que termine el encargo" in main.hud.notice.text,"show the deferred charge")
 state.finish_mission(Session.Outcome.FAILURE)
 main.hud.rewarded(main.autosave.status,true)
 await frames(2)
 check("Cajas de vuelta completada" in main.hud.notice.text and "Cobro automático de 11" in main.hud.notice.text,
  "bank activity and ordinary mission notice share one card")
