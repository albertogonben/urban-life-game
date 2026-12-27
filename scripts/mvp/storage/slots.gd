extends RefCounted

const Browser = preload("res://scripts/mvp/storage/browser.gd")
const Format = preload("res://scripts/mvp/storage/slot_v2.gd")
const Status = Format.Status

var _stores := {}

func _init(qa: bool) -> void:
 for slot in Format.SLOTS:
  var store := Browser.new(qa)
  store.prefix = Browser.namespace_prefix(qa) + "slot-%d." % slot
  _stores[slot] = store

func read(slot: int) -> Dictionary:
 if slot not in Format.SLOTS:
  return {"status":Status.INVALID}
 return _inspect(slot,_stores[slot].read())

# Keep all three exact values until the user confirms an operation. Even a
# change confined to a backup or an unfinished write invalidates the prompt.
func snapshot(slot: int) -> Dictionary:
 if slot not in Format.SLOTS:
  return {"status":Status.INVALID}
 var records: Dictionary = _stores[slot].read()
 var view := _inspect(slot,records)
 view.slot = slot
 view.records = records
 return view

func rename(view: Dictionary, title: String) -> int:
 if view.status != Status.VALID:
  return Status.READ_ONLY
 var next: Dictionary = view.data.duplicate(true)
 next.title = title
 return await commit(view.slot,view.data,next,false,null,view.records)

func erase(view: Dictionary) -> int:
 if view.get("slot") not in Format.SLOTS or view.status in [Status.EMPTY,Status.UNAVAILABLE]:
  return Status.INVALID
 var store = _stores[view.slot]
 return await store.exclusive(_erase_locked.bind(store,view.records.duplicate()),Status.UNAVAILABLE)

func _erase_locked(store, expected: Dictionary) -> int:
 var current: Dictionary = store.read()
 if current.is_empty():
  return Status.UNAVAILABLE
 if current != expected:
  return Status.CONFLICT
 # Remove the playable document last. A failed cleanup must never turn a
 # backup into the current game or report success with leftover data.
 for key in ["candidate","backup","primary"]:
  if expected[key] == null:
   continue
  if not store.replace(key,expected[key],null):
   return Status.WRITE_FAILED
  expected[key] = null
  if store.read() != expected:
   return Status.WRITE_FAILED
 return Status.VALID

# Only VALID and EMPTY are writable. A damaged slot can still expose usable
# points for read-only play. Never load a candidate, even after a crash.
func _inspect(slot: int, records: Dictionary) -> Dictionary:
 if not records.has_all(["primary","backup","candidate"]):
  return {"status":Status.UNAVAILABLE}
 var current := Format.decode(records.primary,slot)
 var backup := Format.decode(records.backup,slot)
 var candidate := Format.decode(records.candidate,slot)
 if current.status == Status.INCOMPATIBLE:
  return current
 var game: Dictionary = current.get("data",{})
 if current.status == Status.INVALID:
  game = Format.salvage(records.primary,slot)
 var status: int = current.status
 for other in [backup,candidate]:
  if other.status == Status.INCOMPATIBLE:
   status = Status.INCOMPATIBLE
  elif other.status != Status.EMPTY and status != Status.INCOMPATIBLE:
   if other.status != Status.VALID or game.is_empty() or not _same_game(game,other.data):
    status = Status.INVALID
 var recovered := []
 if current.status == Status.VALID and backup.status == Status.VALID and _same_game(game,backup.data):
  for kind in Format.POINTS:
   if game[kind] == null and backup.data[kind] != null:
    current.status = Status.INVALID
    if status == Status.VALID:
     status = Status.INVALID
 if current.status in [Status.INVALID,Status.EMPTY]:
  var copy: Dictionary = backup.get("data",{})
  if backup.status == Status.INVALID:
   copy = Format.salvage(records.backup,slot)
  if not copy.is_empty() and (game.is_empty() or _same_game(game,copy)):
   if game.is_empty():
    game = copy.duplicate(true)
    game.manual = null
    game.auto = null
   for kind in Format.POINTS:
    if game[kind] == null and copy[kind] != null:
     game[kind] = copy[kind]
     recovered.append(kind)
 var result := {"status":status,"recovered":recovered}
 if not Format.encode(game).is_empty():
  result.data = game
 return result

