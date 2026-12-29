extends "res://tests/mvp/selector.gd"

func run() -> void:
 main = load("res://scenes/mvp/main.tscn").instantiate()
 main.autosave = main.Autosave.new(main.Browser.new(false))
 root.add_child(main)
 # Native rendering fixture for the two interiors and a populated backpack.
 main.set_process(false)
 main.set_control(true)
 main.session.step = main.Session.Step.MERCHANT
 main.session.accept()
 press(KEY_I)
 await capture("protected","stock")
 press(KEY_ESCAPE)
 main.session.deliver()
 main.session.balance = 85
 main.session.buy_item("bread",2)
 main.in_shop = true
 main.world.update_route(false,true,false)
 main.arrive(main.Brisa.SHOP+Vector3(0,0,2.58),0)
 for i in 12:
  await physics_frame
 press(KEY_E)
 press(KEY_ENTER)
 if main.hud.dialog != main.Dialog.SHOP:
  push_error("The counter did not open the catalog")
 press(KEY_RIGHT)
 press(KEY_ENTER)
 await capture("review","stock")
 press(KEY_RIGHT)
 press(KEY_ENTER)
 await capture("receipt","stock")
 press(KEY_I)
 main.session.inventory.receive("apple",main.session.free_slots)
 for i in 10:
  press(KEY_DOWN)
 await capture("units","stock")
 var list: ItemList = main.hud.stock.rows
 if not list.is_selected(9) or list.get_v_scroll_bar().value <= 0.0:
  push_error("The backpack did not scroll to the selected unit")
 main.free()
 print("stock complete")
 quit()
