extends RefCounted

const Data = preload("res://tests/mvp/saves.gd")
const Adapter = preload("res://scripts/mvp/storage/game_autosave.gd")
const Format = Data.Format
const Session = Format.Session
const Status = Format.Status

class GatedStore extends Data.Store:
 signal unlocked
 var hold := false

 func exclusive(action: Callable, _unavailable: int) -> int:
  if hold:
   await unlocked
  return action.call()

static func rules(check: Callable) -> void:
 var state := Session.new()
 var bag := state.inventory
 check.call(bag.units().is_empty() and bag.free_slots == 10 and bag.next_slot_price == 30,"empty initial backpack")
 check.call(not state.buy_item("apple") and not state.buy_slot(),"initial purchases blocked")
 state.crossed(&"leave_home")
 state.crossed(&"market")
 check.call(bag.receive("apple",10) and not state.accept() and not state.mission_active,"full backpack blocks parcel")
 check.call(bag.remove(1,"consume") and state.accept() and not bag.remove(11,"discard"),"parcel occupies freed space and is protected")
 check.call(state.deliver() and not state.deliver() and bag.free_slots == 1,"delivery removes just the parcel")
 for item in {"water":1,"apple":2,"bread":3,"juice":3,"milk":4,"rice":5}:
  var balance := state.balance
  check.call(state.buy_item(item) and state.balance == balance - bag.price(item),"catalog purchase " + item)
  check.call(bag.remove(bag.units().back().id,"discard"),"discard available food")
 check.call(state.balance == 2 and state.xp == 10,"food has no stat effects")
 var before := bag.snapshot()
 check.call(not state.buy_item("bread") and not state.buy_item("apple",0) and not state.buy_item("apple",-1)
  and not state.buy_item("parcel") and not state.buy_item("unknown") and not bag.receive("parcel",1)
  and bag.snapshot() == before and state.balance == 2,
  "invalid or unaffordable purchases are atomic")
 state.balance = 200
 check.call(not state.buy_item("apple",2) and bag.snapshot() == before and state.balance == 200,"full purchase leaves balance and items intact")
 check.call(state.buy_item("apple") and bag.free_slots == 0,"fill the last slot")
 check.call(state.begin_mission({"apple":2}) and not state.begin_mission(),"reserve from full backpack")
 var rows := bag.units()
 check.call(rows.size() == 10 and rows[0].protected and rows[1].protected and not rows[2].protected,
  "identical units are distinct; reserve exactly the requirement")
 check.call(not bag.remove(rows[0].id,"consume") and not bag.remove(rows[1].id,"discard")
  and bag.remove(rows[2].id,"consume"),"only free units can leave individually")
 check.call(state.finish_mission(Session.Outcome.SUCCESS) and bag.units().size() == 7,"success removes exactly assigned units")

 state.xp = 90
 check.call(state.capacity == 10,"no XP slot before 100")
 state.xp += 10
 check.call(state.capacity == 11,"first XP slot")
 state.xp += 205
 check.call(state.capacity == 13,"multiple XP thresholds at once")
 state.xp -= 115
 check.call(state.xp == 190 and state.capacity == 13,"penalty preserves all XP slots")
 state.xp = 300
 check.call(state.capacity == 13,"reaching an awarded threshold again")
 state.xp = 400
 check.call(state.capacity == 14,"next new threshold")
 var cash := state.balance
 check.call(bag.receive("rice",bag.free_slots),"fill before expansion")
 for price in [30,45,60]:
  cash -= price
  check.call(bag.next_slot_price == price and state.buy_slot() and state.balance == cash,"slot price %d" % price)
 check.call(state.capacity == 17 and bag.next_slot_price == 75 and not state.buy_slot()
  and state.balance == cash and bag.snapshot().bought_slots == 3,"bought slots add to permanent XP slots")
 print("Inventory rules OK: units, actions, allocation, costs and XP thresholds")
 var boxes := Session.new()
 check.call(not boxes.accept_box() and not boxes.collect_box() and not boxes.deliver_box(),"box starts locked")
 boxes.step = Session.Step.MERCHANT
 check.call(boxes.accept() and not boxes.accept_box() and boxes.deliver(),"MIS-001 precedes the box")
 var pack := boxes.inventory
 check.call(pack.receive("water",10) and boxes.accept_box() and not boxes.accept_box(),"accept once with a full bag")
 check.call(not boxes.mis002_unlocked and not boxes.mis003_unlocked and boxes.mission_active
  and not boxes.collect_box() and not boxes.deliver_box() and not boxes.begin_mission(),"full bag leaves mission active")
 check.call(pack.remove(10,"consume") and boxes.collect_box() and not boxes.collect_box(),"one box after freeing space")
 var unit: Dictionary = pack.units().back()
 check.call(unit.item == "empty_box" and unit.protected and unit.loaned
  and not pack.remove(unit.id,"discard") and not pack.remove(unit.id,"consume"),"box is a protected loan")
 check.call(boxes.deliver_box() and not boxes.deliver_box() and not boxes.accept_box()
  and boxes.xp == 25 and boxes.balance == 45 and boxes.free_slots == 1 and boxes.time_label() == "10:00"
  and not boxes.mission_active and boxes.mis003_unlocked,"one delivery frees its slot and unlocks only the next offer")
 print("MIS-002 rules OK")

