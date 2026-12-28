extends RefCounted

const BASE_CAPACITY := 10
const XP_INTERVAL := 100
enum Category { FOOD, TOOLS, MATERIALS, MISSION, DOCUMENTS, COLLECTIBLES, PERSONAL }
const FOOD_ACTIONS := ["buy","consume","discard","deliver"]
const MISSION_ITEM := {"category":Category.MISSION,"actions":["deliver"],"loan_only":true}
const CATALOG := {
 "water":{"category":Category.FOOD,"price":1,"actions":FOOD_ACTIONS},
 "apple":{"category":Category.FOOD,"price":2,"actions":FOOD_ACTIONS},
 "bread":{"category":Category.FOOD,"price":3,"actions":FOOD_ACTIONS},
 "juice":{"category":Category.FOOD,"price":3,"actions":FOOD_ACTIONS},
 "milk":{"category":Category.FOOD,"price":4,"actions":FOOD_ACTIONS},
 "rice":{"category":Category.FOOD,"price":5,"actions":FOOD_ACTIONS},
 "parcel":MISSION_ITEM,
 "empty_box":MISSION_ITEM,
 "envelope":MISSION_ITEM,
 "bag":MISSION_ITEM,
}

var capacity: int:
 get: return BASE_CAPACITY + _xp_slots + _bought_slots
var free_slots: int:
 get: return capacity - _items.size()
var next_slot_price: int:
 get: return 30 + 15 * _bought_slots
var mission_active := false
var _items: Array[Dictionary] = []
var _next_id := 1
var _xp_slots := 0
var _bought_slots := 0
var _missing := {}
var _protected := {}
var _loans := {}

static func price(item: String) -> int:
 return CATALOG.get(item,{}).get("price",0)

static func allows(item: String, action: String) -> bool:
 return action in CATALOG.get(item,{}).get("actions",[])

static func can_own(item: String) -> bool:
 return CATALOG.has(item) and not CATALOG[item].get("loan_only",false)

static func slots_at_xp(xp: int) -> int:
 @warning_ignore("integer_division")
 return xp / XP_INTERVAL

func award_xp_slots(xp: int) -> void:
 _xp_slots = maxi(_xp_slots,slots_at_xp(xp))

func add_bought_slot() -> void:
 _bought_slots += 1

func units() -> Array[Dictionary]:
 var rows := _items.duplicate(true)
 for row in rows:
  row.protected = _protected.has(row.id)
  row.loaned = _loans.has(row.id)
 return rows

func snapshot() -> Dictionary:
 return {"items":_items.duplicate(true),"xp_slots":_xp_slots,"bought_slots":_bought_slots}

func restore(data: Dictionary) -> void:
 _items.assign(data.items.duplicate(true))
 _xp_slots = data.xp_slots
 _bought_slots = data.bought_slots
 # Surviving units keep their IDs when a point is loaded.
 _next_id = 1 if _items.is_empty() else _items.back().id + 1

func receive(item: String, quantity: int, loaned := false) -> bool:
 if not CATALOG.has(item) or quantity < 1 or quantity > free_slots:
  return false
 if loaned and (not mission_active or quantity > _missing.get(item,0)):
  return false
 if not loaned and not can_own(item):
  return false
 for i in quantity:
  var unit := {"id":_next_id,"item":item}
  _next_id += 1
  _items.append(unit)
  _assign(unit)
  if loaned:
   _loans[unit.id] = true
 return true

func remove(id: int, action: String) -> bool:
 if _protected.has(id) or action not in ["consume","discard"]:
  return false
 for index in _items.size():
  var unit := _items[index]
  if unit.id == id and allows(unit.item,action):
   _items.remove_at(index)
   return true
 return false

func missing_for(requirements: Dictionary) -> Dictionary:
 var missing := requirements.duplicate()
 for unit in _items:
  if missing.get(unit.item,0) > 0:
   missing[unit.item] -= 1
   if missing[unit.item] == 0:
    missing.erase(unit.item)
 return missing

func begin(requirements: Dictionary, initial_loans: Dictionary) -> bool:
 if mission_active:
  return false
 for item in requirements:
  if not item is String or not allows(item,"deliver") or not requirements[item] is int or requirements[item] < 1:
   return false
 var missing := missing_for(requirements)
 var space := free_slots
 for item in initial_loans:
  var quantity = initial_loans[item]
  if not quantity is int or quantity < 1 or quantity > space or quantity > missing.get(item,0):
   return false
  space -= quantity
 mission_active = true
 _missing = requirements.duplicate()
 for unit in _items:
  _assign(unit)
 for item in initial_loans:
  receive(item,initial_loans[item],true)
 return true

func _assign(unit: Dictionary) -> void:
 if _missing.get(unit.item,0) > 0:
  _protected[unit.id] = true
  _missing[unit.item] -= 1
  if _missing[unit.item] == 0:
   _missing.erase(unit.item)

func can_finish(success: bool) -> bool:
 return mission_active and (not success or _missing.is_empty())

func close(success: bool) -> void:
 var to_remove := _protected if success else _loans
 _items = _items.filter(func(unit: Dictionary) -> bool: return not to_remove.has(unit.id))
 _protected.clear()
 _loans.clear()
 _missing.clear()
 mission_active = false
