extends PanelContainer

const Session = preload("res://scripts/mvp/session/session.gd")
const Credit = Session.Credit
const MINT := Color("71f1d2")
const GOLD := Color("ffda81")

var session: Session
var summary: Label
var rows: ItemList
var heading: Label
var detail: Label
var keys: Label
var receipt: Label
var selected := 0
var principal := Credit.TUTORIAL_PRINCIPAL
var reviewing := false
var confirmed := false
var loans: Array[Dictionary] = []

func _ready() -> void:
 hide()
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 offset_left = -430
 offset_right = 430
 offset_top = -166
 offset_bottom = 258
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
 caption(content,30,MINT).text = tr("Banco de Barrio Brisa")
 summary = caption(content,18)
 var columns := HBoxContainer.new()
 columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
 columns.add_theme_constant_override("separation",22)
 content.add_child(columns)
 rows = ItemList.new()
 rows.custom_minimum_size.x = 280
 rows.focus_mode = Control.FOCUS_NONE
 rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
 rows.add_theme_font_size_override("font_size",19)
 rows.add_theme_constant_override("v_separation",8)
 var highlight := StyleBoxFlat.new()
 highlight.bg_color = Color("24536a")
 highlight.set_corner_radius_all(5)
 rows.add_theme_stylebox_override("selected",highlight)
 columns.add_child(rows)
 var operation := VBoxContainer.new()
 operation.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 operation.add_theme_constant_override("separation",10)
 columns.add_child(operation)
 heading = caption(operation,24)
 detail = caption(operation,18)
 detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 receipt = caption(content,17,GOLD)
 keys = caption(content,17,MINT)

func caption(parent: Control, size: int, color := Color.WHITE) -> Label:
 var label := Label.new()
 label.add_theme_font_size_override("font_size",size)
 label.add_theme_color_override("font_color",color)
 label.mouse_filter = Control.MOUSE_FILTER_IGNORE
 parent.add_child(label)
 return label

func open(current: Session) -> void:
 session = current
 selected = 0
 principal = maxi(1,session.weekly_shortfall) if session.weekly_active else Credit.TUTORIAL_PRINCIPAL
 reviewing = false
 confirmed = false
 receipt.text = ""
 render()
 show()

func back() -> bool:
 if not reviewing:
  return false
 reviewing = false
 render()
 return true

func handle(key: Key) -> void:
 if reviewing:
  match key:
   KEY_LEFT: confirmed = false
   KEY_RIGHT: confirmed = true
   KEY_ENTER:
    reviewing = false
    if confirmed:
     apply_operation()
 else:
  match key:
   KEY_UP: selected = maxi(0,selected-1)
   KEY_DOWN: selected = mini(loans.size(),selected+1)
   KEY_LEFT, KEY_RIGHT:
    if selected == 0 and session.weekly_active and session.can_request_credit:
     principal += 1 if key == KEY_RIGHT else -1
   KEY_ENTER:
    if blocker().is_empty():
     reviewing = true
     confirmed = false
     receipt.text = ""
 render()

func apply_operation() -> void:
 if selected == 0:
  receipt.text = tr("Has recibido %d urbanitos.") % principal if session.request_credit(principal) else blocker()
 else:
  var loan := loans[selected-1]
  if session.repay_loan(loan.id):
   receipt.text = tr("Préstamo %d liquidado. Has pagado %d urbanitos.") % [loan.id,Credit.due(loan)]
  else:
   receipt.text = tr("No se pudo devolver el préstamo.")

func blocker() -> String:
 if selected == 0:
  if not session.credit_enabled:
   return tr("El crédito está disponible durante los encargos que requieren dinero.")
  if not session.can_request_credit:
   return tr("El margen de deuda es insuficiente para conceder este préstamo.")
 else:
  var missing := Credit.due(loans[selected-1])-session.balance
  if missing > 0:
   return tr("Saldo insuficiente. Faltan %d urbanitos.") % missing
 return ""

func render() -> void:
 summary.text = tr("Saldo  %d   ·   Deuda con intereses  %d   ·   Límite  %d   (urbanitos)") % [
  session.balance,session.credit.total,Credit.limit(session.xp)]
 loans = session.credit.loans()
 selected = mini(selected,loans.size())
 rows.clear()
 rows.add_item(tr("Solicitar préstamo"))
 for loan in loans:
  rows.add_item(tr("Préstamo %d   ·   %d") % [loan.id,Credit.due(loan)])
 rows.select(selected)
 rows.ensure_current_is_visible()
 var limit_text := tr("Margen de deuda  %d\nCapital que admite el margen  %d") % [
  session.credit.margin(session.xp),session.credit.available_principal(session.xp)]
 var unavailable := blocker()
 if selected == 0:
  heading.text = tr("Solicitar préstamo")
  detail.text = limit_text
  if session.credit_enabled:
   if session.weekly_active:
    principal = clampi(principal,1,maxi(1,session.credit.available_principal(session.xp)))
   var interest := Credit.interest(principal)
   var due := principal + interest
   detail.text += tr("\n\nRecibes  %d   ·   Interés  %d  ·   Devuelves  %d") % [principal,interest,due]
   if reviewing:
    heading.text = tr("Confirmar solicitud")
    detail.text = tr("Recibes  %d   ·   Interés  %d   ·   Devuelves  %d\nDeuda total tras el préstamo  %d\n\nSi te retrasas, el banco te avisará antes de intentar cobrar. Si entonces falta saldo, perderás XP y se cancelará el préstamo.") % [
     principal,interest,due,session.credit.total+due]
  elif loans.is_empty():
   detail.text += "\n\n" + tr("No tienes préstamos activos.")
 else:
  var loan := loans[selected-1]
  heading.text = tr("Devolver préstamo %d") % loan.id
  detail.text = tr("Capital  %d   ·   Interés  %d\nDevolución íntegra  %d") % [loan.principal,loan.interest,Credit.due(loan)]
  if reviewing:
   detail.text += tr("\nSaldo tras el pago  %d   ·   Deuda restante  %d") % [
    session.balance-Credit.due(loan),session.credit.total-Credit.due(loan)]
 if reviewing:
  detail.text += "\n\n" + (tr("Cancelar      › Confirmar") if confirmed else tr("› Cancelar      Confirmar"))
  keys.text = tr("Izq. / Der.  Elegir     Intro  Aceptar     Esc  Volver")
 else:
  keys.text = tr("Arriba / Abajo  Elegir     Esc  Cerrar") if not loans.is_empty() else tr("Esc  Cerrar")
  if unavailable.is_empty():
   if selected == 0 and session.weekly_active:
    keys.text += tr("     Izq. / Der.  Importe")
   keys.text += tr("     Intro  Revisar")
  else:
   detail.text += "\n\n" + unavailable