static func box_storage(check: Callable) -> void:
 var store := Data.Store.new()
 var saves := Data.service(store)
 check.call(await saves.start(Format.new_game(1,"nico","Álex")) == Status.VALID,"box save fixture")
 var adapter := Adapter.new(saves)
 var state := saves.session
 Data.deliver(saves)
 await adapter.save_result(state)
 check.call(await saves.save("manual",30) == Status.VALID,"manual after MIS-001")
 var before := store.data.duplicate()
 var first: Dictionary = saves.query(1,"manual").point
 check.call(state.accept_box() and await saves.save("manual",32,true) == Status.ACTIVE
  and state.collect_box() and await saves.save("auto",40) == Status.ACTIVE and store.data == before,"box blocks both save types")
 store.trace.clear()
 check.call(state.deliver_box(),"resolve MIS-002")
 await adapter.save_result(state)
 var point: Dictionary = saves.query(1,"auto").point
 check.call(point.completed == ["MIS-001","MIS-002"] and point.balance == 45 and point.xp == 25
  and point.inventory.items.is_empty() and point.capacity == 10 and point.minutes == 600,"box result in v2")
 check.call(saves.query(1,"manual").point == first and store.trace.count("primary") == 1,"automatic updates only once")
 var record := store.data.primary as String
 for invalid in [record.replace('["MIS-001","MIS-002"]','["MIS-002"]'),
  record.replace('["MIS-001","MIS-002"]','["MIS-002","MIS-001"]'),
  record.replace('["MIS-001","MIS-002"]','["MIS-001","MIS-002","MIS-002"]'),
  record.replace('"items":[]','"items":[{"id":1,"item":"empty_box"}]')]:
  check.call(Format.decode(invalid,1).status == Status.INVALID,"reject impossible MIS-002 point")
 check.call(Format.decode(record.replace('"xp":25','"xp":10'),1).status == Status.VALID,
  "mission history remains valid after XP loss")
 var loaded := Data.service(store)
 check.call(loaded.load_point(1,"auto") == Status.VALID and loaded.session.mis003_unlocked
  and not loaded.session.mission_active and not loaded.session.deliver_box() and not loaded.session.accept_box()
  and store.data.primary == record,"restore result once")
 check.call(loaded.load_point(1,"manual") == Status.VALID and loaded.session.mis002_unlocked
  and not loaded.session.mis003_unlocked and loaded.session.balance == 20,"previous manual still offers the box")
 print("MIS-002 storage OK")

