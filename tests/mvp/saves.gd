extends RefCounted

const Saves = preload("res://scripts/mvp/storage/saves.gd")
const Format = Saves.Format
const Status = Format.Status

class Store:
 var data := {"primary":null,"backup":null,"candidate":null}
 var trace := []
 var stop := -1
 var after := false
 var truncate := false

 func exclusive(action: Callable, _unavailable: int) -> int:
  return action.call()

 func read() -> Dictionary:
  trace.append("read")
  return {} if trace.size() == stop else data.duplicate()

 func replace(key: String, previous: Variant, value: Variant) -> bool:
  trace.append("cleanup" if value == null else key)
  var fail := trace.size() == stop
  if data[key] != previous or (fail and not after):
   return false
  data[key] = value.left(40) if truncate and key == "candidate" else value
  return not fail

static func service(store: Store) -> Saves:
 var saves := Saves.new(true)
 saves.slots._stores[1] = store
 return saves

static func deliver(saves: Saves) -> void:
 saves.session.crossed(&"leave_home")
 saves.session.crossed(&"market")
 saves.session.accept()
 saves.session.deliver()

static func run(check: Callable) -> void:
 var store := Store.new()
 var saves := service(store)
 var draft := Format.new_game(1,"nico","Álex")
 check.call(await saves.start(draft) == Status.VALID,"create")
 check.call(await saves.save("manual",12) == Status.VALID,"manual")
 check.call(await saves.save("auto",15) == Status.VALID,"second auto")
 var records := store.data.duplicate()
 var legacy: Dictionary = Format.decode(records.primary,1).data
 for kind in Format.POINTS:
  legacy[kind].erase("usec")
  legacy[kind].erase("inventory")
  legacy[kind].erase("credit")
 legacy.manual.written = legacy.auto.written
 store.data.primary = Format.encode(legacy)
 check.call(saves.query(1).point == legacy.auto,"T01 compatibility and exact tie")
 legacy.manual.usec = 123456
 store.data.primary = Format.encode(legacy)
 check.call(saves.query(1).point == legacy.manual,"same-second manual")
 legacy.manual.usec = 1000000
 check.call(Format.encode(legacy).is_empty(),"invalid fractional time")
 store.data = records.duplicate()
 var before := saves.query(1,"auto")
 check.call(before.point.played == 15,"explicit auto")
 deliver(saves)
 store.trace.clear()
 check.call(await saves.save("auto",45) == Status.VALID,"resolved")
 var trace := store.trace.duplicate()
 check.call(trace == ["read","candidate","read","backup","read","primary","read","cleanup"],"write sequence")
 for step in trace.size():
  await interrupt(check,records,step+1,false)
  if trace[step] != "read":
   await interrupt(check,records,step+1,true)
 print("V2 interruption OK: ",trace," + lost acknowledgement after each change")
 var valid := store.data.duplicate()
 var latest := saves.query(1,"auto")
 check.call(latest.point.balance == 20 and latest.point.xp == 10,"result")
 check.call(Format.decode(valid.backup,1).data.auto == before.point,"previous auto")
 for key in ["primary","backup","candidate"]:
  for bad in ["{",valid.primary.replace('"version":2','"version":3')]:
   store.data = valid.duplicate()
   store.data[key] = bad
   var protected_data := store.data.duplicate()
   var reader := service(store)
   var status := reader.load_point(1)
   if key != "primary":
    check.call(status == Status.READ_ONLY and reader.session.completed,"usable with bad auxiliary")
   elif bad == "{":
    check.call(status == Status.RECOVERED and reader.played == 15,"truncated primary")
   else:
    check.call(status == Status.INCOMPATIBLE,"newer primary")
   check.call(await reader.save("auto",50) != Status.VALID and store.data == protected_data,"protected")
 store.data = valid.duplicate()
 store.data.primary = valid.primary.replace('"xp":10','"xp":110')
 var recovery := service(store)
 check.call(recovery.load_point(1,"manual") == Status.READ_ONLY and recovery.played == 12,"healthy sibling")
 check.call(recovery.load_point(1,"auto") == Status.RECOVERED and recovery.played == 15,"recover auto")
 store.data.backup = null
 check.call(recovery.load_point(1,"auto") == Status.INVALID and recovery.played == 15,"failed load preserves session")
 check.call(recovery.load_point(1,"manual") == Status.READ_ONLY,"sibling without backup")
 store.data.primary = "{"
 check.call(recovery.load_point(1) == Status.INVALID,"no copy")
 store.data = records.duplicate()
 store.truncate = true
 var corrupt := service(store)
 corrupt.load_point(1)
 check.call(await corrupt.save("auto",25) == Status.WRITE_FAILED and store.data.primary == records.primary,"reject truncated staging")
 var damaged := store.data.duplicate()
 check.call(await corrupt.retry() == Status.INVALID and store.data == damaged,"preserve unknown candidate")
 await initial_failures(check,draft)
 print("V2 recovery OK: siblings, protected records, first save and pending result")

static func interrupt(check: Callable, records: Dictionary, stop: int, after: bool) -> void:
 var store := Store.new()
 store.data = records.duplicate()
 var saves := service(store)
 saves.load_point(1,"auto")
 deliver(saves)
 store.trace.clear()
 store.stop = stop
 store.after = after
 var code := await saves.save("auto",45)
 check.call(code in [Status.UNAVAILABLE,Status.WRITE_FAILED] and saves.session_only,"no success on interruption")
 check.call(saves.session.balance == 20 and saves.session.xp == 10 and not saves.session.deliver(),"memory retained")
 var pending: Dictionary = saves._pending[0]
 store.stop = -1
 var reopened := service(store)
 var point := reopened.query(1,"auto")
 check.call(point.point == Format.decode(store.data.primary,1).data.auto,"no staged load")
 check.call(await saves.retry() == Status.VALID and not saves.session_only,"verified retry")
 var count := store.trace.size()
 check.call(await saves.retry() == Status.VALID and store.trace.size() == count,"retry once")
 check.call(store.data.candidate == null and store.data.primary == Format.encode(pending),"identical point")
 check.call(store.data.backup == records.primary,"previous valid point intact")
 for i in 3:
  check.call(reopened.load_point(1,"auto") == Status.VALID and not reopened.session.deliver(),"no replay")
  check.call(reopened.session.balance == 20 and reopened.session.xp == 10 and reopened.played == 45,"exact result")

static func initial_failures(check: Callable, draft: Dictionary) -> void:
 for step in range(1,9):
  var store := Store.new()
  var saves := service(store)
  store.stop = step
  check.call(await saves.start(draft) != Status.VALID and saves.session_only,"initial failure")
  store.stop = -1
  if store.data.primary == null:
   check.call(not service(store).query(1).has("point"),"no unpromoted first save")
  var original: Dictionary = saves._pending[0]
  deliver(saves)
  check.call(await saves.save("auto",45) == Status.VALID,"flush pending creation before result")
  check.call(store.data.backup == Format.encode(original) and saves.session.balance == 20,"original creation retained")
