extends RefCounted

# MIS-001 is unique. The active step is the sole source of the protected parcel.
enum Step { EXIT, MARKET, MERCHANT, DELIVERY, COMPLETE }
const PAY := 20
const EXPERIENCE := 10
const CAPACITY := 10
const MINUTES := 10 * 60
const START_DATE := "2027-01-01"

var controlled := false
var step := Step.EXIT
var date := START_DATE
var minutes := MINUTES
var capacity := CAPACITY
var balance := 0
var xp := 0

var has_package: bool:
 get: return step == Step.DELIVERY
var free_slots: int:
 get: return capacity - int(has_package)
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
 xp = point.xp
 capacity = point.capacity
 step = Step.EXIT if point.completed.is_empty() else Step.COMPLETE

func crossed(door: StringName) -> void:
 if door == &"leave_home" and step == Step.EXIT:
  step = Step.MARKET
 elif door == &"market" and step == Step.MARKET:
  step = Step.MERCHANT

func can_talk(id: StringName) -> bool:
 return (id == &"merchant" and step == Step.MERCHANT) or (id == &"neighbor" and has_package)

func accept() -> bool:
 if not can_talk(&"merchant"):
  return false
 step = Step.DELIVERY
 return true

func deliver() -> bool:
 if not has_package:
  return false
 balance += PAY
 xp += EXPERIENCE
 step = Step.COMPLETE
 return true

func time_label() -> String:
 return "%02d:%02d" % [minutes / 60.0, minutes % 60]
