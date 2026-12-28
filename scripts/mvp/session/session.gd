extends RefCounted

const Inventory = preload("res://scripts/mvp/session/inventory.gd")
const Credit = preload("res://scripts/mvp/session/credit.gd")
const Urgent = preload("res://scripts/mvp/session/urgent.gd")
const Weekly = preload("res://scripts/mvp/session/weekly.gd")
signal mission_resolved
signal weekly_resolved(outcome: Outcome, money: int, experience: int)
signal bank_settled_outside_mission
signal bank_activity(report: Dictionary)

enum Step { EXIT, MARKET, MERCHANT, DELIVERY, COMPLETE }
enum BoxStep { INACTIVE, COLLECT, RETURN, COMPLETE }
enum ListStep { INACTIVE, BUY, DELIVER, COMPLETE }
enum ListHelp { NONE, BANK, NEIGHBOR }
enum Outcome { SUCCESS, FAILURE, EXPIRED }
enum WeeklyBlocker { NONE, UNAVAILABLE, FUNDS, ROUTE }
const PAY := 20
const EXPERIENCE := 10
const BOX_PAY := 25
const BOX_EXPERIENCE := 15
const FIRST_MISSION := "MIS-001"
const BOX_MISSION := "MIS-002"
const LIST_MISSION := "MIS-003"
const MAIL_MISSION := "MIS-004"
const TUTORIAL_MISSIONS := [FIRST_MISSION,BOX_MISSION,LIST_MISSION]
const REPEATABLE_MISSIONS := [MAIL_MISSION,"MIS-005",Weekly.ID]
const LIST_ITEMS := {"bread":1,"milk":1}
const LIST_PAY := 30
const LIST_EXPERIENCE := 20
const LIST_LIMIT := 600.0
const HELP_DELAY := 5.0
const MAIL_EXPERIENCE := 5
const MAIL_WAIT := 90.0
# Walking distances from loading_yard, checked by the district route trial.
const MAIL_METRES := {&"neighbor":22.05,&"bank":15.59,&"olmos_mailbox":139.0,&"pond_mailbox":189.51}
const ACTIVE_SECONDS_PER_MINUTE := 2.5
const MARKET_OPEN := 8 * 60
const MARKET_CLOSE := 20 * 60
const CAPACITY := Inventory.BASE_CAPACITY
const MINUTES := 10 * 60
const START_DATE := "2027-01-01"

var controlled := false
var step := Step.EXIT
var box_step := BoxStep.INACTIVE
var list_step := ListStep.INACTIVE
var list_remaining := 0.0
var list_advance_approved := false
var list_advance_paid := 0
var mail_offer: StringName
var mail_destination: StringName
var mail_reward := 0
var mail_wait := 0.0
var mail_deliveries := 0
var last_mail_destination: StringName
var urgent_offer: Array = []
var urgent_quote: Dictionary = {}
var urgent_pending: Array = []
var urgent_total := 0
var urgent_remaining := 0.0
var urgent_reward := 0
var urgent_xp := 0
var urgent_wait := 0.0
var urgent_deliveries := 0
var weekly_offer: Dictionary = {}
var weekly_order: Dictionary = {}
var weekly_remaining := 0.0
var weekly_wait := 0.0
var weekly_deliveries := 0
var _help_seconds := 0.0
var _clock_seconds := 0.0
var date := START_DATE
var minutes := MINUTES
var inventory := Inventory.new()
var credit := Credit.new()
var balance := 0
var xp := 0:
 set(value):
  xp = maxi(value,0)
  inventory.award_xp_slots(xp)
var _settling := false
var _mission_credit := false

var credit_enabled: bool:
 get: return inventory.mission_active and _mission_credit and not _settling
var can_request_credit: bool:
 get: return credit_enabled and credit.available_principal(xp) >= (1 if weekly_active else Credit.TUTORIAL_PRINCIPAL)
var weekly_shortfall: int:
 get: return maxi(0,weekly_missing_cost()-balance) if weekly_active else 0
