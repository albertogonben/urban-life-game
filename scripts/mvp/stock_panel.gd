extends PanelContainer

const Session = preload("res://scripts/mvp/session/session.gd")
const Inventory = Session.Inventory
const PRODUCTS := ["bread","water","apple","milk","rice","juice"]
const NAMES := {
 "bread":"Pan", "water":"Agua", "apple":"Manzana", "milk":"Leche", "rice":"Arroz", "juice":"Zumo",
 "parcel":"Paquete", "empty_box":"Caja vacía", "envelope":"Sobre", "bag":"Bolsa"
}
const DRINKS := ["water","milk","juice"]
const MINT := Color("71f1d2")
const GOLD := Color("ffda81")
enum Page { INVENTORY, SHOP }
enum Action { NONE, BUY, DISCARD, EXPAND }

signal phone_mission_requested
signal phone_back_requested

var page := Page.INVENTORY
var from_shop := false
var from_phone := false
var shop_index := 0
var inventory_index := 0
var quantity := 1
var action := Action.NONE
var confirm := false
var mission_detail := false
var shop_message := ""
var inventory_message := ""
var session: Session
var title: Label
var summary: Label
var rows: ItemList
var lock_icon: ImageTexture
var item_title: Label
var detail: Label
var message: Label
var keys: Label
var columns := BoxContainer.new()
var phone_mission := Button.new()
var phone_back := Button.new()

func _ready() -> void:
 hide()
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 var frame := StyleBoxFlat.new()
 frame.bg_color = Color("0d2032f6")
 frame.set_corner_radius_all(14)
 frame.set_border_width_all(1)
 frame.border_color = Color("3c6677")
 frame.set_content_margin_all(22)
 add_theme_stylebox_override("panel",frame)
 var content := VBoxContainer.new()
 content.add_theme_constant_override("separation",10)
 add_child(content)
 title = caption(content,30,MINT)
 summary = caption(content,18)
 columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
 columns.add_theme_constant_override("separation",24)
 content.add_child(columns)
 rows = ItemList.new()
 rows.custom_minimum_size.x = 280
 rows.focus_mode = Control.FOCUS_NONE
 rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
 rows.add_theme_font_size_override("font_size",19)
 rows.add_theme_constant_override("v_separation",8)
 var selection := StyleBoxFlat.new()
 selection.bg_color = Color("24536a")
 selection.set_corner_radius_all(5)
 rows.add_theme_stylebox_override("selected",selection)
 rows.item_selected.connect(select_inventory_row)
 lock_icon = make_lock_icon()
 columns.add_child(rows)
 var item := VBoxContainer.new()
 item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 item.add_theme_constant_override("separation",8)
 columns.add_child(item)
 item_title = caption(item,24)
 detail = caption(item,18)
 detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 message = caption(content,17,GOLD)
 message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 keys = caption(content,17,MINT)
 phone_mission.text = tr("Intro · Consultar encargo")
 phone_mission.custom_minimum_size.y = 36
 phone_mission.pressed.connect(phone_mission_requested.emit)
 content.add_child(phone_mission)
 phone_back.text = tr("Esc · Volver")
 phone_back.custom_minimum_size.y = 36
 phone_back.pressed.connect(phone_back_requested.emit)
 content.add_child(phone_back)
 layout_for(false)

func make_lock_icon() -> ImageTexture:
 var pixels := Image.create_empty(16,18,false,Image.FORMAT_RGBA8)
 pixels.fill_rect(Rect2i(4,1,8,2),GOLD)
 pixels.fill_rect(Rect2i(4,3,2,6),GOLD)
 pixels.fill_rect(Rect2i(10,3,2,6),GOLD)
 pixels.fill_rect(Rect2i(1,8,14,10),GOLD)
 pixels.fill_rect(Rect2i(7,11,2,4),Color("0d2032"))
 return ImageTexture.create_from_image(pixels)

func caption(parent: Control, font_size: int, color := Color.WHITE) -> Label:
 var label := Label.new()
 label.add_theme_font_size_override("font_size",font_size)
 label.add_theme_color_override("font_color",color)
 label.mouse_filter = Control.MOUSE_FILTER_IGNORE
 parent.add_child(label)
 return label

