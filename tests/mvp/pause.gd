extends "res://tests/mvp/selector.gd"

const Data = preload("res://tests/mvp/saves.gd")

func run() -> void:
 main = load("res://scenes/mvp/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 var store := Data.Store.new()
 var service := Data.service(store)
 await service.start(Data.Format.new_game(1,"nico","Álex"))
 main.migration.slots = service.slots
 main.enter_studio(service)
 for i in 12:
  await physics_frame
 press(KEY_ESCAPE)
 var ui = main.pause_menu
 var initial = service.current_game.auto
 await capture("studio","pause")
 press(KEY_DOWN)
 press(KEY_ENTER)
 var manual = service.current_game.manual
 if not manual or service.current_game.auto != initial:
  push_error("First manual")
 press(KEY_DOWN)
 press(KEY_ENTER)
 press(KEY_ENTER,true)
 await capture("overwrite","pause")
 press(KEY_ENTER)
 if service.current_game.manual != manual:
  push_error("Cancel overwrite")
 press(KEY_DOWN)
 press(KEY_ENTER)
 press(KEY_DOWN)
 press(KEY_ENTER)
 if service.current_game.manual == manual or service.current_game.auto != initial:
  push_error("Confirm overwrite")
 service.session.crossed(&"leave_home")
 service.session.crossed(&"market")
 service.session.accept()
 press(KEY_DOWN)
 press(KEY_ENTER)
 press(KEY_DOWN)
 press(KEY_ENTER)
 press(KEY_DOWN)
 press(KEY_DOWN)
 press(KEY_ENTER)
 if ui.page != ui.Page.EXIT or not service.session.has_package or not "misión activa" in ui.message.text:
  push_error("Active mission")
 await capture("exit","pause")
 press(KEY_ESCAPE)
 service.session.deliver()
 await main.autosave.save_result(service.session)
 var automatic = service.current_game.auto
 store.trace.clear()
 press(KEY_DOWN)
 press(KEY_DOWN)
 press(KEY_ENTER)
 press(KEY_DOWN)
 press(KEY_DOWN)
 press(KEY_ENTER)
 press(KEY_DOWN)
 press(KEY_ENTER)
 if not main.selector or store.trace.count("primary") != 1 or service.current_game.auto != automatic:
  push_error("Save and exit")
 var empty := Data.service(Data.Store.new())
 empty.slots._stores[1].stop = 1
 await empty.start(Data.Format.new_game(1,"diego","Sol"))
 main.enter_studio(empty)
 press(KEY_ESCAPE)
 press(KEY_DOWN)
 press(KEY_DOWN)
 press(KEY_ENTER)
 if not "perderás toda la sesión" in main.pause_menu.message.text or main.pause_menu.choice != 0:
  push_error("Missing checkpoint warning")
 press(KEY_DOWN)
 press(KEY_ENTER)
 if not main.selector:
  push_error("Discard session without checkpoint")
 main.free()
 print("Pause complete")
 quit()