static func storage(check: Callable) -> void:
 var store := Data.Store.new()
 var saves := Data.service(store)
 var other := Data.Store.new()
 saves.slots._stores[2] = other
 check.call(await saves.start(Format.new_game(1,"nico","Álex")) == Status.VALID,"inventory slot created")
 var adapter := Adapter.new(saves)
 var state := saves.session
 Data.deliver(saves)
 await adapter.save_result(state)
 var initial: Dictionary = saves.query(1,"auto").point
 check.call(initial.balance == 20 and initial.inventory.items.is_empty(),"MIS-001 auto integrates inventory")
 state.balance = 150
 state.xp = 205
 state.xp = 190
 check.call(state.buy_slot() and state.buy_item("apple",3),"seed earlier point")
 state.date = "2027-01-03"
 state.minutes = 705
 check.call(await saves.save("manual",24) == Status.VALID,"manual with inventory")
 var manual: Dictionary = saves.query(1,"manual").point
 var old_record := saves.current_game.duplicate(true)
 old_record.auto.erase("inventory")
 old_record.auto.erase("credit")
 old_record.manual = null
 var legacy_store := Data.Store.new()
 legacy_store.data.primary = Format.encode(old_record)
 var legacy := Data.service(legacy_store)
 check.call(legacy.load_point(1,"auto") == Status.VALID and legacy.session.capacity == 10
  and legacy.session.inventory.units().is_empty() and legacy.session.balance == 20,"D2 point with microseconds loads empty inventory")
 var second := Data.service(store)
 second.slots._stores[2] = other
 check.call(await second.start(Format.new_game(2,"nico","Álex")) == Status.VALID,"separate slot")
 var other_records := other.data.duplicate()

 var bag := state.inventory
 var numbers := [bag.units()[0].id,bag.units()[1].id,bag.units()[2].id]
 check.call(state.begin_mission({"apple":5,"bag":1,"bread":1}),"incomplete order accepted")
 check.call(state.buy_item("apple",3) and bag.receive("bag",1,true),"purchase plus loan")
 var rows := bag.units()
 check.call(rows[4].protected and not rows[5].protected and rows[6].protected and rows[6].loaned,"only missing units assigned")
 check.call(not state.finish_mission(Session.Outcome.SUCCESS) and not bag.remove(rows[6].id,"discard"),"incomplete delivery and loan protected")
 store.trace.clear()
 check.call(await saves.save("manual",25,true) == Status.ACTIVE and await saves.save("auto",25) == Status.ACTIVE
  and await saves.retry() == Status.ACTIVE and store.trace.is_empty(),"save entry points blocked throughout the mission")
 var abandoned := Data.service(store)
 check.call(abandoned.load_point(1,"manual") == Status.VALID and not abandoned.session.mission_active
  and abandoned.session.inventory.snapshot() == manual.inventory,"previous point discards ongoing purchases and protection")
 store.trace.clear()
 state.minutes = 725
 var settle := func() -> void:
  check.call(state.mission_active and bag.units().size() == 6 and store.trace.is_empty(),"settle after cleanup and before saving")
  state.balance -= 3
 check.call(state.finish_mission(Session.Outcome.EXPIRED,-2,-10,settle),"expire with penalty and deferred debit")
 await adapter.save_result(state)
 var expired: Dictionary = saves.query(1,"auto").point
 check.call(expired.xp == 180 and expired.balance == manual.balance - 11 and expired.minutes == 725
  and expired.capacity == manual.capacity and expired.inventory.items.size() == 6,"complete expiry snapshot")
 check.call(store.trace.count("primary") == 1 and not state.finish_mission(Session.Outcome.EXPIRED,-2,-10)
  and bag.units().all(func(unit: Dictionary) -> bool: return not unit.protected and not unit.loaned),
  "expiry writes once; own purchases are retained and unlocked")
 check.call(not state.mission_active and saves.query(1,"manual").point == manual,"manual remains independent")

 check.call(state.begin_mission(),"mission without inventory still activates save lock")
 check.call(await saves.save("manual",26,true) == Status.ACTIVE,"itemless save lock")
 store.trace.clear()
 check.call(state.finish_mission(Session.Outcome.FAILURE),"zero-penalty failure")
 await adapter.save_result(state)
 var failed: Dictionary = saves.query(1,"auto").point
 check.call(failed.id != expired.id and failed.inventory == expired.inventory and store.trace.count("primary") == 1,
  "failure with no penalty still saves once")
 check.call(state.begin_mission({"apple":2}),"later mission")
 check.call(state.finish_mission(Session.Outcome.SUCCESS,20,120),"success closes and rewards")
 await adapter.save_result(state)
 var result: Dictionary = saves.query(1,"auto").point
 check.call(result.inventory.items.size() == 4 and result.inventory.items[0].id == numbers[2] and result.capacity == 14
  and result.xp == 300 and result.balance == failed.balance + 20,"later success records exact units and new threshold")
 check.call(await saves.save("manual",28) == Status.CONFIRM and await saves.save("manual",28,true) == Status.VALID,
  "manual still requires overwrite confirmation")
 var latest_manual: Dictionary = saves.query(1,"manual").point
 check.call(latest_manual.inventory == result.inventory and other.data == other_records,"slot two untouched")

 var reader := Data.service(store)
 check.call(reader.load_point(1,"auto") == Status.VALID and reader.session.inventory.snapshot() == result.inventory
  and reader.session.minutes == 725 and reader.session.date == "2027-01-03" and not reader.session.mission_active,
  "later point restores exact time and inventory without mission")
 var valid := store.data.duplicate()
 var corrupt := saves.current_game.duplicate(true)
 corrupt.auto.inventory.items[1].id = corrupt.auto.inventory.items[0].id
 store.data.primary = JSON.stringify(corrupt)
 check.call(reader.load_point(1,"auto") == Status.RECOVERED and reader.session.inventory.snapshot() == failed.inventory
  and reader.session.xp == failed.xp,"recover previous auto with matching stats and items")
 check.call(reader.load_point(1,"manual") == Status.READ_ONLY and reader.session.inventory.snapshot() == latest_manual.inventory,
  "healthy manual stays independent")
 corrupt = saves.current_game.duplicate(true)
 corrupt.manual.inventory.xp_slots = 0
 store.data.primary = JSON.stringify(corrupt)
 check.call(reader.load_point(1,"manual") == Status.RECOVERED and reader.session.inventory.snapshot() == manual.inventory
  and reader.session.minutes == 705 and reader.session.xp == 190 and reader.session.capacity == 13
  and reader.session.inventory.next_slot_price == 45,"recover previous manual with original clock and counters")
 check.call(reader.load_point(1,"auto") == Status.READ_ONLY and reader.session.inventory.snapshot() == result.inventory,
  "healthy auto stays independent")
 store.data.backup = other.data.backup
 check.call(reader.load_point(1,"manual") == Status.INVALID and other.data == other_records,"copy from another slot rejected")
 var foreign := Format.snapshot(Format.new_game(1,"nico","Álex"),"manual",Session.new(),1)
 store.data.backup = Format.encode(foreign)
 check.call(reader.load_point(1,"manual") == Status.INVALID,"copy from another game in this slot rejected")
 var wrong_kind := Format.decode(valid.backup,1).data as Dictionary
 wrong_kind.manual = wrong_kind.auto
 store.data.backup = JSON.stringify(wrong_kind)
 check.call(reader.load_point(1,"manual") == Status.INVALID and reader.load_point(1,"auto") == Status.READ_ONLY,
  "automatic copy cannot replace the manual")
 await queued_results(check)
 print("Inventory storage OK: legacy, exact point state, outcome autosaves, recovery and slot isolation")

