extends "res://tests/mvp/selector.gd"

const Data = preload("res://tests/mvp/saves.gd")
const Brisa = preload("res://scripts/mvp/brisa.gd")

func check(ok: bool, message: String) -> void:
 if not ok:
  push_error("FAIL: "+message)
  quit(1)

func frame_at(at: Vector3, yaw: float, shop := false) -> void:
 main.inside = shop
 main.in_shop = shop
 main.arrive(at,yaw)
 for i in 18:
  await physics_frame
 main.update_prompt()

func is_target(id: StringName) -> bool:
 return main.selected != null and main.selected.id == id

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
 main.set_control(true)
 var state := saves.session
 await frame_at(Brisa.SHOP+Vector3(0,0,2.58),0,true)
 check(is_target(&"merchant"),"merchant in range")
 press(KEY_E)
 press(KEY_DOWN)
 press(KEY_ENTER)
 check(main.hud.dialog == main.Dialog.BOX_OFFER and not state.mission_active,"open offer without accepting")
 await capture("offer","boxes")
 press(KEY_ESCAPE)
 check(state.mis002_unlocked and not main.world.carton.mesh.visible,"pospone and keep the box hidden")
 await physics_frame
 main.update_prompt()
 press(KEY_E)
 press(KEY_DOWN)
 press(KEY_ENTER)
 press(KEY_ENTER)
 check(state.mission_active and main.destination().id == &"leave_market","accept and guide out")
 check(state.inventory.receive("water",10),"full bag fixture")
 await frame_at(Brisa.BOX+Vector3.FORWARD*1.25,PI)
 check(is_target(&"box") and main.world.carton.mesh.material_overlay != null,"box reachable and highlighted")
 press(KEY_E)
 check(state.box_step == state.BoxStep.COLLECT and main.world.carton.mesh.visible
  and "Mochila llena" in main.hud.notice.text,"full bag leaves the box in place")
 await capture("loading","boxes")
 press(KEY_I)
 press(KEY_ENTER)
 press(KEY_ESCAPE)
 check(state.free_slots == 1,"recover space through the backpack")
 await physics_frame
 main.update_prompt()
 press(KEY_E)
 press(KEY_E)
 check(state.box_step == state.BoxStep.RETURN and state.free_slots == 0 and not main.world.carton.mesh.visible
  and main.world.carton.body.collision_layer == 0,"one collection removes the box and its collision")
 press(KEY_I)
 for i in 9:
  press(KEY_DOWN)
 press(KEY_DELETE)
 press(KEY_ENTER)
 check(state.free_slots == 0 and "recepción exterior" in main.hud.stock.detail.text,"protected box shows the delivery options")
 press(KEY_ESCAPE)
 press(KEY_ESCAPE)
 check(main.destination().id == &"market","open market is the normal destination")
 state.minutes = state.MARKET_CLOSE
 await frame_at(Brisa.MARKET+Vector3.FORWARD*1.2,0)
 check(is_target(&"market") and "08:00" in main.get_node("HUD/Prompt").text,"closed door shows its hours")
 press(KEY_E)
 check(not main.switching and not main.inside and main.destination().id == &"box_drop","closed entry uses outdoor reception")
 await frame_at(Brisa.RETURNS+Vector3.BACK*1.42,0)
 check(is_target(&"box_drop"),"exterior reception reachable")
 await capture("returns","boxes")
 state.minutes = state.MARKET_OPEN
 await physics_frame
 main.update_prompt()
 check(not is_target(&"box_drop") and main.destination().id == &"market","reopening restores the indoor delivery")
 state.minutes = state.MARKET_CLOSE
 await physics_frame
 main.update_prompt()
 press(KEY_E)
 press(KEY_E)
 await physics_frame
 main.update_prompt()
 check(state.balance == 45 and state.xp == 25 and state.free_slots == 1 and state.mis003_unlocked
  and not is_target(&"box_drop") and saves.query(1,"auto").point.inventory.items.size() == 9,"exterior delivery pays once")

 var inside_store := Data.Store.new()
 var inside_saves := Data.service(inside_store)
 await inside_saves.start(Data.Format.new_game(1,"nico","Álex"))
 Data.deliver(inside_saves)
 inside_saves.session.accept_box()
 inside_saves.session.collect_box()
 main.session = inside_saves.session
 main.autosave = main.GameAutosave.new(inside_saves)
 main.session.minutes = state.MARKET_CLOSE
 await frame_at(Brisa.SHOP+Vector3(0,0,2.58),0,true)
 main.set_control(true)
 main.update_prompt()
 press(KEY_E)
 check("Comprar" in main.hud.speech.text and "Entregar caja" in main.hud.speech.text,"visit continues after closing")
 press(KEY_DOWN)
 press(KEY_ENTER)
 check(main.session.balance == 45 and main.session.free_slots == 10 and main.session.mis003_unlocked
  and inside_saves.query(1,"auto").point.completed == ["MIS-001","MIS-002"],"delivery still works inside after closing")
 main.free()
 print("boxes complete")
 quit()
