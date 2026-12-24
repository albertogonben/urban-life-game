extends RefCounted

const Migration = preload("res://scripts/mvp/storage/migration.gd")
const Cases = preload("res://tests/mvp/saves.gd")
const Format = Migration.Format
const Status = Format.Status

static func fixture(done: bool) -> Migration:
 var m := Migration.new(true)
 m._source = Cases.Store.new()
 m._journal = Cases.Store.new()
 for slot in Format.SLOTS:
  m.slots._stores[slot] = Cases.Store.new()
 var state := Cases.Saves.new(true)
 if done:
  Cases.deliver(state)
 m._source.data.primary = Migration.Checkpoint.encode(state.session)
 return m

static func reopen(m: Migration) -> Migration:
 var other := Migration.new(true)
 other._source = m._source
 other._journal = m._journal
 other.slots = m.slots
 return other

static func run(check: Callable) -> void:
 for done in [true,false]:
  for model in ["nico","diego"]:
   var m := fixture(done)
   var source: Dictionary = m._source.data.duplicate()
   var offer := m.inspect()
   check.call(offer.status == Status.CONFIRM and offer.free == [1,2,3],"voluntary migration")
   m.cancel()
   check.call(await m.confirm(2,model,"Álex") == Status.INVALID,"cancel")
   m.inspect()
   for pair in [["lu_arantes","Lu"],["","Ana"],[model,""],[model,"   "],[model,"a".repeat(19)]]:
    check.call(await m.confirm(2,pair[0],pair[1]) == Status.INVALID,"require valid choice")
   check.call(m._journal.data.candidate == null and m.slots.read(2).status == Status.EMPTY,"no provisional writes")
   check.call(await m.confirm(2,model,"Álex") == Status.VALID,"migrate")
   var game: Dictionary = m.slots.read(2).data
   check.call(game.name == "Álex" and game.title == game.name and game.model == model,"choice")
   check.call(game.manual == null and game.auto.played == 0 and game.auto.usec == 0,"initial point")
   for key in ["written","date","minutes","balance","xp","capacity","completed"]:
    check.call(game.auto[key] == offer.point[key],"exact "+key)
   check.call(game.auto.home == "studio" and game.auto.district == "brisa","home")
   var service := Cases.Saves.new(true)
   service.slots = m.slots
   for i in 3:
    check.call(service.load_point(2) == Status.VALID,"load converted")
    var s := service.session
    check.call(s.completed == done and not s.has_package and not s.deliver(),"restore without delivery")
    check.call(s.shopping_unlocked == done and s.mis002_unlocked == done and s.free_slots == 10,"unlock")
    check.call(s.balance == offer.point.balance and s.xp == offer.point.xp,"no duplicate reward")
   check.call(reopen(m).inspect().status == Status.MIGRATED and m._source.data == source,"single migration")
   check.call(await m.confirm(1,"nico","Otro") == Status.MIGRATED,"stale confirmation")
   var legacy := Format.encode(game).replace('"model":"'+model+'"','"model":"lu_arantes"')
   check.call(Format.decode(legacy,2).status == Status.VALID,"read T01/T02")
 print("D1 migration OK: both states x both models, cancellation, exact progress, repeated loads")
 await protected_cases(check)
 await interruptions(check)

