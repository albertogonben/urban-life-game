extends RefCounted

const Session = preload("res://scripts/mvp/session/session.gd")
const VERSION := 2
const SLOTS := [1,2,3]
const POINTS := ["manual","auto"]
const MODELS := ["nico","diego"]
const MAX_TIME := 253402300799
const MAX_BYTES := 5 * 1024 * 1024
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
 if kind not in POINTS or session.mission_active or not _valid_header(game,game.get("slot")):
  return {}
 var next := game.duplicate(true)
 var now := Time.get_unix_time_from_system()
 next[kind] = {
  "id":_id(), "game":game.game, "kind":kind,
  "written":int(now), "usec":int((now-int(now))*1000000), "played":played,
  "district":"brisa", "home":"studio", "date":session.date, "minutes":session.minutes,
  "balance":session.balance, "xp":session.xp, "capacity":session.capacity, "inventory":session.inventory.snapshot(),
  "credit":session.credit.snapshot(),
  "completed":session.completed_missions()
 }
 if session.mail_deliveries > 0:
  next[kind].mail = {"deliveries":session.mail_deliveries,"last":String(session.last_mail_destination),
   "wait_ms":ceili(session.mail_wait*1000.0)}
 if session.urgent_wait > 0.0:
  next[kind].urgent_wait_ms = ceili(session.urgent_wait*1000.0)
 if session.weekly_wait > 0.0:
  next[kind].weekly_wait_ms = ceili(session.weekly_wait*1000.0)
 for field in ["urgent_deliveries","weekly_deliveries"]:
  if session.get(field) > 0:
   next[kind][field] = session.get(field)
 return next if _valid(next,game.slot) else {}

static func encode(game: Dictionary) -> String:
 if not _valid(game,game.get("slot")):
  return ""
 var raw := JSON.stringify(game)
 return raw if raw.to_utf8_buffer().size() <= MAX_BYTES else ""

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
 if point.has("usec") and not _integer(point,"usec"):
  return false
 if point.has("credit") and not _credit_numbers(point.credit):
  return false
 if point.has("mail") and (not point.mail is Dictionary or not _integer(point.mail,"deliveries")
  or not _integer(point.mail,"wait_ms")):
  return false
 if point.has("urgent_wait_ms") and not _integer(point,"urgent_wait_ms"):
  return false
 if point.has("weekly_wait_ms") and not _integer(point,"weekly_wait_ms"):
  return false
 for field in ["urgent_deliveries","weekly_deliveries"]:
  if point.has(field) and not _integer(point,field):
   return false
 if not point.has("inventory"):
  return true
 var bag = point.inventory
 if not bag is Dictionary or not _integer(bag,"xp_slots") or not _integer(bag,"bought_slots") or not bag.get("items") is Array:
  return false
 for unit in bag.items:
  if not unit is Dictionary or not _integer(unit,"id"):
   return false
 return true

static func _credit_numbers(credit: Variant) -> bool:
 if not credit is Dictionary or not _integer(credit,"last_id") or not credit.get("loans") is Array:
  return false
 for loan in credit.loans:
  if not loan is Dictionary:
   return false
  for field in Session.Credit.LOAN_NUMBERS:
   if not _integer(loan,field):
    return false
  if loan.get("ages_from") != null and not _integer(loan,"ages_from"):
   return false
 return true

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
 var optional := int(point.has("usec")) + int(point.has("inventory")) + int(point.has("credit")) \
  + int(point.has("mail")) + int(point.has("urgent_wait_ms")) + int(point.has("weekly_wait_ms")) \
  + int(point.has("urgent_deliveries")) + int(point.has("weekly_deliveries"))
 if point.size() != 13 + optional or not point.has_all(["id","game","kind","written","played","district","home",
  "date","minutes","balance","xp","capacity","completed"]):
  return false
 if not _valid_id(point.id) or point.id == game or not point.game is String or point.game != game:
  return false
 if not point.kind is String or point.kind != kind or not point.completed is Array:
  return false
 if point.completed not in [[],[Session.FIRST_MISSION],[Session.FIRST_MISSION,Session.BOX_MISSION],Session.TUTORIAL_MISSIONS]:
  return false
 if not _bounded_int(point.written) or point.written == 0 or not _bounded_int(point.played):
  return false
 if point.district != "brisa" or point.home != "studio":
  return false
 if not _bounded_int(point.balance) or not _bounded_int(point.xp) or not _bounded_int(point.capacity):
  return false
 if Session.BOX_MISSION in point.completed and not point.has("inventory"):
  return false
 if point.has("mail") and not _valid_mail(point):
  return false
 if point.has("urgent_wait_ms") and (Session.LIST_MISSION not in point.completed
  or not _bounded_int(point.urgent_wait_ms) or point.urgent_wait_ms == 0
  or point.urgent_wait_ms > int(Session.Urgent.WAIT*1000)):
  return false
 if point.has("weekly_wait_ms") and (Session.LIST_MISSION not in point.completed
  or not _bounded_int(point.weekly_wait_ms) or point.weekly_wait_ms == 0
  or point.weekly_wait_ms > int(Session.Weekly.WAIT*1000)):
  return false
 for field in ["urgent_deliveries","weekly_deliveries"]:
  if point.has(field) and (Session.LIST_MISSION not in point.completed or not _bounded_int(point[field]) or point[field] == 0):
   return false
 if not point.has("inventory"):
  var done: bool = not point.completed.is_empty()
  return (not point.has("credit") and point.date == Session.START_DATE and point.minutes is int and point.minutes == Session.MINUTES
   and point.balance == (Session.PAY if done else 0) and point.xp == (Session.EXPERIENCE if done else 0)
   and point.capacity == Session.CAPACITY)
 return (_valid_date(point.date) and point.minutes is int and point.minutes >= 0 and point.minutes < 1440
  and _valid_inventory(point) and (not point.has("credit") or _valid_credit(point)))