var weekly_active: bool:
 get: return not weekly_order.is_empty()
var weekly_delivery: bool:
 get: return weekly_active and inventory.can_finish(true)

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
 get: return box_step == BoxStep.COMPLETE and list_step == ListStep.INACTIVE and not mission_active
var tutorial_complete: bool:
 get: return list_step == ListStep.COMPLETE
var unlocked_repeatables: Array:
 get: return REPEATABLE_MISSIONS.duplicate() if tutorial_complete else []
var market_open: bool:
 get: return minutes >= MARKET_OPEN and minutes < MARKET_CLOSE

func completed_missions() -> Array:
 if tutorial_complete:
  return TUTORIAL_MISSIONS.duplicate()
 if box_step == BoxStep.COMPLETE:
  return [FIRST_MISSION,BOX_MISSION]
 return [FIRST_MISSION] if completed else []

func jobs_completed() -> int:
 return completed_missions().size()+mail_deliveries+urgent_deliveries+weekly_deliveries

func restore(point: Dictionary) -> void:
 date = point.date
 minutes = point.minutes
 balance = point.balance
 inventory = Inventory.new()
 if point.has("inventory"):
  inventory.restore(point.inventory)
 credit.restore(point.get("credit",{}))
 _mission_credit = false
 xp = point.xp
 step = Step.EXIT if point.completed.is_empty() else Step.COMPLETE
 box_step = BoxStep.COMPLETE if BOX_MISSION in point.completed else BoxStep.INACTIVE
 _reset_list_attempt()
 list_step = ListStep.COMPLETE if LIST_MISSION in point.completed else ListStep.INACTIVE
 var mail: Dictionary = point.get("mail",{})
 mail_offer = &""
 mail_destination = &""
 mail_reward = 0
 mail_wait = mail.get("wait_ms",0) / 1000.0
 mail_deliveries = mail.get("deliveries",0)
 last_mail_destination = mail.get("last","")
 _reset_urgent()
 urgent_wait = point.get("urgent_wait_ms",0) / 1000.0
 urgent_deliveries = point.get("urgent_deliveries",0)
 _reset_weekly()
 weekly_wait = point.get("weekly_wait_ms",0) / 1000.0
 weekly_deliveries = point.get("weekly_deliveries",0)
 _clock_seconds = 0.0

func buy_item(item: String, quantity := 1) -> bool:
 var price := Inventory.price(item)
 @warning_ignore("integer_division")
 if not shopping_unlocked or price == 0 or quantity < 1 or quantity > balance / price:
  return false
 if not inventory.receive(item,quantity):
  return false
 balance -= quantity * price
 _update_list_purchase()
 _update_weekly_purchase()
 return true

func buy_slot() -> bool:
 var price := inventory.next_slot_price
 if balance < price:
  return false
 balance -= price
 inventory.add_bought_slot()
 _update_list_purchase()
 _update_weekly_purchase()
 return true

func begin_mission(requirements := {}, initial_loans := {}, enables_credit := false) -> bool:
 if _settling or not inventory.begin(requirements,initial_loans):
  return false
 _mission_credit = enables_credit
 return true

func request_credit(principal := Credit.TUTORIAL_PRINCIPAL) -> bool:
 if not can_request_credit or (not weekly_active and principal != Credit.TUTORIAL_PRINCIPAL):
  return false
 if not credit.open_loan(principal,xp,clock_minute(),not tutorial_complete):
  return false
 balance += principal
 _update_list_purchase()
 _update_weekly_purchase()
 return true

func repay_loan(id: int) -> bool:
 var was_active := mission_active
 var paid := credit.repay(id,balance)
 if paid == 0:
  return false
 balance -= paid
 _update_list_purchase()
 _update_weekly_purchase()
 if not was_active:
  bank_settled_outside_mission.emit()
 return true

