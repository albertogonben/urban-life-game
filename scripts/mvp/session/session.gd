extends RefCounted

const Inventory = preload("res://scripts/mvp/session/inventory.gd")
signal mission_resolved

enum Step { EXIT, MARKET, MERCHANT, DELIVERY, COMPLETE }
enum Outcome { SUCCESS, FAILURE, EXPIRED }
const PAY := 20
const EXPERIENCE := 10
const CAPACITY := Inventory.BASE_CAPACITY
const MINUTES := 10 * 60
const START_DATE := "2027-01-01"

var controlled := false
var step := Step.EXIT
var date := START_DATE
var minutes := MINUTES
var inventory := Inventory.new()
var balance := 0
var xp := 0:
 set(value):
  xp = maxi(value,0)
  inventory.award_xp_slots(xp)
var _settling := false

var has_package: bool:
 get: return step == Step.DELIVERY
var mission_active: bool:
 get: return inventory.mission_active or _settling
var capacity: int:
 get: return inventory.capacity
var free_slots: int:
 get: return inventory.free_slots
var completed: bool:
 get: return step == Step.COMPLETE
var shopping_unlocked: bool:
 get: return completed
var mis002_unlocked: bool:
 get: return completed

func restore(point: Dictionary) -> void:
 date = point.date
 minutes = point.minutes
 balance = point.balance
 inventory = Inventory.new()
 if point.has("inventory"):
  inventory.restore(point.inventory)
 xp = point.xp
 step = Step.EXIT if point.completed.is_empty() else Step.COMPLETE

func buy_item(item: String, quantity := 1) -> bool:
 var price := Inventory.price(item)
 @warning_ignore("integer_division")
 if not shopping_unlocked or price == 0 or quantity < 1 or quantity > balance / price:
  return false
 if not inventory.receive(item,quantity):
  return false
 balance -= quantity * price
 return true

func buy_slot() -> bool:
 var price := inventory.next_slot_price
 if balance < price:
  return false
 balance -= price
 inventory.add_bought_slot()
 return true

func begin_mission(requirements := {}, initial_loans := {}) -> bool:
 return not _settling and inventory.begin(requirements,initial_loans)

func finish_mission(outcome: Outcome, money_delta := 0, xp_delta := 0,
  settle_deferred := Callable()) -> bool:
 var success := outcome == Outcome.SUCCESS
 if _settling or not inventory.can_finish(success):
  return false
 _settling = true
 balance = maxi(balance + money_delta,0)
 xp += xp_delta
 inventory.close(success)
 if has_package:
  step = Step.COMPLETE if success else Step.MERCHANT
 if settle_deferred.is_valid():
  settle_deferred.call()
 _settling = false
 mission_resolved.emit()
 return true

func crossed(door: StringName) -> void:
 if door == &"leave_home" and step == Step.EXIT:
  step = Step.MARKET
 elif door == &"market" and step == Step.MARKET:
  step = Step.MERCHANT

func can_talk(id: StringName) -> bool:
 return (id == &"merchant" and (step == Step.MERCHANT or shopping_unlocked)) \
  or (id == &"neighbor" and has_package)

func accept() -> bool:
 if step != Step.MERCHANT or not begin_mission({"parcel":1},{"parcel":1}):
  return false
 step = Step.DELIVERY
 return true

func deliver() -> bool:
 return has_package and finish_mission(Outcome.SUCCESS,PAY,EXPERIENCE)

func time_label() -> String:
 return "%02d:%02d" % [minutes / 60.0, minutes % 60]