func layout_for(on_phone: bool) -> void:
 from_phone = on_phone
 set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT if on_phone else Control.PRESET_CENTER)
 offset_left = -410 if on_phone else -440
 offset_right = -24 if on_phone else 440
 offset_top = -300 if on_phone else -170
 offset_bottom = 300 if on_phone else 294
 columns.vertical = on_phone
 columns.add_theme_constant_override("separation",10 if on_phone else 24)
 rows.custom_minimum_size = Vector2(0,116) if on_phone else Vector2(280,0)
 rows.size_flags_vertical = Control.SIZE_EXPAND_FILL if on_phone else Control.SIZE_FILL
 rows.mouse_filter = Control.MOUSE_FILTER_STOP if on_phone else Control.MOUSE_FILTER_IGNORE
 keys.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if on_phone else TextServer.AUTOWRAP_OFF
 summary.autowrap_mode = keys.autowrap_mode
 phone_back.visible = on_phone
 phone_mission.hide()

func select_inventory_row(index: int) -> void:
 if from_phone and action == Action.NONE:
  inventory_index = index
  render()

func open_inventory(current: Session, over_shop: bool, on_phone := false) -> void:
 layout_for(on_phone)
 session = current
 page = Page.INVENTORY
 from_shop = over_shop
 mission_detail = false
 inventory_index = 0
 inventory_message = ""
 render()
 show()

func open_shop(current: Session) -> void:
 layout_for(false)
 session = current
 shop_index = 0
 quantity = 1
 shop_message = ""
 return_to_shop()
 show()

func return_to_shop() -> void:
 page = Page.SHOP
 render()

func back() -> bool:
 if action != Action.NONE:
  action = Action.NONE
 elif mission_detail:
  mission_detail = false
 else:
  return false
 render()
 return true

func handle(key: Key) -> void:
 if action != Action.NONE:
  match key:
   KEY_LEFT: confirm = false
   KEY_RIGHT: confirm = true
   KEY_ENTER:
    if confirm:
     apply_action()
    action = Action.NONE
 elif not mission_detail:
  if page == Page.SHOP:
   shop_input(key)
  else:
   inventory_input(key)
 render()

func shop_input(key: Key) -> void:
 match key:
  KEY_UP, KEY_DOWN:
   var next := clampi(shop_index + (-1 if key == KEY_UP else 1),0,PRODUCTS.size()-1)
   if next != shop_index:
    quantity = 1
    shop_index = next
  KEY_LEFT, KEY_RIGHT:
   quantity = clampi(quantity + (-1 if key == KEY_LEFT else 1),1,session.capacity)
  KEY_ENTER:
   if shop_blocker().is_empty():
    review(Action.BUY)

func inventory_input(key: Key) -> void:
 if key == KEY_TAB and (session.weekly_active or session.list_step in [Session.ListStep.BUY,Session.ListStep.DELIVER]):
  consult_mission()
  return
 if key == KEY_SPACE and session.balance >= session.inventory.next_slot_price:
  review(Action.EXPAND)
  return
 var units := session.inventory.units()
 if units.is_empty():
  return
 if key in [KEY_UP,KEY_DOWN]:
  inventory_index = clampi(inventory_index + (-1 if key == KEY_UP else 1),0,units.size()-1)
  return
 var unit := units[inventory_index]
 if unit.protected:
  if key == KEY_ENTER:
   consult_mission()
 elif key == KEY_ENTER and session.inventory.remove(unit.id,"consume"):
  inventory_message = tr("Has consumido %s y liberado un hueco.") % tr(NAMES[unit.item])
 elif key == KEY_DELETE and Inventory.allows(unit.item,"discard"):
  review(Action.DISCARD)

func consult_mission() -> void:
 if from_phone:
  phone_mission_requested.emit()
 else:
  mission_detail = true

func review(next: Action) -> void:
 action = next
 confirm = false
 if page == Page.SHOP:
  shop_message = ""
 else:
  inventory_message = ""

func apply_action() -> void:
 match action:
  Action.BUY:
   var product: String = PRODUCTS[shop_index]
   var paid := Inventory.price(product)*quantity
   var covered := session.list_advance_covers(product,quantity)
   var bought := session.buy_advanced_item(product,quantity) if covered else session.buy_item(product,quantity)
   if bought and covered:
    shop_message = tr("La vecina ha pagado %s · Descuento acumulado de %d urbanitos") % [
     tr(NAMES[product]),session.list_advance_paid]
    quantity = 1
   elif bought:
    shop_message = tr("Compra realizada · %d × %s · Total %s\nSaldo %s · %d huecos libres") % [
     quantity,tr(NAMES[product]),currency(paid),currency(session.balance),session.free_slots]
    quantity = 1
   else:
    shop_message = shop_blocker()
    if shop_message.is_empty():
     shop_message = tr("La compra ya no está disponible.")
  Action.DISCARD:
   var unit := session.inventory.units()[inventory_index]
   if session.inventory.remove(unit.id,"discard"):
    inventory_message = tr("Has descartado %s y liberado un hueco.") % tr(NAMES[unit.item])
  Action.EXPAND:
   var paid := session.inventory.next_slot_price
   if session.buy_slot():
    inventory_message = tr("Has ganado un hueco por %d urbanitos. Capacidad total %d.") % [paid,session.capacity]
   else:
    inventory_message = tr("Saldo insuficiente para ampliar la mochila.")

