extends RefCounted

const TUTORIAL_PRINCIPAL := 10
const UNIX_EPOCH_OFFSET_SECONDS := 62135596800
const LOAN_NUMBERS := ["id","principal","interest","issued_at","notices"]
var _loans: Array[Dictionary] = []
var _last_id := 0

var total: int:
 get:
  var amount := 0
  for loan in _loans:
   amount += due(loan)
  return amount

@warning_ignore("integer_division")
static func limit(xp: int) -> int:
 return 33 + 11 * (xp / 100)

@warning_ignore("integer_division")
static func interest(principal: int) -> int:
 return (principal + 9) / 10

static func due(loan: Dictionary) -> int:
 return loan.principal + loan.interest

func margin(xp: int) -> int:
 return maxi(0,limit(xp)-total)

@warning_ignore("integer_division")
func available_principal(xp: int) -> int:
 return margin(xp) * 10 / 11

# Whole game minutes since 0001-01-01. The game clock alone advances loan age.
@warning_ignore("integer_division")
static func minute_at(date: String, minutes: int) -> int:
 return (Time.get_unix_time_from_datetime_string(date) + UNIX_EPOCH_OFFSET_SECONDS) / 60 + minutes

func open_loan(principal: int, xp: int, issued_at: int, defer_age: bool) -> bool:
 if principal < 1 or principal > available_principal(xp):
  return false
 _last_id += 1
 _loans.append({
  "id":_last_id, "principal":principal, "interest":interest(principal),
  "issued_at":issued_at, "ages_from":null if defer_age else issued_at,
  "notices":0, "collection_pending":false
 })
 return true

func loans() -> Array[Dictionary]:
 return _loans.duplicate(true)

func start_deferred_loans(at: int) -> void:
 for loan in _loans:
  if loan.ages_from == null:
   loan.ages_from = at

func repay(id: int, balance: int) -> int:
 for index in _loans.size():
  var loan := _loans[index]
  if loan.id == id and due(loan) <= balance:
   _loans.remove_at(index)
   return due(loan)
 return 0

func snapshot() -> Dictionary:
 return {"last_id":_last_id,"loans":loans()}

func restore(data: Dictionary) -> void:
 _last_id = data.get("last_id",0)
 _loans.assign(data.get("loans",[]).duplicate(true))