static func _bounded_int(value: Variant) -> bool:
 return value is int and value >= 0 and value <= MAX_TIME

static func _valid_mail(point: Dictionary) -> bool:
 var mail = point.mail
 return (Session.LIST_MISSION in point.completed and mail is Dictionary and mail.size() == 3
  and _bounded_int(mail.get("deliveries")) and mail.deliveries > 0
  and mail.get("last") is String and Session.MAIL_METRES.has(StringName(mail.last))
  and _bounded_int(mail.get("wait_ms")) and mail.wait_ms <= int(Session.MAIL_WAIT*1000))

static func _valid_credit(point: Dictionary) -> bool:
 var credit = point.credit
 if not credit is Dictionary or credit.size() != 2 or not _bounded_int(credit.get("last_id")) or not credit.get("loans") is Array:
  return false
 var saved_at := Session.Credit.minute_at(point.date,point.minutes)
 var previous := 0
 for loan in credit.loans:
  if not loan is Dictionary or loan.size() != 7:
   return false
  for field in Session.Credit.LOAN_NUMBERS:
   if not _bounded_int(loan.get(field)):
    return false
  if loan.id <= previous or loan.id > credit.last_id or loan.principal == 0:
   return false
  if loan.interest != Session.Credit.interest(loan.principal) or loan.issued_at > saved_at:
   return false
  if loan.notices > Session.Credit.NOTICE_HOURS.size():
   return false
  if not loan.get("collection_pending") is bool or not loan.has("ages_from"):
   return false
  if loan.ages_from == null:
   if loan.notices != 0 or loan.collection_pending:
    return false
  elif not _bounded_int(loan.ages_from) or loan.ages_from < loan.issued_at or loan.ages_from > saved_at:
   return false
  previous = loan.id
 return true

static func _valid_inventory(point: Dictionary) -> bool:
 var bag = point.inventory
 if not bag is Dictionary or bag.size() != 3 or not bag.get("items") is Array:
  return false
 if not _bounded_int(bag.get("xp_slots")) or not _bounded_int(bag.get("bought_slots")):
  return false
 if bag.xp_slots < Session.Inventory.slots_at_xp(point.xp):
  return false
 if point.capacity != Session.CAPACITY + bag.xp_slots + bag.bought_slots or bag.items.size() > point.capacity:
  return false
 var previous := 0
 for unit in bag.items:
  if not unit is Dictionary or unit.size() != 2 or not _bounded_int(unit.get("id")) or unit.id <= previous:
   return false
  if not unit.get("item") is String or not Session.Inventory.can_own(unit.item):
   return false
  previous = unit.id
 return true

static func _valid_date(value: Variant) -> bool:
 if not value is String or value.length() != 10 or value[4] != "-" or value[7] != "-":
  return false
 var year := int(value.left(4))
 var month := int(value.substr(5,2))
 var day := int(value.right(2))
 if year < 1 or month < 1 or month > 12 or day < 1 or value != "%04d-%02d-%02d" % [year,month,day]:
  return false
 var days := [31,28,31,30,31,30,31,31,30,31,30,31]
 if month == 2 and year % 4 == 0 and (year % 100 != 0 or year % 400 == 0):
  return day <= 29
 return day <= days[month-1]