func currency(amount: int) -> String:
 return tr_n("%d urbanito","%d urbanitos",amount) % amount

func shop_blocker() -> String:
 var reasons := PackedStringArray()
 var missing_space := quantity-session.free_slots
 if missing_space > 0:
  reasons.append(tr("Libera %d huecos en la mochila.") % missing_space)
 var missing_money := quantity*Inventory.price(PRODUCTS[shop_index])-session.balance
 if missing_money > 0 and not session.list_advance_covers(PRODUCTS[shop_index],quantity):
  reasons.append(tr("Saldo insuficiente. Importe pendiente %s.") % currency(missing_money))
 return "\n".join(reasons)

func render() -> void:
 rows.clear()
 if page == Page.SHOP:
  render_shop()
 else:
  render_inventory()
 if rows.item_count > 0:
  rows.select(shop_index if page == Page.SHOP else inventory_index)
  rows.ensure_current_is_visible()
 if action != Action.NONE:
  match action:
   Action.BUY: item_title.text = tr("Revisar la compra")
   Action.DISCARD: item_title.text = tr("¿Descartar %s?") % item_title.text
   Action.EXPAND:
    item_title.text = tr("¿Ampliar la mochila?")
    detail.text = tr("Un hueco permanente por %d urbanitos.\nCapacidad tras la compra   %d") % [
     session.inventory.next_slot_price,session.capacity+1]
  detail.text += "\n\n" + (tr("Cancelar      › Confirmar") if confirm else tr("› Cancelar      Confirmar"))
  keys.text = tr("Izq. / Der.  Elegir     Intro  Aceptar     Esc  Volver")

func render_shop() -> void:
 title.text = tr("Mercado Brisa")
 summary.text = tr("%s   ·   Horario 08:00–20:00   ·   %s   ·   %d huecos libres") % [
  session.time_label(),currency(session.balance),session.free_slots]
 if session.minutes >= 20*60:
  summary.text += tr("\nPuedes seguir comprando hasta salir.")
 for product in PRODUCTS:
  var covered := tr("   ·   Adelanto") if session.list_advance_covers(product,1) else ""
  rows.add_item("%s   ·   %s%s" % [tr(NAMES[product]),currency(Inventory.price(product)),covered])
 var product: String = PRODUCTS[shop_index]
 var price := Inventory.price(product)*quantity
 var owned := 0
 for unit in session.inventory.units():
  if unit.item == product:
   owned += 1
 item_title.text = tr(NAMES[product])
 detail.text = tr("Unidades   ‹  %d  ›\nEn la mochila   %d\n\nTotal   %s") % [quantity,owned,currency(price)]
 var blocker := shop_blocker()
 if session.list_advance_covers(product,quantity):
  detail.text += "\n" + tr("Paga la vecina · Tu saldo queda en %d urbanitos\nRecompensa tras este descuento   %d urbanitos") % [
   session.balance,Session.LIST_PAY-session.list_advance_paid-price]
  if not blocker.is_empty():
   detail.text += "\n\n" + blocker
 elif blocker.is_empty():
  detail.text += "\n" + tr("Saldo previsto   %s\nHuecos libres previstos   %d") % [
   currency(session.balance-price),session.free_slots-quantity]
 else:
  detail.text += "\n\n" + blocker
 message.text = shop_message
 keys.text = tr("Arriba / Abajo  Elegir     Izq. / Der.  Cantidad     I  Mochila     Esc  Salir")
 if blocker.is_empty():
  keys.text = tr("Arriba / Abajo  Elegir     Izq. / Der.  Cantidad     Intro  Revisar     I  Mochila     Esc  Salir")

