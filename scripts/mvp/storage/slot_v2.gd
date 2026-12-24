extends RefCounted

const Session = preload("res://scripts/mvp/session/session.gd")
const VERSION := 2
const SLOTS := [1,2,3]
const POINTS := ["manual","auto"]
const MODELS := ["nico","diego"]
const MAX_TIME := 253402300799
const MAX_BYTES := 4096
enum Status { EMPTY, VALID, INVALID, INCOMPATIBLE, UNAVAILABLE, CONFLICT, WRITE_FAILED,
 RECOVERED, READ_ONLY, ACTIVE, CONFIRM, BUSY, FULL, PENDING, MIGRATED }

static func new_game(slot: int, model: String, protagonist: String) -> Dictionary:
 if model not in MODELS:
  return {}
 var game := {
  "version":VERSION, "slot":slot, "game":_id(), "model":model,
  "name":protagonist, "title":protagonist, "manual":null, "auto":null
 }
 return game if _valid_header(game,slot) else {}

# A draft without points is not a persisted game. Snapshotting never mutates
# the caller's game, the other point or the live session.
static func snapshot(game: Dictionary, kind: String, session: Session, played: int) -> Dictionary:
 if kind not in POINTS or session.has_package or not _valid_header(game,game.get("slot")):
  return {}
 var next := game.duplicate(true)
 var now := Time.get_unix_time_from_system()
 next[kind] = {
  "id":_id(), "game":game.game, "kind":kind,
  "written":int(now), "usec":int((now-int(now))*1000000), "played":played,
  "district":"brisa", "home":"studio", "date":session.date, "minutes":session.minutes,
  "balance":session.balance, "xp":session.xp, "capacity":session.capacity,
  "completed":["MIS-001"] if session.completed else []
 }
 return next if _valid(next,game.slot) else {}

static func encode(game: Dictionary) -> String:
 return JSON.stringify(game) if _valid(game,game.get("slot")) else ""

# For read-only recovery only. Validate each sibling with the original header.
static func salvage(raw: Variant, slot: int) -> Dictionary:
 if not raw is String or raw.to_utf8_buffer().size() > MAX_BYTES:
  return {}
 var json := JSON.new()
 if json.parse(raw) != OK or not json.data is Dictionary:
  return {}
 var data: Dictionary = json.data
 if not _integer(data,"version") or not _integer(data,"slot") or not _valid_header(data,slot):
  return {}
 var damaged := false
 for kind in POINTS:
  var point = data[kind]
  if point == null:
   continue
  if not point is Dictionary or not _numbers(point) or not _valid_point(point,data.game,kind):
   data[kind] = null
   damaged = true
 # If both points pass, the rejection was structural (e.g. duplicate keys).
 return data if damaged else {}

static func decode(raw: Variant, slot: int) -> Dictionary:
 if slot not in SLOTS:
  return {"status":Status.INVALID}
 if raw == null:
  return {"status":Status.EMPTY}
 if not raw is String or raw.length() > MAX_BYTES or raw.to_utf8_buffer().size() > MAX_BYTES:
  return {"status":Status.INVALID}
 var json := JSON.new()
 if json.parse(raw) != OK or not json.data is Dictionary or not json.data.get("version") is float:
  return {"status":Status.INVALID}
 var data: Dictionary = json.data
 if data.version != VERSION:
  return {"status":Status.INCOMPATIBLE}
 # JSON numbers arrive as floats. A canonical round trip also rejects
 # fractional fields, duplicate keys and non-integer wire representations.
 for field in ["version","slot"]:
  if not _integer(data,field):
   return {"status":Status.INVALID}
 for kind in POINTS:
  if data.get(kind) is Dictionary and not _numbers(data[kind]):
   return {"status":Status.INVALID}
 if not _valid(data,slot) or JSON.stringify(data) != raw:
  return {"status":Status.INVALID}
 return {"status":Status.VALID,"data":data}

static func _numbers(point: Dictionary) -> bool:
 for field in ["written","played","minutes","balance","xp","capacity"]:
  if not _integer(point,field):
   return false
 return not point.has("usec") or _integer(point,"usec")

static func _integer(data: Dictionary, field: String) -> bool:
 var number = data.get(field)
 if not number is float or not is_finite(number) or number < 0 or number > MAX_TIME or number != floor(number):
  return false
 data[field] = int(number)
 return true

static func _id() -> String:
 return Crypto.new().generate_random_bytes(16).hex_encode()

static func _valid_id(value: Variant) -> bool:
 if not value is String or value.length() != 32:
  return false
 for digit in value:
  if digit not in "0123456789abcdef":
   return false
 return true

static func _label(value: Variant, limit: int) -> bool:
 if not value is String or value.is_empty() or value.length() > limit or value.strip_edges() != value:
  return false
 for i in value.length():
  if value.unicode_at(i) < 32 or value.unicode_at(i) == 127:
   return false
 return true

static func _valid_header(game: Dictionary, slot: Variant) -> bool:
 return (game.size() == 8 and game.has_all(["version","slot","game","model","name","title","manual","auto"])
  and game.version is int and game.version == VERSION and game.slot is int and game.slot in SLOTS
  # Read provisional T01/T02 records without offering Lu for new games.
  and game.slot == slot and _valid_id(game.game) and game.model is String
  and (game.model in MODELS or game.model == "lu_arantes")
  and _label(game.name,18) and _label(game.title,64))

static func _valid(game: Dictionary, slot: Variant) -> bool:
 if not _valid_header(game,slot) or (game.manual == null and game.auto == null):
  return false
 for kind in POINTS:
  var point = game[kind]
  if point != null and (not point is Dictionary or not _valid_point(point,game.game,kind)):
   return false
 return game.manual == null or game.auto == null or game.manual.id != game.auto.id

static func _valid_point(point: Dictionary, game: String, kind: String) -> bool:
 # T01 points have second resolution. New points also order same-second saves.
 if point.has("usec") and (not point.usec is int or point.usec < 0 or point.usec >= 1000000):
  return false
 if point.size() != 13 + int(point.has("usec")) or not point.has_all(["id","game","kind","written","played","district","home",
  "date","minutes","balance","xp","capacity","completed"]):
  return false
 if not _valid_id(point.id) or point.id == game or not point.game is String or point.game != game:
  return false
 if not point.kind is String or point.kind != kind or not point.completed is Array or point.completed not in [[],["MIS-001"]]:
  return false
 var done: bool = not point.completed.is_empty()
 return (point.written is int and point.written > 0 and point.written <= MAX_TIME
  and point.played is int and point.played >= 0 and point.played <= MAX_TIME
  and point.district is String and point.district == "brisa" and point.home is String and point.home == "studio"
  and point.date is String and point.date == Session.START_DATE and point.minutes is int and point.minutes == Session.MINUTES
  and point.balance is int and point.balance == (Session.PAY if done else 0)
  and point.xp is int and point.xp == (Session.EXPERIENCE if done else 0)
  and point.capacity is int and point.capacity == Session.CAPACITY)