func _same_game(a: Dictionary, b: Dictionary) -> bool:
 return a.game == b.game and a.model == b.model and a.name == b.name

# A title change leaves both points untouched. A save changes exactly one.
func _change(expected: Dictionary, next: Dictionary) -> String:
 if not expected.is_empty() and (Format.encode(expected).is_empty() or expected.slot != next.slot or not _same_game(expected,next)):
  return ""
 var change := "title" if not expected.is_empty() and expected.title != next.title else ""
 for kind in Format.POINTS:
  if expected.get(kind) == next[kind]:
   continue
  if change != "" or next[kind] == null:
   return ""
  change = kind
 return change

func replace(slot: int, expected: Dictionary, next: Dictionary) -> bool:
 return await commit(slot,expected,next) == Status.VALID

func commit(slot: int, expected: Dictionary, next: Dictionary, retry := false, session: Format.Session = null, seen := {}) -> int:
 if Format.encode(next).is_empty() or next.slot != slot:
  return Status.INVALID
 var change := _change(expected,next)
 if change.is_empty():
  return Status.INVALID
 var action := _promote.bind(slot,expected.duplicate(true),next.duplicate(true),change,retry,session,seen.duplicate())
 return await _stores[slot].exclusive(action,Status.UNAVAILABLE)

func _promote(slot: int, expected: Dictionary, next: Dictionary, change: String, retry: bool, session: Format.Session, seen: Dictionary) -> int:
 # The lock is asynchronous. A mission may have started while waiting.
 if session and session.mission_active:
  return Status.ACTIVE
 var store = _stores[slot]
 var raw := Format.encode(next)
 var records: Dictionary = store.read()
 var current := _inspect(slot,records)
 if current.status == Status.UNAVAILABLE:
  return Status.UNAVAILABLE
 if not seen.is_empty() and records != seen:
  return Status.CONFLICT
 # A retry may find its own staged creation or an already promoted point.
 var staged: bool = records.candidate == raw
 var creating: bool = expected.is_empty() and records.primary == null and records.backup == null
 if current.status not in [Status.EMPTY,Status.VALID] and not (creating and staged):
  return current.status
 var promoted: bool = retry and records.primary == raw
 if not promoted and not creating and current.get("data") != expected:
  return Status.CONFLICT
 if not promoted:
  if not staged and not store.replace("candidate",records.candidate,raw):
   return Status.WRITE_FAILED
  records.candidate = raw
  var check: Dictionary = store.read()
  if check != records or Format.decode(check.candidate,slot).get("data") != next:
   return Status.WRITE_FAILED
 var backup := Format.decode(records.backup,slot)
 var copy: Dictionary = backup.get("data",expected).duplicate(true)
 # Before replacement preserve just this point, never rotate its sibling.
 # Seed a first copy only AFTER promotion: no uncommitted point can be loaded.
 var seed: bool = change != "title" and expected.get(change) == null
 if change != "title" and not seed:
  copy[change] = expected[change]
 if not seed and not _keep_copy(store,records,copy):
  return Status.WRITE_FAILED
 if not promoted:
  if store.read() != records or not store.replace("primary",records.primary,raw):
   return Status.WRITE_FAILED
  records.primary = raw
 if seed:
  if copy.is_empty():
   copy = next.duplicate(true)
  copy[change] = next[change]
  if not _keep_copy(store,records,copy):
   return Status.WRITE_FAILED
 var verified: Dictionary = store.read()
 if verified != records or Format.decode(verified.primary,slot).get("data") != next:
  return Status.WRITE_FAILED
 if records.candidate == raw and not store.replace("candidate",raw,null):
  return Status.WRITE_FAILED
 return Status.VALID

func _keep_copy(store, records: Dictionary, copy: Dictionary) -> bool:
 var raw := Format.encode(copy)
 if raw.is_empty():
  return false
 if raw != records.backup:
  if not store.replace("backup",records.backup,raw):
   return false
  records.backup = raw
 return true
