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
 var records: Dictionary = _stores[slot].read()
 if not records.has_all(["primary","backup","candidate"]):
  return {"status":Status.UNAVAILABLE}
 var current := Format.decode(records.primary,slot)
 # Never treat orphaned, damaged or newer records as an empty slot.
 # Promotion and recovery belong to the save policy, not the format.
 for key in ["backup","candidate"]:
  if records[key] == null:
   continue
  var other := Format.decode(records[key],slot)
  if other.status != Status.VALID:
   return other
  if current.status == Status.EMPTY or (current.status == Status.VALID and other.data.game != current.data.game):
   return {"status":Status.INVALID}
 return current

# Low-level compare-and-swap only. An empty expected value means creation.
func replace(slot: int, expected: Dictionary, next: Dictionary) -> bool:
 var raw := Format.encode(next)
 if raw.is_empty() or next.slot != slot:
  return false
 var current := read(slot)
 var previous = null
 if expected.is_empty():
  if current.status != Status.EMPTY:
   return false
 else:
  if current.status != Status.VALID or current.data != expected:
   return false
  for field in ["game","model","name"]:
   if current.data[field] != next[field]:
    return false
  # A point update must retain its sibling. A title edit retains both.
  var changed: bool = current.data.title != next.title
  for kind in Format.POINTS:
   if current.data[kind] == next[kind]:
    continue
   if changed or next[kind] == null:
    return false
   changed = true
  previous = Format.encode(current.data)
 return _stores[slot].replace("primary",previous,raw)
