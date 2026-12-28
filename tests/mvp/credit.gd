extends RefCounted

const Data = preload("res://tests/mvp/saves.gd")
const Session = Data.Format.Session
const Credit = Session.Credit
const GameAutosave = preload("res://scripts/mvp/storage/game_autosave.gd")
const ListTrial = preload("res://tests/mvp/list_mission.gd")

static func rules(check: Callable) -> void:
 var state := Session.new()
 check.call(not state.request_credit() and state.begin_mission() and not state.request_credit(),
  "credit requires an authorised active mission")
 state.finish_mission(Session.Outcome.FAILURE)
 state.xp = 99
 check.call(Credit.limit(state.xp) == 33 and state.credit.available_principal(state.xp) == 30,
  "base limit includes interest")
 check.call(state.begin_mission({}, {}, true) and not state.begin_mission(),
  "a rejected replacement keeps the current mission")
 for i in 3:
  check.call(state.request_credit(),"tutorial principal fits "+str(i))
 check.call(not state.request_credit() and state.balance == 30 and state.credit.total == 33,
  "three disbursements, fourth blocked")
 state.xp = 100
 check.call(Credit.limit(state.xp) == 44 and state.credit.available_principal(state.xp) == 10
  and state.request_credit() and state.credit.total == 44,"100 XP adds exactly 11 of debt")
 state.xp = 205
 check.call(Credit.limit(state.xp) == 55,"each whole 100 XP adds 11")
 state.xp = 0
 check.call(state.credit.available_principal(state.xp) == 0 and state.credit.total == 44
  and not state.request_credit(),"XP loss leaves existing debt intact")
 var before := state.credit.snapshot()
 state.balance = 10
 check.call(not state.repay_loan(1) and state.balance == 10 and state.credit.snapshot() == before,
  "insufficient funds preserve every loan")
 state.balance = 11
 check.call(state.repay_loan(2) and not state.repay_loan(2) and state.balance == 0
  and state.credit.total == 33 and state.credit.loans()[0].id == 1,"repay one whole loan once")
 for sample in [[1,1],[9,1],[10,1],[11,2],[20,2],[21,3],[30,3]]:
  var credit := Credit.new()
  check.call(credit.open_loan(sample[0],0,123,false),"loan within limit")
  check.call(credit.loans()[0].interest == sample[1] and credit.total == sample[0]+sample[1],
   "interest rounds up "+str(sample[0]))
 var small := Credit.new()
 check.call(not small.open_loan(31,0,123,false),"principal that fits without interest is refused")
 print("Credit rules OK: 10/11, exact XP thresholds, rounded interest and whole repayments")

static func calendar_rules(check: Callable) -> void:
 for sample in [[11,25,0,25],[14,25,3,25],[6,25,6,20],[6,3,6,0],[6,0,6,0]]:
  var state := Session.new()
  start_tutorial_debt(state,1)
  var reports := []
  state.bank_activity.connect(func(report): reports.append(report))
  state.advance_time(599)
  check.call(state.credit.loans()[0].ages_from == null and reports.is_empty()
   and state.minutes == Session.MINUTES,"tutorial debt does not age")
  finish_tutorial(state)
  state.balance = sample[0]
  state.xp = 100
  state.xp = sample[1]
  advance_hours(state,168, -1)
  check.call(state.credit.total == 11 and state.balance == sample[0] and state.xp == sample[1],
   "no early collection")
  var previous := reports.size()
  state.advance_time(Session.ACTIVE_SECONDS_PER_MINUTE)
  check.call(state.credit.total == 0 and state.balance == sample[2] and state.xp == sample[3]
   and state.capacity == 11 and reports.size() == previous+1 and reports.back().reminders.is_empty()
   and reports.back().xp_lost == sample[1]-sample[3],
   "one settlement at hour 168, preserve slots: "+str(sample))

 var staggered := Session.new()
 start_tutorial_debt(staggered,2)
 finish_tutorial(staggered)
 advance_hours(staggered,1)
 staggered.begin_mission({}, {}, true)
 check.call(staggered.request_credit() and staggered.credit.loans()[2].ages_from == staggered.clock_minute(),
  "post-tutorial loan ages from issuance")
 staggered.finish_mission(Session.Outcome.FAILURE)
 advance_hours(staggered,167)
 check.call(staggered.credit.total == 11 and staggered.credit.loans()[0].id == 3,
  "only loans reaching their own due time are collected")
 advance_hours(staggered,1)
 check.call(staggered.credit.total == 0,"staggered loan settles at its own deadline")

 var voluntary := Session.new()
 start_tutorial_debt(voluntary,1)
 finish_tutorial(voluntary)
 voluntary.begin_mission()
 advance_hours(voluntary,168)
 var balance := voluntary.balance
 check.call(voluntary.credit.loans()[0].collection_pending and voluntary.repay_loan(1)
  and voluntary.finish_mission(Session.Outcome.FAILURE) and voluntary.balance == balance-11,
  "voluntary repayment after deferral prevents a later automatic charge")
 print("Bank calendar rules OK: tutorial, independent ages, exact and insufficient funds, XP floor and permanent slots")

