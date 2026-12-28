extends RefCounted

const Session = preload("res://scripts/mvp/session/session.gd")
const Weekly = Session.Weekly
const Data = preload("res://tests/mvp/saves.gd")
const MailTrial = preload("res://tests/mvp/mail.gd")
const Partial := {"apple":3,"bread":1}

static func rules(check: Callable) -> void:
 var locked := Session.new()
 locked.offer_weekly()
 check.call(locked.weekly_offer.is_empty() and not locked.accept_weekly(),"weekly locked during tutorial")
 for xp in [99,100,199,200,300]:
  var session := Session.new()
  MailTrial.after_tutorial(session)
  session.xp = xp
  for i in 12:
   session.offer_weekly()
   var order := session.weekly_offer
   var types: int = {99:2,100:3,199:3,200:4,300:4}[xp]
   check.call(order.size() == types and order.keys().all(func(item): return item in Weekly.PRODUCTS)
    and order.values().all(func(n): return n >= 1 and n <= 3),"XP tier, distinct products and quantities")
   var quote := Weekly.quote(order)
   check.call(quote.seconds >= 240+60*types and quote.seconds <= 240+120*types,"tier deadline range")
   session.weekly_offer = {}
 var max_order := Session.new()
 MailTrial.after_tutorial(max_order)
 max_order.xp = 200
 max_order.weekly_offer = {"apple":3,"bread":3,"milk":3,"rice":3}
 max_order.inventory.receive("apple",2)
 max_order.inventory.receive("water",4)
 max_order.balance = 50
 check.call(max_order.capacity == 12 and max_order.accept_weekly() and max_order.weekly_remaining == 720.0,
  "12-unit order fits permanent XP slots despite occupied space")
 for unit in max_order.inventory.units():
  if unit.item == "water":
   max_order.inventory.remove(unit.id,"discard")
 check.call(max_order.buy_item("apple") and max_order.buy_item("bread",3) and max_order.buy_item("milk",3)
  and max_order.buy_item("rice",3) and max_order.free_slots == 0 and max_order.deliver_weekly(),
  "12 units acquired and delivered without purchased expansion")
 var covered := Session.new()
 MailTrial.after_tutorial(covered)
 covered.minutes = 23*60
 covered.weekly_offer = {"apple":2,"water":1}
 covered.inventory.receive("apple",5)
 covered.inventory.receive("water",5)
 var personal := covered.inventory.units()
 check.call(covered.weekly_blocker() == Session.WeeklyBlocker.NONE and covered.inventory.units() == personal,
  "covered offer at closed market with full backpack and no protection before acceptance")
 check.call(covered.accept_weekly() and covered.weekly_delivery and covered.weekly_remaining == 0.0
  and not covered.inventory.remove(1,"consume") and covered.deliver_weekly() and not covered.deliver_weekly()
  and covered.inventory.units().size() == 7 and covered.balance == 17 and covered.xp == 53,
  "covered order protects, consumes and reimburses only required units")
 for quantity in [2,4]:
  var session := Session.new()
  MailTrial.after_tutorial(session)
  session.xp = 99
  session.weekly_offer = Partial.duplicate()
  session.inventory.receive("apple",1)
  session.inventory.receive("bread",1)
  session.balance = 2*quantity
  session.xp = 100
  session.offer_weekly()
  check.call(session.weekly_offer == Partial and session.weekly_missing() == {"apple":2}
   and session.weekly_missing_cost() == 4 and session.accept_weekly()
   and session.weekly_remaining == 420.0,"frozen quote across XP tier and partial cost")
  session.advance_time(419.99)
  check.call(session.buy_item("apple",quantity) and session.weekly_delivery and session.weekly_remaining == 0.0
   and session.balance == 0,"last purchase with exact cash stops deadline and protects only what's needed")
  session.advance_time(421)
  check.call(session.deliver_weekly() and not session.deliver_weekly() and session.balance == 23
   and session.xp == 109 and session.inventory.units().size() == quantity-2,"delivery after deadline, exact reimbursement and surplus")
  check.call(session.weekly_wait == 180.0 and session.offer_mail() != &"","weekly wait leaves mail available")
  session.offer_urgent()
  check.call(not session.urgent_offer.is_empty(),"weekly wait leaves urgent available")
  session.advance_time(179.99)
  session.offer_weekly()
  check.call(session.weekly_offer.is_empty() and not session.accept_weekly(),"wait blocks before 180 seconds")
  session.advance_time(.01)
  session.offer_weekly()
  check.call(session.weekly_wait == 0.0 and session.weekly_offer.size() == 3,"offers again at 180 seconds in current XP tier")
 var funded := Session.new()
 MailTrial.after_tutorial(funded)
 funded.weekly_offer = Partial.duplicate()
 funded.inventory.receive("apple",1)
 funded.inventory.receive("bread",1)
 funded.balance = 3
 funded.credit.open_loan(29,funded.xp,funded.clock_minute(),false)
 check.call(funded.weekly_blocker() == Session.WeeklyBlocker.FUNDS and not funded.accept_weekly()
  and funded.xp == 45 and funded.weekly_wait == 0.0,"margin of one cannot cover principal plus interest")
 funded.credit.restore({})
 funded.credit.open_loan(28,funded.xp,funded.clock_minute(),false)
 funded.minutes = 1180
 check.call(funded.weekly_blocker() == Session.WeeklyBlocker.ROUTE,"bank detour misses today's opening")
 funded.balance = 4
 check.call(funded.weekly_blocker() == Session.WeeklyBlocker.NONE,"direct visit can enter before close and buy inside")
 funded.balance = 3
 funded.minutes = 23*60
 check.call(funded.weekly_blocker() == Session.WeeklyBlocker.ROUTE,"closed overnight is outside the purchase window")
 funded.minutes = 7*60
 check.call(funded.accept_weekly() and funded.balance == 3 and funded.credit.total == 31
  and funded.weekly_shortfall == 1 and not funded.request_credit(2) and funded.request_credit(1) and not funded.request_credit(1)
  and funded.balance == 4 and funded.credit.total == 33,"near opening, exact principal by choice and no duplicate loan")
 check.call(funded.buy_item("apple",2) and funded.weekly_delivery and funded.deliver_weekly(),"credit and cash complete the order")
 var loans := Session.new()
 MailTrial.after_tutorial(loans)
 loans.weekly_offer = Partial.duplicate()
 check.call(loans.accept_weekly() and not loans.request_credit(0) and loans.request_credit(10)
  and loans.request_credit(11) and loans.balance == 21 and loans.credit.total == 24,
  "choose multiple whole principals with interest rounded at ten and eleven")
 print("MIS-006 XP 99/100 and 199/200, frozen offer, 12-unit capacity, partial purchase, surplus, credit and route OK")

