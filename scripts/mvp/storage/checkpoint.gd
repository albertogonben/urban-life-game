extends RefCounted

const Session = preload("res://scripts/mvp/session/session.gd")
const VERSION := 1
const MISSION := "MIS-001"

static func encode(session: Session) -> String:
 if session.mission_active:
  return ""
 return JSON.stringify({
  "version":VERSION, "game":"brisa-d1", "point":"auto", "character":"lu_arantes",
  "written":int(Time.get_unix_time_from_system()), "date":session.date, "minutes":session.minutes,
  "balance":session.balance, "xp":session.xp, "capacity":session.capacity,
  "completed":[MISSION] if session.completed else []
 })

static func decode(raw: String) -> Dictionary:
 if raw.length() > 512:
  return {}
 var json := JSON.new()
 if json.parse(raw) != OK or not json.data is Dictionary:
  return {}
 var data: Dictionary = json.data
 if not data.get("completed") is Array or not data.completed in [[],[MISSION]]:
  return {}
 var done: bool = not data.completed.is_empty()
 # Godot parses all JSON numbers as floats. Require the exact integer wire format,
 # including the header and the only two coherent sets of values for D1.
 var written = data.get("written")
 if not written is float or written < 1 or written > 253402300799:
  return {}
 var expected := {
  "version":VERSION, "game":"brisa-d1", "point":"auto", "character":"lu_arantes",
  "written":int(written), "date":Session.START_DATE, "minutes":Session.MINUTES,
  "balance":Session.PAY if done else 0, "xp":Session.EXPERIENCE if done else 0,
  "capacity":Session.CAPACITY, "completed":data.completed
 }
 return expected if JSON.stringify(expected) == raw else {}
