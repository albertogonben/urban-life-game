extends RefCounted

const Session = preload("res://scripts/mvp/session/session.gd")
const Urgent = Session.Urgent
const Data = preload("res://tests/mvp/saves.gd")
const MailTrial = preload("res://tests/mvp/mail.gd")

static func set_offer(session: Session, points: Array) -> void:
 session.urgent_offer = points.duplicate()
 session.urgent_quote = Urgent.quote(points)

static func rules(check: Callable) -> void:
 var quotes := [{"seconds":219,"pay":32,"xp":12},{"seconds":313,"pay":44,"xp":16},
  {"seconds":382,"pay":52,"xp":19}]
 for count in [2,3,4]:
  var circuit := Urgent.POINTS.slice(0,count)
  check.call(Urgent.quote(circuit) == quotes[count-2],"measured circuit quote")
  circuit.reverse()
  check.call(Urgent.quote(circuit) == quotes[count-2],"quote independent of offer order")
 var session := Session.new()
 session.offer_urgent()
 check.call(session.urgent_offer.is_empty() and not session.accept_urgent(),"urgent locked during tutorial")
 MailTrial.after_tutorial(session)
 var counts := {}
 for i in 64:
  session.offer_urgent()
  var offered := session.urgent_offer.duplicate()
  session.offer_urgent()
  check.call(offered == session.urgent_offer and offered.all(func(id): return Urgent.POINTS.has(id) and offered.count(id) == 1),
   "stable, distinct stops")
  counts[offered.size()] = true
  session.urgent_offer.clear()
 check.call(counts.size() == 3 and counts.has_all([2,3,4]),"random urgent counts")
 for count in [2,3,4]:
  session = Session.new()
  MailTrial.after_tutorial(session)
  session.minutes = 359
  var points := Urgent.POINTS.slice(0,count)
  set_offer(session,points)
  var pay: int = session.urgent_quote.pay+session.urgent_night_bonus()
  var xp: int = session.urgent_quote.xp
  var seconds: int = session.urgent_quote.seconds
  check.call(session.inventory.receive("water",session.capacity),"fill backpack")
  var personal := session.inventory.units()
  session.mail_wait = 50.0
  session.mail_offer = &"neighbor"
  check.call(session.accept_urgent() and not session.accept_urgent() and session.urgent_remaining == seconds
   and session.urgent_total == count and session.free_slots == 0 and session.balance == 0,"accept with full backpack during mail wait")
  check.call(not session.collect_urgent(points[0]) and session.inventory.units() == personal
   and session.urgent_pending == points and not session.deliver_urgent(),"blocked pickup preserves bag and belongings")
  session.advance_time(50.0)
  check.call(session.minutes > 360 and session.mail_wait == 0.0 and not session.accept_mail(),"dawn and one active job")
  points.reverse()
  for id in points:
   check.call(session.inventory.remove(personal.pop_back().id,"consume"),"free a slot")
   check.call(session.collect_urgent(id) and not session.collect_urgent(id),"one pickup in any order")
   var bag: Dictionary = session.inventory.units().back()
   check.call(bag.item == "bag" and bag.loaned and bag.protected and not session.inventory.remove(bag.id,"discard"),"protected bag")
  check.call(session.deliver_urgent() and not session.deliver_urgent() and session.inventory.units() == personal
   and session.balance == pay and session.xp == 45+xp and session.urgent_wait == 120.0
   and session.jobs_completed() == 4,"one quoted payment and completed job across dawn")
  var snapshot := Data.Format.snapshot(Data.Format.new_game(1,"nico","Álex"),"auto",session,50)
  var decoded := Data.Format.decode(Data.Format.encode(snapshot),1)
  check.call(decoded.status == Data.Status.VALID and decoded.data.auto.urgent_deliveries == 1,
   "urgent delivery count survives snapshot decoding")
  session.offer_urgent()
  check.call(session.urgent_offer.is_empty() and not session.accept_urgent() and session.accept_mail(),"mail available during urgent wait")
  session.advance_time(119.99)
  check.call(session.urgent_wait > 0.0 and not session.accept_urgent(),"wait before 120 seconds")
  session.advance_time(.01)
  session.offer_urgent()
  check.call(session.urgent_wait == 0.0 and session.urgent_offer.is_empty() and not session.accept_urgent(),"mail still blocks acceptance after wait")
  check.call(session.deliver_mail(&"neighbor") and session.mail_wait == 90.0,"mail still resolves")
  session.offer_urgent()
  check.call(not session.urgent_offer.is_empty() and session.accept_urgent(),"urgent repeats after wait")
 print("MIS-005 full backpack, 2–4 bags, frozen night quote, single reward and independent waits OK")

static func storage(check: Callable) -> void:
 for collected_all in [false,true]:
  var store := Data.Store.new()
  var saves := Data.service(store)
  await saves.start(Data.Format.new_game(1,"nico","Álex"))
  var session := saves.session
  MailTrial.after_tutorial(session)
  session.xp = 1 if collected_all else 45
  session.inventory.receive("water",2)
  var personal := session.inventory.units()
  await saves.save_automatic()
  var adapter := preload("res://scripts/mvp/storage/game_autosave.gd").new(saves)
  var old: Dictionary = saves.query(1).point
  var points := Urgent.POINTS.slice(0,2)
  set_offer(session,points)
  check.call(not old.has("urgent_wait_ms") and session.accept_urgent(),"v2 pre-urgent point")
  session.collect_urgent(points[0])
  if collected_all:
   session.collect_urgent(points[1])
  check.call(await saves.save("manual",0) == Data.Status.ACTIVE and await saves.save_automatic() == Data.Status.ACTIVE,
   "active urgent attempt does not change saves")
  session.advance_time(session.urgent_remaining-.01)
  check.call(session.urgent_remaining > 0.0 and session.mission_active,"active just before deadline")
  var before: int = store.trace.count("primary")
  check.call(session.advance_time(.01) and not session.deliver_urgent() and not session.collect_urgent(points[1]),"expires at deadline even with all bags")
  await adapter.save_result(session)
  var point: Dictionary = saves.query(1).point
  check.call(store.trace.count("primary") == before+1 and point.id != old.id and point.urgent_wait_ms == 120000
   and session.inventory.units() == personal and point.inventory.items.size() == 2 and point.balance == 0
   and point.xp == (0 if collected_all else 43) and not point.has("urgent_deliveries")
   and session.jobs_completed() == 3,"expiry autosave preserves personal goods and does not count as a completed job")
  session.advance_time(40.0)
  check.call(await saves.save("manual",40) == Data.Status.VALID,"save reduced urgent wait")
  var loaded := Data.service(store)
  check.call(loaded.load_point(1,"manual") == Data.Status.VALID and loaded.session.urgent_wait == 80.0
   and loaded.session.urgent_pending.is_empty() and not loaded.session.mission_active,"manual wait reload")
  check.call(loaded.load_point(1,"auto") == Data.Status.VALID and loaded.session.urgent_wait == 120.0,"independent auto reload")
  var raw := Data.Format.encode(saves.query(1).data)
  for malformed in ["120001","-1","0","1.5"]:
   var invalid := raw.replace('"urgent_wait_ms":120000','"urgent_wait_ms":'+malformed)
   check.call(Data.Format.decode(invalid,1).status == Data.Status.INVALID,"reject malformed urgent wait")
 print("MIS-005 deadline after partial/full pickup, XP floor, compatible storage and reload OK")
