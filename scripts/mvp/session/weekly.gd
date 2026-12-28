extends RefCounted

const Inventory = preload("res://scripts/mvp/session/inventory.gd")
const ID := "MIS-006"
const WAIT := 180.0
const PENALTY := 2
const PRODUCTS := ["water","apple","bread","juice","milk","rice"]

# Rounded walking times to the market door from the D5 district route trial.
const DIRECT_TO_DOOR := 36.0
const VIA_BANK_TO_DOOR := 36.0
const BANK_SERVICE := 15.0
const MARKET_SERVICE := 15.0

static func draw(xp: int) -> Dictionary:
 var types := 2+mini(2,Inventory.slots_at_xp(xp))
 var products := PRODUCTS.duplicate()
 products.shuffle()
 var items := {}
 for index in types:
  items[products[index]] = randi_range(1,3)
 return items

static func cost(items: Dictionary) -> int:
 var total := 0
 for item in items:
  total += Inventory.price(item)*items[item]
 return total

static func quote(items: Dictionary) -> Dictionary:
 var units := 0
 for quantity in items.values():
  units += quantity
 var difficulty := items.size()+units
 return {"seconds":240+30*difficulty,"pay":cost(items)+2+2*difficulty,"xp":3+difficulty}

static func purchase_fits(clock: float, day: float, opens: float, closes: float,
  seconds: float, needs_bank: bool) -> bool:
 var arrival := clock+(VIA_BANK_TO_DOOR+BANK_SERVICE if needs_bank else DIRECT_TO_DOOR)
 var entry := arrival
 if arrival < opens:
  entry = opens
 elif arrival >= closes:
  entry = day+opens
 # Entry must fit opening hours. Once inside, closing does not end the visit.
 return entry-clock+MARKET_SERVICE < seconds
