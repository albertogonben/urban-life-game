extends RefCounted

const Data = preload("res://tests/mvp/saves.gd")
const Session = Data.Format.Session
const GameAutosave = preload("res://scripts/mvp/storage/game_autosave.gd")

static func after_boxes(state: Session) -> void:
 state.crossed(&"leave_home")
 state.crossed(&"market")
 state.accept()
 state.deliver()
 state.accept_box()
 state.collect_box()
 state.deliver_box()

static func rules(check: Callable) -> void:
 var state := Session.new()
 check.call(not state.accept_list() and state.unlocked_repeatables.is_empty(),"MIS-003 requires MIS-002")
 after_boxes(state)
 check.call(state.mis003_unlocked and not state.mission_active and not state.request_credit(),
  "offer can wait, bank requires acceptance")
 state.minutes = state.MARKET_CLOSE
 check.call(not state.accept_list(),"a closed market makes a pending tutorial purchase infeasible")
 state.minutes = state.MINUTES
 state.balance = 7
 check.call(state.accept_list() and not state.accept_list() and state.list_remaining == 600.0,"accept once")
 state.advance_time(5)
 check.call(state.list_help() == Session.ListHelp.NONE and state.balance == 7,"exact funds, no notice or reservation")
 check.call(state.buy_item("water"),"spending remains free")
 state.advance_time(4)
 check.call(state.list_help() == Session.ListHelp.NONE,"help is delayed during a new deficit")
 state.advance_time(1)
 check.call(state.list_help() == Session.ListHelp.BANK and state.time_label() == "10:00","bank after five active seconds")
 check.call(state.request_credit() and state.balance == 16 and state.credit.total == 11
  and state.list_help() == Session.ListHelp.NONE,"fixed loan clears help")
 check.call(state.buy_item("bread") and state.list_missing_cost() == 4 and state.buy_item("milk"),"pay only the missing products")
 state.advance_time(700)
 check.call(state.list_step == Session.ListStep.DELIVER and state.list_remaining == 0.0 and state.minutes == state.MINUTES,
  "waiting after collecting the list does not expire or advance the clock")
 check.call(state.deliver_list() and not state.deliver_list() and state.balance == 39 and state.xp == 45
  and state.inventory.units().size() == 1 and state.unlocked_repeatables == ["MIS-004","MIS-005","MIS-006"],
  "one reward, only assigned units removed, all repeatables unlocked")
 state.advance_time(150)
 check.call(state.time_label() == "11:00","150 active seconds advance one hour")
 state.advance_time(3450)
 check.call(state.date == "2027-01-02" and state.time_label() == "10:00","day rollover")

 state = Session.new()
 after_boxes(state)
 state.inventory.receive("bread",2)
 state.inventory.receive("milk",1)
 state.balance = 0
 check.call(state.accept_list() and state.list_step == Session.ListStep.DELIVER and state.list_remaining == 0.0,
  "own products skip purchase even without funds")
 check.call(not state.inventory.remove(state.inventory.units()[0].id,"consume") and not state.inventory.units()[1].protected,
  "only the needed quantity is protected")
 check.call(state.deliver_list() and state.balance == 30 and state.inventory.units().size() == 1,
  "surplus bread is retained")
 print("MIS-003 rules OK: prerequisites, exact funds, delayed help, credit, own products and clock")

static func storage(check: Callable) -> void:
 var store := Data.Store.new()
 var saves := Data.service(store)
 await saves.start(Data.Format.new_game(1,"nico","Álex"))
 var state := saves.session
 after_boxes(state)
 var autosave := GameAutosave.new(saves)
 state.balance = 0
 await saves.save("manual",12)
 var manual: Dictionary = saves.current_game.manual.duplicate(true)
 state.accept_list()
 for i in 3:
  check.call(state.request_credit(),"three loans fit")
 state.buy_slot()
 check.call(not state.request_credit() and await saves.save("manual",13) == Data.Status.ACTIVE
  and await saves.save_automatic() == Data.Status.ACTIVE,"maximum debt, no save during purchase")
 state.advance_time(5)
 check.call(state.list_help() == Session.ListHelp.NEIGHBOR and state.approve_list_advance()
  and not state.approve_list_advance(),"neighbor pays only after confirmation")
 check.call(not state.buy_advanced_item("bread",2) and state.buy_advanced_item("bread",1)
  and not state.buy_advanced_item("bread",1) and state.balance == 0 and state.list_advance_paid == 3,
  "only a missing unit can be covered and no cash is handed out")
 check.call(state.inventory.units()[0].loaned and state.inventory.units()[0].protected,"covered product is protected")
 store.trace.clear()
 check.call(state.advance_time(595) and not state.advance_time(1),"expiry resolves exactly once")
 await autosave.save_result(state)
 check.call(store.trace.count("primary") == 1 and saves.current_game.manual == manual
  and state.inventory.units().is_empty() and state.balance == 0 and state.xp == 25
  and state.credit.total == 33 and state.unlocked_repeatables.is_empty(),"expiry clears assistance, preserves debt and writes once")
 var loaded := Data.service(store)
 check.call(loaded.load_point(1,"auto") == Data.Status.VALID and loaded.session.mis003_unlocked
  and loaded.session.credit.loans()[0].ages_from == null,"expired checkpoint reloads before retry with deferred debt")
 state.balance = 3
 state.accept_list()
 check.call(state.list_remaining == 600.0 and not state.list_advance_approved and state.buy_item("bread"),"fresh retry, buy a unit outright")
 state.advance_time(600)
 await autosave.save_result(state)
 check.call(loaded.load_point(1,"auto") == Data.Status.VALID and loaded.session.balance == 0
  and loaded.session.inventory.units()[0].item == "bread" and not loaded.session.inventory.units()[0].protected,
  "a paid unit is retained and released after expiry")
 state.accept_list()
 check.call(state.list_missing_cost() == 4 and state.approve_list_advance()
  and state.buy_advanced_item("milk",1),"retry uses retained bread and covers only the milk")
 store.trace.clear()
 check.call(state.deliver_list() and not state.deliver_list(),"one successful delivery")
 await autosave.save_result(state)
 state.advance_time(150)
 check.call(store.trace.count("primary") == 1 and saves.current_game.manual == manual
  and loaded.load_point(1,"auto") == Data.Status.VALID,"one result save, independent of the manual point")
 var restored := loaded.session
 check.call(restored.tutorial_complete and not restored.mis003_unlocked and not restored.mission_active
  and restored.unlocked_repeatables.size() == 3 and not restored.deliver_list() and restored.balance == 26 and restored.xp == 45
  and restored.inventory.units().is_empty() and restored.minutes == state.MINUTES and restored.credit.total == 33,
  "reload keeps unlocks, exact net reward and 10:00")
 for loan in restored.credit.loans():
  check.call(loan.ages_from == Session.Credit.minute_at(restored.date,restored.minutes),"prior debt begins ageing on success")
 restored.advance_time(150)
 check.call(restored.time_label() == "11:00","clock resumes from loaded tutorial completion")
 print("MIS-003 storage OK: active lock, expiry, retry, advance, manual and automatic reload")
