extends RefCounted

const Session = preload("res://scripts/mvp/session/session.gd")
const Data = preload("res://tests/mvp/saves.gd")
const ListTrial = preload("res://tests/mvp/list_mission.gd")

static func after_tutorial(session: Session) -> void:
 ListTrial.after_boxes(session)
 session.inventory.receive("bread",1)
 session.inventory.receive("milk",1)
 session.accept_list()
 session.deliver_list()
 session.balance = 0

static func rules(check: Callable) -> void:
 var session := Session.new()
 check.call(session.offer_mail() == &"" and not session.accept_mail(),"mail locked during tutorial")
 after_tutorial(session)
 var offered := session.offer_mail()
 check.call(Session.MAIL_METRES.has(offered) and session.offer_mail() == offered,"stable eligible offer")
 check.call(session.inventory.receive("water",session.capacity),"fill backpack")
 check.call(not session.accept_mail() and session.offer_mail() == offered and not session.mission_active,
  "full backpack keeps offer")
 check.call(session.inventory.remove(session.inventory.units().back().id,"discard"),"free one slot")
 check.call(session.begin_mission() and session.offer_mail() == &"" and not session.accept_mail(),
  "one active mission")
 session.finish_mission(Session.Outcome.FAILURE)
 check.call(session.offer_mail() == offered and session.accept_mail() and not session.accept_mail(),
  "accept once at zero balance")
 var envelope: Dictionary = session.inventory.units().back()
 check.call(envelope.item == "envelope" and envelope.loaned and envelope.protected and session.free_slots == 0
  and not session.inventory.remove(envelope.id,"discard") and not session.inventory.remove(envelope.id,"consume"),
  "one protected envelope")
 check.call(not session.deliver_mail(&"courier") and not session.deliver_mail(&"merchant"),
  "wrong recipient")
 var pay := session.mail_reward
 session.advance_time(3601.0)
 check.call(session.mission_active and session.deliver_mail(offered) and not session.deliver_mail(offered),
  "no deadline and one payment")
 check.call(session.balance == pay and session.xp == 50 and session.free_slots == 1
  and session.mail_wait == 90.0 and session.mail_deliveries == 1,"reward, XP, slot and separate wait")
 session.advance_time(40.0)
 check.call(session.mail_wait == 50.0 and session.offer_mail() == &"" and not session.accept_mail(),"return counts")
 check.call(session.begin_mission() and session.finish_mission(Session.Outcome.FAILURE),"wait only blocks mail")
 session.advance_time(49.99)
 check.call(session.offer_mail() == &"","wait before expiry")
 session.advance_time(.01)
 check.call(session.offer_mail() != &"" and session.mail_offer != offered,"new destination after wait")
 for quotation in [[359,15,3],[360,12,0],[1319,12,0],[1320,15,3]]:
  session = Session.new()
  after_tutorial(session)
  session.minutes = quotation[0]
  session.mail_offer = &"olmos_mailbox"
  check.call(session.mail_night_bonus() == quotation[2] and session.accept_mail(),"quote at %d" % quotation[0])
  session.advance_time(5.0)
  check.call(session.deliver_mail(&"olmos_mailbox") and session.balance == quotation[1] and session.xp == 50,
   "locked reward at %d" % quotation[0])
 print("MIS-004 availability, offers, backpack, recipients, reward boundaries and wait OK")

static func storage(check: Callable) -> void:
 var store := Data.Store.new()
 var saves := Data.service(store)
 await saves.start(Data.Format.new_game(1,"nico","Álex"))
 after_tutorial(saves.session)
 await saves.save_automatic()
 var adapter := preload("res://scripts/mvp/storage/game_autosave.gd").new(saves)
 var session := saves.session
 # The first collection minute crosses during this delivery, then uses its pay.
 var due := session.clock_minute()+1
 check.call(session.credit.open_loan(10,session.xp,due-Session.Credit.COLLECTION_MINUTES,false),"mail bank fixture")
 session.mail_offer = &"pond_mailbox"
 check.call(session.accept_mail(),"start mail for storage")
 var previous := saves.query(1)
 var before: int = store.trace.count("primary")
 check.call(await saves.save("manual",0) == Data.Status.ACTIVE and await saves.save_automatic() == Data.Status.ACTIVE,
  "both saves blocked with envelope")
 session.advance_time(2.5)
 check.call(session.credit.total == 11 and session.balance == 0,"bank waits for mail")
 check.call(store.trace.count("primary") == before and saves.query(1) == previous,"active mission leaves points intact")
 check.call(session.deliver_mail(&"pond_mailbox"),"deliver for storage")
 await adapter.save_result(session)
 var saved: Dictionary = saves.query(1)
 check.call(store.trace.count("primary") == before+1 and saved.point.mail.wait_ms == 90000 and saved.point.mail.deliveries == 1
  and saved.point.mail.last == "pond_mailbox" and saved.point.balance == 5 and saved.point.xp == 50
  and saved.point.credit.loans.is_empty() and saved.point.inventory.items.is_empty(),"one atomic autosave after bank")
 session.advance_time(40.0)
 check.call(await saves.save("manual",40) == Data.Status.VALID,"save remaining wait")
 var loaded := Data.service(store)
 check.call(loaded.load_point(1,"manual") == Data.Status.VALID,"load manual mail")
 session = loaded.session
 check.call(session.mail_wait == 50.0 and session.last_mail_destination == &"pond_mailbox"
  and session.balance == 5 and session.xp == 50 and not session.mission_active
  and not session.deliver_mail(&"pond_mailbox"),"restored wait, reward and no replay")
 check.call(saves.query(1,"auto").point == saved.point,"independent auto")
 session.advance_time(50.0)
 check.call(session.offer_mail() != &"" and session.mail_offer != &"pond_mailbox","exclude saved recipient")
 var raw := Data.Format.encode(saved.data)
 for invalid in [raw.replace('"wait_ms":90000','"wait_ms":90001'),
  raw.replace('"last":"pond_mailbox"','"last":"courier"'),raw.replace('"deliveries":1','"deliveries":0')]:
  check.call(Data.Format.decode(invalid,1).status == Data.Status.INVALID,"reject malformed mail")
 print("MIS-004 v2 autosave, deferred bank collection, manual wait and reload OK")