static func queued_results(check: Callable) -> void:
 var store := GatedStore.new()
 var saves := Data.service(store)
 check.call(await saves.start(Format.new_game(1,"diego","Sol")) == Status.VALID,"queued fixture")
 var adapter := Adapter.new(saves)
 var state := saves.session
 store.trace.clear()
 store.hold = true
 Data.deliver(saves)
 check.call(adapter.writing and store.trace.is_empty(),"first result waits for the slot lock")
 check.call(state.begin_mission() and state.finish_mission(Session.Outcome.FAILURE),"record another attempt while waiting")
 store.hold = false
 store.unlocked.emit()
 await adapter.save_result(state)
 var record := Format.decode(store.data.primary,1)
 var previous := Format.decode(store.data.backup,1)
 check.call(record.data.auto.id != previous.data.auto.id and record.data.auto.balance == 20
  and previous.data.auto.balance == 20 and store.trace.count("primary") == 2,"queued attempts save separately and once")

 state.xp = 20000
 check.call(state.inventory.receive("apple",state.capacity),"inventory above the historical save-size limit")
 check.call(await saves.save("manual",27) == Status.VALID and store.data.primary.length() > 4096,"large backpack saved")
 var reader := Data.service(store)
 check.call(reader.load_point(1,"manual") == Status.VALID and reader.session.inventory.units().size() == 210,
  "large backpack loads intact")
