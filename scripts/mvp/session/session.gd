extends RefCounted

const Inventory = preload("res://scripts/mvp/session/inventory.gd")
signal mission_resolved

enum Step { EXIT, MARKET, MERCHANT, DELIVERY, COMPLETE }
enum BoxStep { INACTIVE, COLLECT, RETURN, COMPLETE }
enum Outcome { SUCCESS, FAILURE, EXPIRED }
const PAY := 20
const EXPERIENCE := 10
const BOX_PAY := 25
const BOX_EXPERIENCE := 15
const FIRST_MISSION := "MIS-001"
const BOX_MISSION := "MIS-002"
const MARKET_OPEN := 8 * 60
const MARKET_CLOSE := 20 * 60
const CAPACITY := Inventory.BASE_CAPACITY
const MINUTES := 10 * 60
const START_DATE := "2027-01-01"

var controlled := false
var step := Step.EXIT
var box_step := BoxStep.INACTIVE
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
 get: return completed and box_step == BoxStep.INACTIVE and not mission_active
var mis003_unlocked: bool:
 get: return box_step == BoxStep.COMPLETE
var market_open: bool:
 get: return minutes >= MARKET_OPEN and minutes < MARKET_CLOSE

func completed_missions() -> Array:
 if mis003_unlocked:
  return [FIRST_MISSION,BOX_MISSION]
 return [FIRST_MISSION] if completed else []

func restore(point: Dictionary) -> void:
 date = point.date
 minutes = point.minutes
 balance = point.balance
 inventory = Inventory.new()
 if point.has("inventory"):
  inventory.restore(point.inventory)
 xp = point.xp
 step = Step.EXIT if point.completed.is_empty() else Step.COMPLETE
 box_step = BoxStep.COMPLETE if BOX_MISSION in point.completed else BoxStep.INACTIVE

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
 if box_step in [BoxStep.COLLECT,BoxStep.RETURN]:
  box_step = BoxStep.COMPLETE if success else BoxStep.INACTIVE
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

func accept_box() -> bool:
 if not mis002_unlocked or not begin_mission({"empty_box":1}):
  return false
 box_step = BoxStep.COLLECT
 return true

func collect_box() -> bool:
 if box_step != BoxStep.COLLECT or not inventory.receive("empty_box",1,true):
  return false
 box_step = BoxStep.RETURN
 return true

func deliver_box() -> bool:
 return box_step == BoxStep.RETURN and finish_mission(Outcome.SUCCESS,BOX_PAY,BOX_EXPERIENCE)

func time_label() -> String:
 return "%02d:%02d" % [minutes / 60.0, minutes % 60]