func finish_mission(outcome: Outcome, money_delta := 0, xp_delta := 0,
  settle_deferred := Callable()) -> bool:
 var success := outcome == Outcome.SUCCESS
 if _settling or not inventory.can_finish(success):
  return false
 _settling = true
 var reported_xp := maxi(-xp,xp_delta)
 balance = maxi(balance + money_delta,0)
 xp += xp_delta
 inventory.close(success)
 _mission_credit = false
 if has_package:
  step = Step.COMPLETE if success else Step.MERCHANT
 if box_step in [BoxStep.COLLECT,BoxStep.RETURN]:
  box_step = BoxStep.COMPLETE if success else BoxStep.INACTIVE
 if list_step in [ListStep.BUY,ListStep.DELIVER]:
  list_step = ListStep.COMPLETE if success else ListStep.INACTIVE
  _reset_list_attempt()
  if success:
   credit.start_deferred_loans(clock_minute())
 if mail_destination != &"":
  if success:
   last_mail_destination = mail_destination
   mail_deliveries += 1
   mail_wait = MAIL_WAIT
  mail_destination = &""
  mail_offer = &""
  mail_reward = 0
 if urgent_total > 0:
  if success:
   urgent_deliveries += 1
  urgent_wait = Urgent.WAIT
  _reset_urgent()
 var was_weekly := weekly_active
 if was_weekly:
  if success:
   weekly_deliveries += 1
  weekly_wait = Weekly.WAIT
  _reset_weekly()
 if settle_deferred.is_valid():
  settle_deferred.call()
 if tutorial_complete:
  _advance_credit(false)
 _settling = false
 mission_resolved.emit()
 if was_weekly:
  weekly_resolved.emit(outcome,money_delta,reported_xp)
 return true

func crossed(door: StringName) -> void:
 if door == &"leave_home" and step == Step.EXIT:
  step = Step.MARKET
 elif door == &"market" and step == Step.MARKET:
  step = Step.MERCHANT

func can_talk(id: StringName) -> bool:
 return (id == &"merchant" and (step == Step.MERCHANT or shopping_unlocked)) \
  or (id == &"neighbor" and (has_package or mis003_unlocked or list_step == ListStep.DELIVER
   or can_approve_list_advance() or tutorial_complete))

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

func list_missing() -> Dictionary:
 return inventory.missing_for(LIST_ITEMS)

func list_missing_cost() -> int:
 var total := 0
 for item in list_missing():
  total += Inventory.price(item)
 return total

func list_help() -> ListHelp:
 return _needed_list_help() if _help_seconds >= HELP_DELAY-0.000001 else ListHelp.NONE

func _needed_list_help() -> ListHelp:
 if list_step != ListStep.BUY or list_advance_approved or balance >= list_missing_cost():
  return ListHelp.NONE
 return ListHelp.BANK if can_request_credit else ListHelp.NEIGHBOR

func can_accept_list() -> bool:
 # The tutorial stays at 10:00. Both help routes fit within the 600-second purchase window.
 return mis003_unlocked and (market_open or list_missing().is_empty())

func accept_list() -> bool:
 if not can_accept_list() or not begin_mission(LIST_ITEMS,{},true):
  return false
 list_step = ListStep.BUY
 list_remaining = LIST_LIMIT
 _update_list_purchase()
 return true

func can_approve_list_advance() -> bool:
 return _needed_list_help() == ListHelp.NEIGHBOR

func approve_list_advance() -> bool:
 if not can_approve_list_advance():
  return false
 list_advance_approved = true
 _help_seconds = 0.0
 return true

func list_advance_covers(item: String, quantity: int) -> bool:
 return list_step == ListStep.BUY and list_advance_approved and quantity > 0 and quantity <= list_missing().get(item,0)

func buy_advanced_item(item: String, quantity: int) -> bool:
 if not list_advance_covers(item,quantity) or not inventory.receive(item,quantity,true):
  return false
 list_advance_paid += Inventory.price(item)*quantity
 _update_list_purchase()
 return true

func _update_list_purchase() -> void:
 if list_step != ListStep.BUY:
  return
 if inventory.can_finish(true):
  list_step = ListStep.DELIVER
  list_remaining = 0.0
  _mission_credit = false
 if _needed_list_help() == ListHelp.NONE:
  _help_seconds = 0.0

