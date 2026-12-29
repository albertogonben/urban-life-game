extends "res://tests/mvp/selector.gd"

const Data = preload("res://tests/mvp/saves.gd")

func run() -> void:
 main = load("res://scenes/mvp/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 var ui = main.selector
 var camera := main.get_node("MenuCamera") as Camera3D
 var fixed := camera.global_transform
 if ui.focus != KEY_N or root.get_camera_3d() != camera or not "Solo esta sesión" in ui.warning.text:
  push_error("Initial menu, camera or native storage warning")
 await capture("new","menu")
 press(KEY_UP)
 press(KEY_ENTER)
 var settings = main.settings
 if not settings.visible or ui.visible or not camera.current or settings.choice != 0:
  push_error("Settings from the main menu")
 press(KEY_LEFT)
 press(KEY_DOWN)
 press(KEY_RIGHT)
 if main.audio.volume != 70 or settings.sensitivity_percent != 125:
  push_error("Focused settings adjustments")
 press(KEY_RIGHT,true)
 if settings.sensitivity_percent != 125:
  push_error("Echo in settings")
 press(KEY_UP)
 press(KEY_RIGHT)
 press(KEY_UP)
 press(KEY_ENTER)
 await capture("settings-fullscreen","menu",true)
 if not settings.fullscreen or DisplayServer.window_get_size() != DisplayServer.screen_get_size():
  push_error("Native fullscreen window")
 press(KEY_ENTER)
 await capture("settings","menu")
 if settings.fullscreen or root.mode != Window.MODE_WINDOWED:
  push_error("Native return to windowed mode")
 press(KEY_ESCAPE)
 if settings.visible or not ui.visible or ui.focus != KEY_NONE or not camera.current:
  push_error("Restore settings focus in the main menu")
 press(KEY_DOWN)
 press(KEY_UP,true)
 press(KEY_ENTER,true)
 if ui.focus != KEY_N or ui.step != ui.Step.HOME:
  push_error("Echo on the main menu")
 press(KEY_ENTER)
 press(KEY_ENTER,true)
 if ui.step != ui.Step.BROWSE or camera.current:
  push_error("New game or repeated confirmation")
 press(KEY_ESCAPE)
 press(KEY_ESCAPE,true)
 if ui.focus != KEY_N or not camera.current:
  push_error("Return from character selection")
 press(KEY_DOWN)
 press(KEY_ENTER)
 press(KEY_ESCAPE)
 if ui.focus != KEY_L or ui.step != ui.Step.HOME or not camera.current:
  push_error("Return from saved games")

 var store := Data.Store.new()
 var service := Data.service(store)
 main.migration.slots = service.slots
 await service.start(Data.Format.new_game(1,"nico","Álex"))
 main.show_entry()
 if ui.focus != KEY_C or ui.checkpoint.text != "Álex\nBarrio Brisa · Día 1 · 0 urbanitos · 0 XP":
  push_error("Continue focus or summary")
 await capture("continue","menu")
 press(KEY_ENTER)
 await process_frame
 if root.get_camera_3d() != main.player.rig.camera or not main.inside or Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
  push_error("Studio camera or control")
 if not is_equal_approx(main.player.rig.sensitivity,.003125):
  push_error("Sensitivity must survive entering the studio")
 store.data.primary = null
 store.data.backup = null
 press(KEY_ESCAPE)
 press(KEY_ESCAPE,true)
 if not main.pause_menu:
  push_error("Echo after opening pause")
 press(KEY_DOWN)
 press(KEY_DOWN)
 press(KEY_ENTER)
 press(KEY_DOWN)
 press(KEY_ENTER)
 if not main.selector or main.selector.focus != KEY_N or main.selector.checkpoint.text != "" \
  or not camera.current or camera.global_transform != fixed:
  push_error("Return from pause must rescan storage and restore the fixed view")
 main.free()
 print("Menu complete")
 quit()