static func start_tutorial_debt(state: Session, count: int) -> void:
 ListTrial.after_boxes(state)
 state.accept_list()
 for i in count:
  state.request_credit()

static func finish_tutorial(state: Session) -> void:
 state.buy_item("bread")
 state.buy_item("milk")
 state.deliver_list()

static func advance_hours(state: Session, hours: int, minutes := 0) -> void:
 state.advance_time((hours*60+minutes)*Session.ACTIVE_SECONDS_PER_MINUTE)

static func calendar_storage(check: Callable) -> void:
 var store := Data.Store.new()
 var saves := Data.service(store)
 await saves.start(Data.Format.new_game(1,"nico","Álex"))
 var state := saves.session
 var adapter := GameAutosave.new(saves)
 var reports := []
 state.bank_activity.connect(func(report): reports.append(report))
 start_tutorial_debt(state,1)
 state.credit.open_loan(8,state.xp,state.clock_minute(),true)
 finish_tutorial(state)
 await adapter.save_result(state)

 var previous := 0
 var hits := [24,48,72,84,96,108,120,132,144,150,156,162]
 for index in hits.size():
  var hour: int = hits[index]
  advance_hours(state,hour-previous,-1)
  check.call(reports.size() == index,"no early reminder at hour "+str(hour))
  state.advance_time(Session.ACTIVE_SECONDS_PER_MINUTE)
  check.call(reports.size() == index+1 and reports.back().reminders == [1,2]
   and reports.back().charged == 0,"one grouped reminder at hour "+str(hour))
  check.call(await saves.save("manual",index,true) == Data.Status.VALID,"save after reminder")
  var reader := Data.service(store)
  check.call(reader.load_point(1,"manual") == Data.Status.VALID
   and reader.session.date == state.date and reader.session.minutes == state.minutes
   and reader.session.credit.loans()[0].notices == index+1,"restore time and notice cursor")
  reader.session.bank_activity.connect(func(report): reports.append(report))
  reader.session.advance_time(Session.ACTIVE_SECONDS_PER_MINUTE)
  check.call(reports.size() == index+1,"loading the reminder checkpoint does not repeat it")
  state.restore(saves.current_game.manual)
  previous = hour

 # Add one staggered, smaller loan. Its third reminder coincides with collection
 # for the first two loans, but only those two may settle at hour 168.
 state.credit.open_loan(5,state.xp,state.clock_minute()-66*60,false)
 state.balance = 6
 state.xp = 25
 await saves.save("manual",20,true)
 var before: Dictionary = saves.current_game.manual.duplicate(true)
 store.trace.clear()
 check.call(state.begin_mission({"envelope":1},{"envelope":1}),"start an ordinary mission with protected inventory")
 advance_hours(state,6)
 advance_hours(state,1)
 check.call(reports.size() == 13 and reports.back().deferred == [1,2] and reports.back().reminders == [3]
  and state.credit.loans()[0].collection_pending and state.credit.total == 26 and state.balance == 6
  and state.xp == 25 and store.trace.is_empty(),"due loans defer once without payment, XP or writes")
 check.call(await saves.save("manual",21,true) == Data.Status.ACTIVE,"no save while collection is deferred by a mission")
 var reopened := Data.service(store)
 check.call(reopened.load_point(1,"manual") == Data.Status.VALID and not reopened.session.mission_active
  and not reopened.session.credit.loans()[0].collection_pending and reopened.session.credit.total == 26
  and reopened.session.clock_minute() == Credit.minute_at(before.date,before.minutes),
  "closing during the mission restores the prior checkpoint")
 check.call(state.finish_mission(Session.Outcome.SUCCESS,5,1) and not state.finish_mission(Session.Outcome.SUCCESS,5,1),
  "resolve only once")
 await adapter.save_result(state)
 check.call(reports.size() == 14 and reports.back().charged == 11 and reports.back().cancelled == 9
  and reports.back().xp_lost == 5 and state.balance == 0 and state.xp == 21 and state.credit.total == 6
  and state.inventory.units().is_empty(),"reward and inventory precede ordered collection and default")
 check.call(store.trace.count("primary") == 1 and saves.current_game.manual == before
  and saves.current_game.auto.balance == 0 and saves.current_game.auto.xp == 21
  and saves.current_game.auto.credit.loans == state.credit.loans(),"one combined automatic point")
 check.call(reopened.load_point(1,"auto") == Data.Status.VALID and reopened.session.credit.loans()[0].id == 3
  and reopened.session.xp == 21,"reload keeps the two closed loans closed")
 state.begin_mission()
 state.finish_mission(Session.Outcome.SUCCESS,12,5)
 await adapter.save_result(state)
 check.call(state.balance == 12 and state.xp == 26 and state.credit.total == 6 and reports.size() == 14,
  "a later reward does not collect cancelled debts")
 advance_hours(state,99)
 await adapter.save_result(state)
 check.call(reopened.load_point(1,"auto") == Data.Status.VALID and reopened.session.balance == 6
  and reopened.session.xp == 26 and reopened.session.credit.total == 0 and reports.back().charged == 6,
  "out-of-mission collection automatically persists the resulting state")
 print("Bank calendar storage OK: 12 grouped notices, reloads, deferred mixed settlement and one combined save")