static func storage(check: Callable) -> void:
 for outcome in [Session.Outcome.SUCCESS,Session.Outcome.EXPIRED,Session.Outcome.FAILURE]:
  var store := Data.Store.new()
  var saves := Data.service(store)
  await saves.start(Data.Format.new_game(1,"nico","Álex"))
  var session := saves.session
  MailTrial.after_tutorial(session)
  session.xp = 1 if outcome == Session.Outcome.FAILURE else 45
  session.balance = 34
  session.credit.open_loan(30,session.xp,session.clock_minute(),false)
  session.inventory.receive("apple",1)
  await saves.save_automatic()
  var adapter := preload("res://scripts/mvp/storage/game_autosave.gd").new(saves)
  var old: Dictionary = saves.query(1).point
  session.weekly_offer = Partial.duplicate()
  check.call(not old.has("weekly_wait_ms") and session.accept_weekly(),"older v2 point needs no weekly data")
  check.call(await saves.save("manual",0) == Data.Status.ACTIVE and await saves.save_automatic() == Data.Status.ACTIVE,
   "active weekly order blocks both saves")
  var events := []
  session.weekly_resolved.connect(func(result, pay, xp): events.append([result,pay,xp]))
  var before: int = store.trace.count("primary")
  if outcome == Session.Outcome.SUCCESS:
   session.buy_item("apple",2)
   session.buy_item("bread")
   session.deliver_weekly()
  elif outcome == Session.Outcome.EXPIRED:
   session.buy_item("apple",2)
   session.advance_time(session.weekly_remaining-.01)
   check.call(session.weekly_active and session.weekly_remaining > 0.0,"still active just before deadline")
   session.balance = 0
   session.advance_time(.01)
  else:
   session.buy_slot()
  await adapter.save_result(session)
  var point: Dictionary = saves.query(1).point
  var result: Array = {Session.Outcome.SUCCESS:[outcome,23,9],Session.Outcome.EXPIRED:[outcome,0,-2],
   Session.Outcome.FAILURE:[outcome,0,-1]}[outcome]
  check.call(store.trace.count("primary") == before+1 and point.id != old.id and point.weekly_wait_ms == 180000
   and events == [result] and session.credit.total == 33 and not session.deliver_weekly()
   and not session.advance_time(0.0),"exactly one result and autosave even on simultaneous expiry and shortfall")
  var expected_count: int = {Session.Outcome.SUCCESS:0,Session.Outcome.EXPIRED:3,Session.Outcome.FAILURE:1}[outcome]
  var expected_xp: int = {Session.Outcome.SUCCESS:54,Session.Outcome.EXPIRED:43,Session.Outcome.FAILURE:0}[outcome]
  var deliveries := int(outcome == Session.Outcome.SUCCESS)
  check.call(point.get("weekly_deliveries",0) == deliveries and session.jobs_completed() == 3+deliveries,
   "profile counts one successful delivery and ignores expiry and failure")
  check.call(point.xp == expected_xp and point.inventory.items.size() == expected_count
   and session.inventory.units().all(func(unit): return not unit.protected and not unit.loaned),
   "penalty floor and retained unlocked products")
  session.advance_time(40)
  check.call(await saves.save("manual",40) == Data.Status.VALID,"save reduced weekly wait")
  var loaded := Data.service(store)
  check.call(loaded.load_point(1,"manual") == Data.Status.VALID and loaded.session.weekly_wait == 140.0
   and loaded.session.inventory.units().size() == expected_count and not loaded.session.mission_active,
   "manual wait and products reload")
  check.call(loaded.load_point(1,"auto") == Data.Status.VALID and loaded.session.weekly_wait == 180.0
   and loaded.session.jobs_completed() == 3+deliveries
   and loaded.session.inventory.units().all(func(unit): return not unit.protected),"restore auto and completed jobs")
  loaded.session.advance_time(179.99)
  loaded.session.offer_weekly()
  check.call(not loaded.session.accept_weekly(),"restored wait blocks at 179.99")
  loaded.session.advance_time(.01)
  loaded.session.offer_weekly()
  check.call(not loaded.session.weekly_offer.is_empty(),"restored wait ends at 180")
  var raw := Data.Format.encode(saves.query(1).data)
  for malformed in ["180001","-1","0","1.5"]:
   var invalid := raw.replace('"weekly_wait_ms":180000','"weekly_wait_ms":'+malformed)
   check.call(Data.Format.decode(invalid,1).status == Data.Status.INVALID,"reject malformed weekly wait")
 print("MIS-006 success, expiry and funds failure persist one result and an independent 180-second wait")
