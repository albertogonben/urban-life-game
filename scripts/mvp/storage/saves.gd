extends RefCounted

const Slots = preload("res://scripts/mvp/storage/slots.gd")
const Format = Slots.Format
const Session = Format.Session
const Status = Format.Status

var slots: Slots
var session := Session.new()
var played := 0
var identity: Dictionary:
 get:
  var game: Dictionary = _base if _pending.is_empty() else _pending.back()
  return {} if game.is_empty() else {"model":game.model,"name":game.name}
var current_game: Dictionary:
 get: return _base if _pending.is_empty() else _pending.back()

var status := Status.EMPTY
var session_only: bool:
 get: return _protected or status == Status.UNAVAILABLE or not _pending.is_empty()
var _base := {}
var _pending: Array[Dictionary] = []
var _protected := false
var _busy := false
var _retrying := false

func _init(qa: bool) -> void:
 slots = Slots.new(qa)

# Zero means Continue across all three slots. Empty kind selects the newest
# playable point. On an exact timestamp tie prefer auto, then the lower slot.
func query(slot := 0, kind := "") -> Dictionary:
 if (slot != 0 and slot not in Format.SLOTS) or (kind != "" and kind not in Format.POINTS):
  return {"status":Status.INVALID}
 var best := {"status":Status.EMPTY}
 for number in Format.SLOTS:
  if slot != 0 and slot != number:
   continue
  var record := slots.read(number)
  if record.status == Status.UNAVAILABLE:
   return record
  if not best.has("point") and record.status not in [Status.EMPTY,Status.VALID]:
   best = {"status":record.status}
  best = newest(record,best,kind)
 return best

static func newest(record: Dictionary, best := {}, kind := "") -> Dictionary:
 if not record.has("data"):
  return best
 for key in Format.POINTS:
  var point = record.data[key]
  if point == null or (kind != "" and key != kind):
   continue
  if best.has("point") and not _later(point,record.data.slot,best.point,best.data.slot):
   continue
  var state := Status.VALID if record.status == Status.VALID else Status.READ_ONLY
  best = {"data":record.data,"point":point,"issue":record.status,
   "status":Status.RECOVERED if key in record.recovered else state}
 return best

static func _later(a: Dictionary, slot_a: int, b: Dictionary, slot_b: int) -> bool:
 if a.written != b.written:
  return a.written > b.written
 if a.get("usec",0) != b.get("usec",0):
  return a.get("usec",0) > b.get("usec",0)
 if a.kind != b.kind:
  return a.kind == "auto"
 return slot_a < slot_b

# Replace the session only after a successful read. Never run mission logic.
func load_point(slot := 0, kind := "", expected := {}) -> int:
 if _busy or not _pending.is_empty():
  return Status.BUSY
 var result := query(slot,kind)
 if not expected.is_empty() and result != expected:
  return Status.CONFLICT
 status = result.status
 if result.has("point"):
  session = Session.new()
  session.restore(result.point)
  played = result.point.played
  _base = result.data
  _protected = result.issue != Status.VALID
 return status

# One instance per live game. A failed initial write retains the draft and
# can only be retried against an empty slot or the identical pending write.
func start(draft: Dictionary) -> int:
 if _busy or not _base.is_empty() or not _pending.is_empty():
  return Status.BUSY
 var initial := Format.snapshot(draft,"auto",session,0)
 if initial.is_empty() or draft.manual != null or draft.auto != null:
  return Status.INVALID
 _pending.append(initial)
 return await retry()

func save(kind: String, seconds: int, confirmed := false, seen := {}) -> int:
 if _busy:
  return Status.BUSY
 return await _queue_save(kind,seconds,confirmed,seen)

func save_mission_result() -> int:
 return await _queue_save("auto",played,false,{})

func _queue_save(kind: String, seconds: int, confirmed: bool, seen: Dictionary) -> int:
 if session.mission_active:
  return Status.ACTIVE
 if _protected:
  return Status.READ_ONLY
 var game: Dictionary = _base if _pending.is_empty() else _pending.back()
 if game.is_empty():
  return Status.INVALID
 if kind == "manual" and game.manual != null and not confirmed:
  return Status.CONFIRM
 var next := Format.snapshot(game,kind,session,seconds)
 if next.is_empty():
  return Status.INVALID
 played = seconds
 # Retry the same logical manual after a failed promotion.
 if kind == "manual" and not _pending.is_empty() and game.manual != null and game.manual != _base.get("manual"):
  var same := true
  for field in next.manual:
   if field not in ["id","written","usec"] and next.manual[field] != game.manual[field]:
    same = false
  if same:
   return await retry(seen)
 _pending.append(next)
 # A mission can finish while a previous promotion waits for a browser lock.
 # Queue its immutable result for the writer already draining these snapshots.
 return Status.BUSY if _busy else await retry(seen)

func retry(seen := {}) -> int:
 if _busy:
  return Status.BUSY
 if session.mission_active:
  return Status.ACTIVE
 _busy = true
 while not _pending.is_empty():
  var next := _pending[0]
  status = await slots.commit(next.slot,_base,next,_retrying,session,seen)
  if status == Status.CONFLICT and not seen.is_empty():
   _protected = true
  seen = {} # Further items follow our own verified promotion under a new lock.
  _retrying = status != Status.VALID
  if _retrying:
   break
  _base = _pending.pop_front()
 _busy = false
 return status