static func protected_cases(check: Callable) -> void:
 var m := fixture(true)
 var raw: String = m._source.data.primary
 m._source.data.primary = null
 m._source.data.candidate = raw
 check.call(m.inspect().status == Status.EMPTY,"ignore uncommitted D1")
 m._source.data.candidate = null
 for bad in ["{",raw.replace('"xp":10','"xp":9'),raw.replace("lu_arantes","nico")]:
  m._source.data.primary = bad
  check.call(m.inspect().status == Status.INVALID,"bad D1")
 m._source.data.backup = raw
 for key in ["primary","backup","candidate"]:
  var before: Dictionary = m._source.data.duplicate()
  m._source.data[key] = raw.replace('"version":1','"version":2')
  check.call(m.inspect().status == Status.INCOMPATIBLE,"later D1 "+key)
  check.call(await m.confirm(1,"nico","Paz") == Status.INCOMPATIBLE,"protect future save")
  m._source.data = before
 m._source.data.primary = "{"
 var original: Dictionary = m._source.data.duplicate()
 check.call(m.inspect().status == Status.RECOVERED,"fallback")
 m._source.data.primary = fixture(false)._source.data.primary
 check.call(await m.confirm(1,"nico","Paz") == Status.CONFLICT,"stale D1")
 m._source.data = original.duplicate()
 m.slots._stores[1].data.candidate = "{"
 m.slots._stores[2].data.backup = raw
 check.call(m.inspect().free == [3],"protect orphan records")
 check.call(await m.confirm(2,"nico","Paz") == Status.CONFLICT,"occupied")
 var other := Format.snapshot(Format.new_game(3,"diego","Sol"),"auto",Format.Session.new(),0)
 m.slots._stores[3].data.primary = Format.encode(other)
 check.call(await m.confirm(3,"nico","Paz") == Status.FULL,"last slot taken before confirmation")
 check.call(m.inspect().status == Status.FULL and m.slots.read(3).data == other,"no space")
 m.slots._stores[3].data.primary = null
 m.inspect()
 check.call(await m.confirm(3,"diego","Paz") == Status.VALID,"recover from backup")
 check.call(m.slots.read(3).data.auto.balance == 20 and m._source.data == original,"untouched D1")
 check.call(m.slots._stores[1].data.candidate == "{" and m.slots._stores[2].data.backup == raw,"untouched slots")
 m = fixture(false)
 m._journal.data.primary = "unknown"
 check.call(m.inspect().status == Status.INVALID,"unknown receipt")
 m._journal.data.primary = null
 m._source.stop = 1
 check.call(m.inspect().status == Status.UNAVAILABLE,"denied D1")
 m = fixture(false)
 for slot in Format.SLOTS:
  var draft := Format.new_game(slot,"nico","Sol")
  check.call(await m.slots.replace(slot,{},Format.snapshot(draft,"auto",Format.Session.new(),0)),"fill slot")
 check.call(m.inspect().status == Status.FULL and await m.confirm(1,"nico","Ana") == Status.FULL,"all three occupied")
 for slot in Format.SLOTS:
  check.call(m.slots.read(slot).data.name == "Sol","no replacement")
 check.call(m._journal.data.primary == null and m._journal.data.candidate == null,"full leaves no intent")
 m = fixture(false)
 m.inspect()
 m.slots._stores[1].stop = 4
 check.call(await m.confirm(1,"nico","Ana") == Status.WRITE_FAILED,"interrupted candidate")
 var intent: String = m._journal.data.candidate
 m.cancel()
 check.call(m.inspect().status == Status.PENDING,"closing does not discard confirmed intent")
 check.call(await m.confirm(1,"nico","Ana") == Status.VALID and m.slots._stores[1].data.primary == intent,"retry in place")
 print("D1 protection OK: backup, invalid, future, stale, unavailable and full slots")

static func interruptions(check: Callable) -> void:
 # Derive cuts from the real read/write sequence, including final verification.
 var baseline := fixture(true)
 baseline.inspect()
 check.call(await baseline.confirm(1,"nico","Ana") == Status.VALID,"control")
 var count := 0
 for journal in [false,true]:
  var trace: Array = baseline._journal.trace if journal else baseline.slots._stores[1].trace
  for i in range(1,trace.size()):
   for after in [false,true]:
    if after and trace[i] == "read":
     continue
    var m := fixture(true)
    var store = m._journal if journal else m.slots._stores[1]
    var source: Dictionary = m._source.data.duplicate()
    m.inspect()
    store.stop = i+1
    store.after = after
    var status := await m.confirm(1,"nico","Ana")
    var slot = m.slots._stores[1]
    if m._journal.data.primary != null:
     check.call(slot.data.primary != null and slot.data.primary == slot.data.backup and slot.data.candidate == null,"verified before receipt")
    else:
     check.call(status != Status.VALID,"no premature success")
    var intent = m._journal.data.candidate
    store.stop = -1
    var retry := reopen(m)
    var offer := retry.inspect()
    if offer.status != Status.MIGRATED:
     if intent != null:
      check.call(offer.status == Status.PENDING,"resume pending")
      check.call(await retry.confirm(2,"diego","Ana") == Status.CONFLICT,"no second pending destination")
     check.call(await retry.confirm(1,"nico","Ana") == Status.VALID,"safe retry")
    if intent != null:
     check.call(slot.data.primary == intent,"same IDs after reopening")
    check.call(reopen(m).inspect().status == Status.MIGRATED and m._source.data == source,"durable receipt")
    check.call(slot.data.primary == slot.data.backup and slot.data.candidate == null,"verified copy")
    check.call(m.slots.read(2).status == Status.EMPTY and m.slots.read(3).status == Status.EMPTY,"no duplicates")
    count += 1
 print("D1 interruption OK: ",count," cuts including lost acknowledgements, retry after reopen")
