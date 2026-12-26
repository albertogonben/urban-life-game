extends "res://tests/mvp/selector.gd"

const Saves = preload("res://scripts/mvp/storage/saves.gd")
const Store = preload("res://tests/mvp/saves.gd").Store

func run() -> void:
 main = load("res://scenes/mvp/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 var slots: Saves.Slots = main.migration.slots
 for n in Saves.Format.SLOTS:
  slots._stores[n] = Store.new()
  if n == 3:
   continue
  var service := Saves.new(true)
  service.slots = slots
  await service.start(Saves.Format.new_game(n,Cast.IDS[n-1],"Álex"))
  await service.save("manual",127)
  preload("res://tests/mvp/saves.gd").deliver(service)
  await service.save("auto",234)
 main.show_entry()
 press(KEY_L)
 var games = main.selector.games
 if games.heading.text != "Automático" or games.cards[1].portrait.texture != main.selector.portrait("nico"):
  push_error("Initial card")
 press(KEY_LEFT)
 press(KEY_DOWN,true)
 if games.number != 1 or games.heading.text != "Manual":
  push_error("Echo or manual selection")
 await capture("manual","games")
 press(KEY_DOWN)
 press(KEY_DELETE)
 press(KEY_RIGHT,true)
 if games.confirm_delete or games.cards[2].portrait.texture != main.selector.portrait("diego"):
  push_error("Delete default or portrait")
 await capture("delete","games")
 press(KEY_ENTER)
 press(KEY_ENTER,true)
 if games.mode != games.Mode.LIST or slots.read(2).status != Saves.Status.VALID:
  push_error("Cancel or repeat")
 press(KEY_R)
 press(KEY_DOWN)
 press(KEY_ESCAPE)
 press(KEY_ENTER)
 await process_frame
 if main.player.visual.character_id != &"diego" or not main.inside or not main.session.completed or main.session.has_package or main.session.balance != 20:
  push_error("Loaded state")
 main.free()
 print("Games complete")
 quit()
