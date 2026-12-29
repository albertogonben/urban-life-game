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
 root.grab_focus()
 for i in 12:
  await RenderingServer.frame_post_draw
 click_center()
 for i in 6:
  await RenderingServer.frame_post_draw
 if not main.session.controlled or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
  push_error("Native pointer capture: focus=%s, mode=%d, control=%s" % [root.has_focus(),Input.mouse_mode,main.session.controlled])
 Input.action_press("move_forward")
 await physics_frame
 press(KEY_ESCAPE)
 var ui = main.pause_menu
 var initial = service.current_game.auto
 await capture("studio","pause")
 var position = main.player.position
 var minutes = main.session.minutes
 var clock = main.session._clock_seconds
 press(KEY_UP)
 press(KEY_ENTER)
 if not main.settings.visible or ui.visible:
  push_error("Settings from pause")
 press(KEY_UP)
 press(KEY_ENTER)
 await capture("settings-fullscreen","pause",true)
 if not main.settings.fullscreen or DisplayServer.window_get_size() != DisplayServer.screen_get_size():
  push_error("Native fullscreen from pause")
 press(KEY_ENTER)
 await capture("settings","pause")
 if main.settings.fullscreen or root.mode != Window.MODE_WINDOWED or main.player.position != position \
  or main.session.minutes != minutes or main.session._clock_seconds != clock or Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
  push_error("Native fullscreen toggle must preserve pause")
 press(KEY_ESCAPE)
 if main.settings.visible or not ui.visible or ui.choice != 4:
  push_error("Restore settings focus in pause")
 press(KEY_UP)
 press(KEY_ENTER)
 var reference = main.reference
 await capture("controls","pause")
 press(KEY_PAGEDOWN)
 await capture("controls-scroll","pause")
 if not reference.visible or ui.visible or reference.heading.text != "Ayuda y controles" \
  or reference.scroll.scroll_vertical == 0 or Input.mouse_mode != Input.MOUSE_MODE_VISIBLE \
  or main.session.controlled or main.player.position != position or main.session._clock_seconds != clock:
  push_error("Controls must remain in pause with a free pointer and frozen state")
 press(KEY_ESCAPE)
 if reference.visible or not ui.visible or ui.choice != 3:
  push_error("Restore controls focus in pause")
 press(KEY_DOWN)
 press(KEY_DOWN)
 click_center()
 for i in 12:
  await RenderingServer.frame_post_draw
 if not main.session.controlled or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED \
  or main.player.position.distance_to(position) > .001 or Input.is_action_pressed("move_forward"):
  push_error("Pointer recovery after native fullscreen: focus=%s, mode=%d, control=%s, moved=%s" %
   [root.has_focus(),Input.mouse_mode,main.session.controlled,main.player.position-position])
 press(KEY_ESCAPE)
 ui = main.pause_menu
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

func click_center() -> void:
 var event := InputEventMouseButton.new()
 event.position = Vector2(640,350)
 event.button_index = MOUSE_BUTTON_LEFT
 event.pressed = true
 root.push_input(event)
 event.pressed = false
 root.push_input(event)
