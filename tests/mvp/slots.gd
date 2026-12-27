extends RefCounted

const Session = preload("res://scripts/mvp/session/session.gd")
const Browser = preload("res://scripts/mvp/storage/browser.gd")
const Slots = preload("res://scripts/mvp/storage/slots.gd")
const Format = Slots.Format
const Status = Format.Status

static func run(check: Callable, storage: GDScript) -> void:
 var slots := Slots.new(true)
 var personal := Slots.new(false)
 check.call(Browser.new(true).prefix == "ulg.mvp.qa.brisa-d1.auto." and Browser.new(false).prefix == "ulg.mvp.brisa-d1.auto.","D1 keys")
 check.call(slots._stores.keys() == [1,2,3],"exactly three slots")
 for slot in [1,2,3]:
  check.call(slots._stores[slot].prefix == "ulg.mvp.qa.slot-%d." % slot,"QA keys")
  check.call(personal._stores[slot].prefix == "ulg.mvp.slot-%d." % slot,"ordinary keys")
  slots._stores[slot] = storage.new()
  check.call(slots.read(slot).status == Status.EMPTY,"empty slot")
 for slot in [-1,0,4]:
  check.call(slots.read(slot).status == Status.INVALID and Format.new_game(slot,"nico","Ana").is_empty(),"invalid slot")
 for label in ["","  ","A\nB","a".repeat(19)]:
  check.call(Format.new_game(1,"nico",label).is_empty(),"invalid name")
 check.call(not Format.new_game(1,"nico","á".repeat(18)).is_empty(),"name limit")
 check.call(Format.new_game(1,"missing","Ana").is_empty(),"unknown model")
 var session := Session.new()
 var games := []
 for slot in [1,2,3]:
  var draft := Format.new_game(slot,"nico","Álex")
  check.call(draft.title == draft.name and Format.encode(draft).is_empty(),"draft")
  var game := Format.snapshot(draft,"auto",session,0)
  check.call(await slots.replace(slot,{},game) and slots.read(slot).data == game,"round trip")
  check.call(not await slots.replace(slot,{},game),"occupied")
  games.append(game)
 var first: Dictionary = games[0]
 check.call(first.game != games[1].game and first.auto.id != games[1].auto.id,"same model and name, distinct games")
 check.call(not await slots.replace(2,games[1],first),"wrong slot")
 check.call(not await slots.replace(1,first,Format.snapshot(Format.new_game(1,"nico","Álex"),"auto",session,0)),"different game")
 var manual := Format.snapshot(first,"manual",session,12)
 check.call(await slots.replace(1,first,manual) and manual.auto == first.auto and first.manual == null,"manual only")
 session.crossed(&"leave_home")
 session.crossed(&"market")
 session.accept()
 for kind in Format.POINTS:
  check.call(Format.snapshot(manual,kind,session,20).is_empty(),"no active delivery")
 session.deliver()
 var result := Format.snapshot(manual,"auto",session,45)
 check.call(result.manual == manual.manual and result.auto.completed == ["MIS-001"],"automatic only")
 check.call(not await slots.replace(1,first,result) and await slots.replace(1,manual,result),"reject stale write")
 var renamed := result.duplicate(true)
 renamed.title = "Mi barrio"
 check.call(await slots.replace(1,result,renamed) and slots.read(1).data == renamed and renamed.name == "Álex","independent title")
 var dropped := renamed.duplicate(true)
 dropped.manual = null
 check.call(not await slots.replace(1,renamed,dropped),"preserve the manual point")
 var both := Format.snapshot(Format.snapshot(renamed,"auto",session,50),"manual",session,55)
 check.call(not await slots.replace(1,renamed,both) and slots.read(1).data == renamed,"one point per update")
 check.call(Format.snapshot(renamed,"other",session,60).is_empty(),"unknown point kind")
 check.call(Format.snapshot(renamed,"auto",session,-1).is_empty(),"negative play time")
 for slot in [2,3]:
  check.call(slots.read(slot).data == games[slot-1],"other slot unchanged")
 var loaded := Session.new()
 loaded.restore(slots.read(1).data.manual)
 check.call(not loaded.completed and loaded.balance == 0,"restore manual start")
 loaded.restore(slots.read(1).data.auto)
 check.call(loaded.completed and loaded.balance == 20 and loaded.xp == 10 and not loaded.deliver(),"restore result once")
 await management(check,slots,renamed)
 await invalid_cases(check,slots,renamed)
 print("V2 OK: 3 slots, identities, independent points, invalid and protected data")