func render_inventory() -> void:
 title.text = tr("Mochila")
 var units := session.inventory.units()
 inventory_index = clampi(inventory_index,0,maxi(0,units.size()-1))
 summary.text = (tr("%d de %d huecos ocupados · %s") % [units.size(),session.capacity,currency(session.balance)]
  if from_phone else tr("%d de %d huecos ocupados   ·   %s   ·   %d XP") % [
  units.size(),session.capacity,currency(session.balance),session.xp])
 for index in units.size():
  var unit := units[index]
  rows.add_item("%02d   %s" % [index+1,tr(NAMES[unit.item])],lock_icon if unit.protected else null)
 message.text = inventory_message
 keys.text = "" if from_phone else tr("Esc  Volver")
 var list_active := session.weekly_active or session.list_step in [Session.ListStep.BUY,Session.ListStep.DELIVER]
 phone_mission.visible = from_phone and action == Action.NONE and (
  list_active or (not units.is_empty() and units[inventory_index].protected))
 if list_active and mission_detail:
  item_title.text = tr("Pedido de la semana") if session.weekly_active else tr("La primera lista")
  detail.text = weekly_status(session) if session.weekly_active else list_status(session)
  keys.text = tr("Esc  Volver a la mochila")
  return
 if list_active:
  keys.text += tr("     Tab  Consultar la lista")
 if units.size() > 1:
  keys.text = tr("Arriba / Abajo  Elegir     ") + keys.text
 item_title.text = tr("La mochila está vacía")
 if not units.is_empty():
  var unit := units[inventory_index]
  item_title.text = tr(NAMES[unit.item])
  if unit.protected:
   detail.text = tr("Objeto prestado y protegido para un encargo.") if unit.loaned else tr("Objeto propio protegido para un encargo.")
   if mission_detail:
    item_title.text = tr("Encargo activo")
    if session.has_package:
     item_title.text = tr("Primer reparto")
     detail.text += "\n" + tr("Entrega el paquete a la vecina de la plaza.")
    elif session.box_step == Session.BoxStep.RETURN:
     item_title.text = tr("Cajas de vuelta")
     detail.text += "\n" + tr("Devuelve la caja a Mercado Brisa. Si está cerrado, usa la recepción exterior.")
    keys.text = tr("Esc  Volver a la mochila")
    return
   if not from_phone:
    keys.text += tr("     Intro  Consultar encargo")
  else:
   detail.text = tr("Alimentación")
   if Inventory.allows(unit.item,"consume"):
    keys.text += tr("     Intro  Beber") if unit.item in DRINKS else tr("     Intro  Comer")
   if Inventory.allows(unit.item,"discard"):
    keys.text += tr("     Supr  Descartar")
 else:
  detail.text = ""
 detail.text += "\n\n" if not detail.text.is_empty() else ""
 detail.text += tr("Próximo hueco   %d urbanitos") % session.inventory.next_slot_price
 if session.balance >= session.inventory.next_slot_price:
  keys.text += tr("     Espacio  Ampliar")
 else:
  detail.text += "\n" + tr("Saldo insuficiente para ampliar.")

static func list_products(session: Session) -> String:
 var names := PackedStringArray()
 var missing := session.list_missing()
 for item in Session.LIST_ITEMS:
  if missing.has(item):
   names.append(TranslationServer.translate("Una barra de pan" if item == "bread" else "Una botella de leche"))
 return " · ".join(names)

static func list_status(session: Session) -> String:
 if session.list_step == Session.ListStep.DELIVER:
  return TranslationServer.translate("Entrega el pan y la leche a la vecina de la plaza")
 var seconds := ceili(session.list_remaining-0.000001)
 @warning_ignore("integer_division")
 var countdown := TranslationServer.translate("Compra · %02d:%02d") % [seconds / 60,seconds % 60]
 var text := "%s\n%s" % [list_products(session),countdown]
 match session.list_help():
  Session.ListHelp.BANK:
   text += "\n" + TranslationServer.translate("Te faltan %d urbanitos. Pide 10 en el banco y devuelve 11.") % [
    session.list_missing_cost()-session.balance]
  Session.ListHelp.NEIGHBOR:
   text += "\n" + TranslationServer.translate("Habla con la vecina. Puede dejar pagado lo que falta.")
 if session.list_advance_approved:
  text += "\n" + TranslationServer.translate("Recoge los productos pendientes en Mercado Brisa.")
 return text

static func weekly_products(order: Dictionary, missing: Dictionary) -> String:
 var rows := PackedStringArray()
 for item in PRODUCTS:
  if order.has(item):
   rows.append(TranslationServer.translate("%s: %d/%d") % [
    TranslationServer.translate(NAMES[item]),order[item]-missing.get(item,0),order[item]])
 return "  ·  ".join(rows)

static func weekly_status(session: Session) -> String:
 var rows := weekly_products(session.weekly_order,session.weekly_missing())
 if session.weekly_delivery:
  return rows + "\n" + TranslationServer.translate("Entrega el pedido a la vecina · Sin límite")
 var seconds := ceili(session.weekly_remaining)
 @warning_ignore("integer_division")
 var text := TranslationServer.translate("Compra · %02d:%02d · Pendiente: %d urbanitos") % [
  seconds/60,seconds%60,session.weekly_missing_cost()]
 if session.weekly_shortfall > 0:
  text += "\n" + TranslationServer.translate("Pide %d urbanitos en el banco.") % session.weekly_shortfall
 return rows + "\n" + text