static func storage(check: Callable) -> void:
 var store := Data.Store.new()
 var other := Data.Store.new()
 var saves := Data.service(store)
 saves.slots._stores[2] = other
 await saves.start(Data.Format.new_game(1,"nico","Álex"))
 var second := Data.Saves.new(true)
 second.slots._stores[2] = other
 await second.start(Data.Format.new_game(2,"diego","Diego"))
 var state := saves.session
 var autosave := GameAutosave.new(saves)
 var old := saves.current_game.duplicate(true)
 old.auto.erase("credit")
 check.call(Data.Format.decode(Data.Format.encode(old),1).status == Data.Status.VALID,
  "v2 point with inventory predates credit")
 state.restore(old.auto)
 check.call(state.credit.loans().is_empty(),"old point restores without debt")
 await saves.save("manual",12)
 var manual: Dictionary = saves.current_game.manual.duplicate(true)
 state.minutes += 12
 state.begin_mission({}, {}, true)
 for i in 2:
  check.call(state.request_credit(),"credit before unsuccessful result")
 var active: Dictionary = state.credit.snapshot()
 check.call(await saves.save("manual",13,true) == Data.Status.ACTIVE
  and await saves.save_automatic() == Data.Status.ACTIVE and saves.current_game.auto.balance == 0,
  "no checkpoint during the credit mission")
 state.finish_mission(Session.Outcome.FAILURE)
 await autosave.save_result(state)
 var with_debt := saves.current_game.duplicate(true)
 check.call(with_debt.auto.credit == active and with_debt.auto.balance == 20
  and with_debt.manual == manual and active.loans[0].issued_at == Credit.minute_at(state.date,612)
  and active.loans[0].ages_from == null,"automatic stores both loans at the original game time")

 var reader := Data.service(store)
 reader.slots._stores[2] = other
 check.call(reader.load_point(2,"auto") == Data.Status.VALID and reader.session.credit.total == 0,
  "other slot stays debt-free")
 var other_records := other.data.duplicate()
 check.call(reader.load_point(1,"manual") == Data.Status.VALID and reader.session.credit.total == 0
  and reader.session.balance == 0,"manual loads independent previous state")
 check.call(reader.load_point(1,"auto") == Data.Status.VALID and reader.session.credit.snapshot() == active
  and reader.session.balance == 20 and reader.session.minutes == 612 and not reader.session.mission_active
  and not reader.session.request_credit(),"automatic loads without replay or mission")
 store.trace.clear()
 state.balance = 10
 check.call(not state.repay_loan(1) and state.balance == 10 and state.credit.snapshot() == active
  and store.trace.is_empty(),"insufficient funds outside mission trigger no autosave")
 state.balance = 25
 check.call(state.repay_loan(1) and not state.repay_loan(1),"out-of-mission repayment succeeds once")
 await autosave.save_result(state)
 check.call(store.trace.count("primary") == 1 and saves.current_game.auto.balance == 14
  and saves.current_game.auto.credit.loans == [active.loans[1]] and saves.current_game.manual == manual,
  "repayment auto writes the resulting state once")
 check.call(Data.Format.decode(store.data.backup,1).data == with_debt and other.data == other_records,
  "previous automatic, manual and other slot are preserved")
 reader.load_point(1,"auto")
 check.call(not reader.session.repay_loan(1) and reader.session.balance == 14
  and reader.session.credit.total == 11,"closed loan stays closed after loading")
 store.trace.clear()
 state.begin_mission()
 check.call(state.repay_loan(2) and not state.repay_loan(2) and store.trace.is_empty(),
  "repayment during an ordinary mission only changes the session")
 state.finish_mission(Session.Outcome.FAILURE)
 await autosave.save_result(state)
 check.call(store.trace.count("primary") == 1 and saves.current_game.auto.credit.loans.is_empty(),
  "mission result saves the repayment once")
 state.restore(old.auto)
 check.call(state.credit.total == 0 and state.credit.snapshot().last_id == 0,
  "restoring a pre-credit point clears prior bank state")
 var warned := with_debt.duplicate(true)
 warned.auto.credit.loans[0].ages_from = active.loans[0].issued_at
 warned.auto.credit.loans[0].notices = 2
 warned.auto.credit.loans[0].collection_pending = true
 var persisted := Data.Format.decode(Data.Format.encode(warned),1)
 check.call(persisted.status == Data.Status.VALID and persisted.data.auto.credit == warned.auto.credit,
  "notice cursor, ageing start and collection flag survive round trip")
 warned.auto.credit.loans[0].interest = 9
 check.call(Data.Format.encode(warned).is_empty(),"malformed credit rejected")
 print("Credit storage OK: previous points, independent slots, copies and repayment autosave")
