extends RefCounted

const Checkpoint = preload("res://scripts/mvp/storage/checkpoint.gd")
const Slots = preload("res://scripts/mvp/storage/slots.gd")
const Browser = Slots.Browser
const Format = Slots.Format
const Status = Format.Status

var slots: Slots
var _source
var _journal
var _offer := {}
var _busy := false

func _init(qa: bool) -> void:
 slots = Slots.new(qa)
 _source = Browser.new(qa)
 _journal = Browser.new(qa)
 _journal.prefix = Browser.namespace_prefix(qa) + "migration-d1."

# Inspection never starts D1 or writes a save. Only the single D1 lineage
# can be recovered, even if its primary later falls back to its backup.
func inspect() -> Dictionary:
 if _busy:
  return {"status":Status.BUSY}
 _offer = _inspect()
 return _offer.duplicate(true)

func cancel() -> void:
 _offer = {}

func _inspect() -> Dictionary:
 var log: Dictionary = _journal.read()
 if log.is_empty():
  return {"status":Status.UNAVAILABLE}
 if log.backup != null:
  return {"status":Status.INVALID}
 if log.primary != null:
  return {"status":Status.MIGRATED if Format._valid_id(log.primary) else Status.INVALID}
 var source := _legacy()
 if not source.has("point"):
  return source
 if log.candidate != null:
  # Resume only the exact, previously confirmed initial snapshot. Never
  # restore gameplay from a candidate or let a retry pick a second slot.
  for number in Format.SLOTS:
   var saved := Format.decode(log.candidate,number)
   if saved.status == Status.INCOMPATIBLE:
    return {"status":Status.INCOMPATIBLE}
   if saved.status == Status.VALID:
    var game: Dictionary = saved.data
    if game.model not in Format.MODELS or game.manual != null or game.auto.played != 0:
     return {"status":Status.INVALID}
    if game.auto.get("inventory",{}) not in [{}, Format.Session.Inventory.new().snapshot()]:
     return {"status":Status.INVALID}
    for key in ["written","date","minutes","balance","xp","capacity","completed"]:
     if game.auto[key] != source.point[key]:
      return {"status":Status.CONFLICT}
    return {"status":Status.PENDING,"point":source.point,"pending":game}
  return {"status":Status.INVALID}
 var free := []
 for number in Format.SLOTS:
  var record := slots.read(number)
  if record.status == Status.UNAVAILABLE:
   return {"status":Status.UNAVAILABLE}
  if record.status == Status.EMPTY:
   free.append(number)
 source.free = free
 if free.is_empty():
  source.status = Status.FULL
 return source

func _legacy() -> Dictionary:
 var records: Dictionary = _source.read()
 if records.is_empty():
  return {"status":Status.UNAVAILABLE}
 for key in ["primary","backup","candidate"]:
  var raw = records[key]
  if raw == null:
   continue
  if not raw is String or raw.length() > 512:
   return {"status":Status.INVALID}
  var json := JSON.new()
  if json.parse(raw) == OK and json.data is Dictionary:
   var version = json.data.get("version")
   if version is float and version != Checkpoint.VERSION:
    return {"status":Status.INCOMPATIBLE}
 for key in ["primary","backup"]:
  if records[key] is String:
   var point := Checkpoint.decode(records[key])
   if not point.is_empty():
    return {"status":Status.CONFIRM if key == "primary" else Status.RECOVERED,"point":point}
 return {"status":Status.EMPTY if records.primary == null and records.backup == null else Status.INVALID}

# Calling confirm is the explicit acceptance of both the model and name.
func confirm(slot: int, model: String, protagonist: String) -> int:
 if _busy:
  return Status.BUSY
 if _offer.get("status") not in [Status.CONFIRM,Status.RECOVERED,Status.PENDING]:
  return _offer.get("status",Status.INVALID)
 var draft := Format.new_game(slot,model,protagonist)
 if draft.is_empty():
  return Status.INVALID
 _busy = true
 var result: int = await _journal.exclusive(_commit.bind(draft),Status.UNAVAILABLE)
 _busy = false
 return result

func _commit(draft: Dictionary) -> int:
 var current := _inspect()
 if current.status not in [Status.CONFIRM,Status.RECOVERED,Status.PENDING]:
  return current.status
 if current.point != _offer.get("point"):
  return Status.CONFLICT
 var next: Dictionary
 if current.status == Status.PENDING:
  next = current.pending
  if next.slot != draft.slot or next.model != draft.model or next.name != draft.name:
   return Status.CONFLICT
 else:
  if draft.slot not in current.free or draft.slot not in _offer.get("free",[]):
   return Status.CONFLICT
  var session := Format.Session.new()
  session.restore(current.point)
  next = Format.snapshot(draft,"auto",session,0)
  next.auto.written = current.point.written
  next.auto.usec = 0
  # Persist the intent before the first slot write, not a success receipt.
  var intent := Format.encode(next)
  if intent.is_empty() or not _journal.replace("candidate",null,intent):
   return Status.WRITE_FAILED
  if _journal.read().get("candidate") != intent:
   return Status.WRITE_FAILED
 var code := await slots.commit(next.slot,{},next,true)
 if code != Status.VALID:
  # Another tab may have claimed the free slot while acquiring its lock.
  if code == Status.CONFLICT:
   var other := slots.read(next.slot)
   if other.status == Status.VALID and other.data.game != next.game:
    _journal.replace("candidate",Format.encode(next),null)
  return code
 var verified := slots.read(next.slot)
 if verified.status != Status.VALID or verified.data != next:
  return Status.WRITE_FAILED
 if not _journal.replace("primary",null,next.game):
  return Status.WRITE_FAILED
 if _journal.read().get("primary") != next.game:
  return Status.WRITE_FAILED
 _journal.replace("candidate",Format.encode(next),null)
 return Status.VALID