func _reset_list_attempt() -> void:
 list_remaining = 0.0
 list_advance_approved = false
 list_advance_paid = 0
 _help_seconds = 0.0

func deliver_list() -> bool:
 return list_step == ListStep.DELIVER and finish_mission(Outcome.SUCCESS,LIST_PAY-list_advance_paid,LIST_EXPERIENCE)

func offer_mail() -> StringName:
 if not tutorial_complete or mission_active or mail_wait > 0.0:
  return &""
 if mail_offer == &"":
  var destinations := MAIL_METRES.keys()
  destinations.erase(last_mail_destination)
  mail_offer = destinations.pick_random()
 return mail_offer

func mail_base_pay() -> int:
 var metres: float = MAIL_METRES[mail_offer]
 return 8 if metres < 75.0 else (12 if metres < 175.0 else 16)

func mail_night_bonus() -> int:
 return _night_bonus(mail_base_pay())

func _night_bonus(pay: int) -> int:
 @warning_ignore("integer_division")
 return pay / 4 if minutes >= 22*60 or minutes < 6*60 else 0

func accept_mail() -> bool:
 if not tutorial_complete or mail_wait > 0.0 or not MAIL_METRES.has(mail_offer) \
  or not begin_mission({"envelope":1},{"envelope":1}):
  return false
 mail_destination = mail_offer
 mail_reward = mail_base_pay() + mail_night_bonus()
 mail_offer = &""
 return true

func deliver_mail(id: StringName) -> bool:
 return mail_destination != &"" and id == mail_destination \
  and finish_mission(Outcome.SUCCESS,mail_reward,MAIL_EXPERIENCE)

func offer_urgent() -> void:
 if not tutorial_complete or mission_active or urgent_wait > 0.0 or not urgent_offer.is_empty():
  return
 var points := Urgent.POINTS.duplicate()
 points.shuffle()
 urgent_offer = points.slice(0,randi_range(2,points.size()))
 urgent_quote = Urgent.quote(urgent_offer)

func urgent_night_bonus() -> int:
 return _night_bonus(urgent_quote.pay)

func accept_urgent() -> bool:
 if not tutorial_complete or urgent_wait > 0.0 or urgent_offer.is_empty() \
  or not begin_mission({"bag":urgent_offer.size()}):
  return false
 urgent_pending = urgent_offer
 urgent_total = urgent_pending.size()
 urgent_remaining = urgent_quote.seconds
 urgent_reward = urgent_quote.pay+urgent_night_bonus()
 urgent_xp = urgent_quote.xp
 urgent_offer = []
 urgent_quote = {}
 return true

func collect_urgent(id: StringName) -> bool:
 if id not in urgent_pending or not inventory.receive("bag",1,true):
  return false
 urgent_pending.erase(id)
 return true

func deliver_urgent() -> bool:
 return urgent_total > 0 and urgent_pending.is_empty() \
  and finish_mission(Outcome.SUCCESS,urgent_reward,urgent_xp)

func _reset_urgent() -> void:
 urgent_offer.clear()
 urgent_quote.clear()
 urgent_pending.clear()
 urgent_total = 0
 urgent_remaining = 0.0
 urgent_reward = 0
 urgent_xp = 0

func offer_weekly() -> void:
 if tutorial_complete and not mission_active and weekly_wait == 0.0 and weekly_offer.is_empty():
  weekly_offer = Weekly.draw(xp)

func weekly_missing() -> Dictionary:
 return inventory.missing_for(weekly_order if weekly_active else weekly_offer)

func weekly_missing_cost() -> int:
 return Weekly.cost(weekly_missing())