static func management(check: Callable, slots: Slots, game: Dictionary) -> void:
 var store = slots._stores[1]
 var original: Dictionary = store.data.duplicate()
 var other: Dictionary = slots._stores[2].data.duplicate()
 var view := slots.snapshot(1)
 for title in ["","a".repeat(65)]:
  check.call(await slots.rename(view,title) == Status.INVALID and store.data == original,"reject title")
 store.data.candidate = original.primary
 var changed: Dictionary = store.data.duplicate()
 check.call(await slots.rename(view,"Nuevo") == Status.CONFLICT,"stale rename")
 check.call(await slots.erase(view) == Status.CONFLICT and store.data == changed,"stale erase")
 for key in ["candidate","backup","primary"]:
  store.data = changed.duplicate()
  store.fail = key
  check.call(await slots.erase(slots.snapshot(1)) == Status.WRITE_FAILED and store.data.primary == original.primary,"failed delete "+key)
 store.fail = ""
 store.data = changed.duplicate()
 check.call(await slots.erase(slots.snapshot(1)) == Status.VALID and slots.read(1).status == Status.EMPTY,"verified delete")
 check.call(await slots.erase(view) == Status.CONFLICT and slots._stores[2].data == other,"no double delete")
 store.data = original.duplicate()
 store.fail = "primary"
 check.call(await slots.rename(view,"Nuevo") == Status.WRITE_FAILED and slots.read(1).data == game,"failed rename")
 store.data = original.duplicate()
 store.fail = ""
 var expected := game.duplicate(true)
 expected.title = "Á".repeat(64)
 check.call(await slots.rename(view,expected.title) == Status.VALID and slots.read(1).data == expected,"only title changed")
 store.data = original

static func invalid_cases(check: Callable, slots: Slots, game: Dictionary) -> void:
 var raw := Format.encode(game)
 var store = slots._stores[1]
 var future := raw.replace('"version":2','"version":3')
 var invalid := ["","{",raw.left(-1),"x".repeat(4097),raw.replace('"slot":1','"slot":1.0'),
  raw.replace("Mi barrio","a".repeat(65)),raw.replace('"played":45','"played":253402300800'),
  raw.replace('"version":2','"version":"2"'),raw.replace('"played":45','"played":45.5')]
 var header := {"name":false,"model":"missing","game":"x".repeat(32),"title":" ","slot":2,
  "manual":[],"auto":7,"extra":1}
 for field in header:
  var bad := game.duplicate(true)
  bad[field] = header[field]
  invalid.append(JSON.stringify(bad))
 var fields := {"id":game.manual.id,"game":game.manual.id,"kind":"manual","written":0,"played":-1,
  "district":"other","home":"shop","date":"2027-02-29","minutes":1440,"capacity":11,"xp":"10",
  "balance":-1,"completed":["MIS-002"],"parcel":true}
 for field in fields:
  var bad := game.duplicate(true)
  bad.auto[field] = fields[field]
  invalid.append(JSON.stringify(bad))
 for bad in invalid:
  store.data.primary = bad
  check.call(slots.read(1).status == Status.INVALID and not await slots.replace(1,{},game),"invalid slot protected")
  check.call(store.data.primary == bad,"invalid bytes preserved")
 for key in ["primary","backup","candidate"]:
  store.data = {"primary":raw,"backup":null,"candidate":null}
  store.data[key] = future
  var before: Dictionary = store.data.duplicate()
  check.call(slots.read(1).status == Status.INCOMPATIBLE and not await slots.replace(1,game,game),"unknown "+key)
  check.call(store.data == before and slots.read(2).status == Status.VALID,"protected and isolated")
 store.data = {"primary":null,"backup":raw,"candidate":null}
 check.call(slots.read(1).status == Status.INVALID and not await slots.replace(1,{},game),"orphaned copy")
 store.fail = "read"
 check.call(slots.read(1).status == Status.UNAVAILABLE and not await slots.replace(1,{},game),"inaccessible store")
