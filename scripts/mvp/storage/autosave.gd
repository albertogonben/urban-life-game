extends RefCounted

const Session = preload("res://scripts/mvp/session/session.gd")
const Checkpoint = preload("res://scripts/mvp/storage/checkpoint.gd")
enum Status { OK, UNAVAILABLE, INVALID, INCOMPATIBLE, RECOVERED, WRITE_FAILED }

var status := Status.OK
var pending := ""
var _storage
var _base := ""

func _init(storage) -> void:
 _storage = storage

func start(session: Session) -> void:
 var records: Dictionary = _storage.read()
 if records.is_empty():
  status = Status.UNAVAILABLE
 elif records.primary != null or records.backup != null:
  var point := _decode(records.primary)
  if point.is_empty():
   point = _decode(records.backup)
   if point.is_empty():
    status = _invalid_status(records.primary if records.primary != null else records.backup)
    return
   status = Status.RECOVERED
  else:
   _base = records.primary
   status = _check_auxiliary(records)
  session.restore(point)
  return
 else:
  status = _check_auxiliary(records)
  if status != Status.OK:
   return
 # Keep the initial snapshot even if storage only becomes available at delivery.
 _base = Checkpoint.encode(session)
 pending = _base
 if status == Status.OK:
  retry(session)

func save_result(session: Session) -> void:
 if not session.completed or _protected():
  return
 var base := _decode(_base)
 if base.is_empty() or not base.completed.is_empty():
  return
 pending = Checkpoint.encode(session)
 retry(session)

func can_retry(session: Session) -> bool:
 return not pending.is_empty() and not session.mission_active and not _protected()

func retry(session: Session) -> void:
 if not can_retry(session):
  return
 var records: Dictionary = _storage.read()
 if records.is_empty():
  status = Status.UNAVAILABLE
  return
 status = _check_auxiliary(records)
 if status != Status.OK:
  return
 # A previous promotion may have succeeded even if its verification failed.
 if records.primary != pending:
  if records.primary not in [null,_base] or records.backup not in [null,_base]:
   status = Status.INVALID
   return
  if not _promote(records):
   status = Status.WRITE_FAILED
   return
 _base = pending
 pending = ""
 status = Status.OK

func _promote(records: Dictionary) -> bool:
 if _decode(pending).is_empty() or not _storage.replace("candidate",records.candidate,pending):
  return false
 var staged: Dictionary = _storage.read()
 if staged.get("candidate") != pending or _decode(staged.candidate).is_empty():
  return false
 # Seed a recovery copy on first creation. Afterwards keep the previous point.
 if records.backup != _base and not _storage.replace("backup",records.backup,_base):
  return false
 if not _storage.replace("primary",records.primary,pending):
  return false
 var committed: Dictionary = _storage.read()
 if committed.get("primary") != pending or committed.get("backup") != _base:
  return false
 _storage.replace("candidate",pending,null)
 return true

func _protected() -> bool:
 return status in [Status.INVALID,Status.INCOMPATIBLE,Status.RECOVERED]

func _decode(value: Variant) -> Dictionary:
 return Checkpoint.decode(value) if value is String else {}

func _invalid_status(value: Variant) -> Status:
 if value is String and value.length() <= 512:
  var json := JSON.new()
  if json.parse(value) == OK and json.data is Dictionary and json.data.get("version") is float and json.data.version != Checkpoint.VERSION:
   return Status.INCOMPATIBLE
 return Status.INVALID

func _check_auxiliary(records: Dictionary) -> Status:
 for key in ["backup","candidate"]:
  if records[key] != null and _decode(records[key]).is_empty():
   return _invalid_status(records[key])
 return Status.OK