func weekly_blocker() -> WeeklyBlocker:
 if not tutorial_complete or mission_active or weekly_wait > 0.0 or weekly_offer.is_empty():
  return WeeklyBlocker.UNAVAILABLE
 var cost := weekly_missing_cost()
 if cost > balance+credit.available_principal(xp):
  return WeeklyBlocker.FUNDS
 if cost > 0 and not Weekly.purchase_fits(minutes*ACTIVE_SECONDS_PER_MINUTE+_clock_seconds,
  1440*ACTIVE_SECONDS_PER_MINUTE,MARKET_OPEN*ACTIVE_SECONDS_PER_MINUTE,
  MARKET_CLOSE*ACTIVE_SECONDS_PER_MINUTE,Weekly.quote(weekly_offer).seconds,cost > balance):
  return WeeklyBlocker.ROUTE
 return WeeklyBlocker.NONE

func accept_weekly() -> bool:
 if weekly_blocker() != WeeklyBlocker.NONE or not begin_mission(weekly_offer,{},true):
  return false
 weekly_order = weekly_offer
 weekly_offer = {}
 weekly_remaining = Weekly.quote(weekly_order).seconds
 _update_weekly_purchase()
 return true

func deliver_weekly() -> bool:
 if not weekly_delivery:
  return false
 var quote := Weekly.quote(weekly_order)
 return finish_mission(Outcome.SUCCESS,quote.pay,quote.xp)

func _update_weekly_purchase() -> bool:
 if not weekly_active:
  return false
 if weekly_delivery:
  weekly_remaining = 0.0
  _mission_credit = false
 elif weekly_remaining < 0.000001:
  return finish_mission(Outcome.EXPIRED,0,-Weekly.PENALTY)
 elif weekly_missing_cost() > balance+credit.available_principal(xp):
  return finish_mission(Outcome.FAILURE,0,-Weekly.PENALTY)
 return false

func _reset_weekly() -> void:
 weekly_offer.clear()
 weekly_order.clear()
 weekly_remaining = 0.0

func advance_time(delta: float) -> bool:
 if list_step == ListStep.BUY:
  list_remaining = maxf(0.0,list_remaining-delta)
  if list_remaining <= 0.000001:
   return finish_mission(Outcome.EXPIRED)
  if _needed_list_help() != ListHelp.NONE:
   _help_seconds = minf(HELP_DELAY,_help_seconds+delta)
 elif tutorial_complete:
  mail_wait = maxf(0.0,mail_wait-delta)
  if mail_wait < 0.000001:
   mail_wait = 0.0
  urgent_wait = maxf(0.0,urgent_wait-delta)
  if urgent_wait < 0.000001:
   urgent_wait = 0.0
  weekly_wait = maxf(0.0,weekly_wait-delta)
  if weekly_wait < 0.000001:
   weekly_wait = 0.0
  _clock_seconds += delta
  var elapsed := floori((_clock_seconds+0.000001)/ACTIVE_SECONDS_PER_MINUTE)
  if elapsed > 0:
   _clock_seconds = maxf(0.0,_clock_seconds-elapsed*ACTIVE_SECONDS_PER_MINUTE)
   minutes += elapsed
   if minutes >= 1440:
    @warning_ignore("integer_division")
    var days := minutes / 1440
    date = Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_datetime_string(date))+days*86400)
    minutes %= 1440
   if credit.total > 0 and _advance_credit(mission_active):
    bank_settled_outside_mission.emit()
  if urgent_total > 0:
   urgent_remaining = maxf(0.0,urgent_remaining-delta)
   if urgent_remaining < 0.000001:
    return finish_mission(Outcome.EXPIRED,0,-Urgent.PENALTY)
  if weekly_active and not weekly_delivery:
   weekly_remaining -= delta
   return _update_weekly_purchase()
 return false

func clock_minute() -> int:
 return Credit.minute_at(date,minutes)

func _advance_credit(defer_collection: bool) -> bool:
 var report := credit.advance(clock_minute(),defer_collection,balance,xp)
 balance -= report.charged
 if report.xp_lost > 0:
  xp -= report.xp_lost
 var settled: bool = report.charged > 0 or report.cancelled > 0
 if settled or not report.reminders.is_empty() or not report.deferred.is_empty():
  bank_activity.emit(report)
 return settled

func time_label() -> String:
 return "%02d:%02d" % [minutes / 60.0, minutes % 60]
