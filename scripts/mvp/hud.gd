extends CanvasLayer

const Session = preload("res://scripts/mvp/session/session.gd")
const Autosave = preload("res://scripts/mvp/storage/autosave.gd")
const StockPanel = preload("res://scripts/mvp/stock_panel.gd")
const BankPanel = preload("res://scripts/mvp/bank_panel.gd")
const BrisaMap = preload("res://scripts/mvp/brisa_map.gd")
const Phone = preload("res://scripts/mvp/phone.gd")
const OBJECTIVES := {
 Session.Step.EXIT:"Sal del apartamento", Session.Step.MARKET:"Ve a Mercado Brisa",
 Session.Step.MERCHANT:"Habla con el comerciante", Session.Step.DELIVERY:"Entrega el paquete a la vecina"}
const DESTINATIONS := {
 &"leave_home":"Salida", &"market":"Mercado Brisa", &"merchant":"Comerciante",
 &"leave_market":"Salida", &"neighbor":"Vecina de la plaza",
 &"box":"Zona de carga", &"box_drop":"Recepción exterior", &"bank":"Ventanilla del banco",
 &"olmos_mailbox":"Buzón de Los Olmos", &"pond_mailbox":"Buzón del estanque",
 &"arcade_collection":"Soportales", &"terrace_collection":"Terrazas",
 &"boulevard_collection":"Bulevar", &"warehouse_collection":"Muelles",
 &"courier":"Repartidor de la zona de carga"}
const MINT := Color("71f1d2")
const GOLD := Color("ffda81")
const INK := Color("0d2032ed")
enum Dialog { NONE, MENU, OFFER, DETAILS, THANKS, SHOP, INVENTORY, BOX_OFFER, BANK_GREETING, BANK, LIST_OFFER, LIST_ADVANCE, MAIL_OFFER, URGENT_OFFER, WEEKLY_OFFER }
enum Counter { PARCEL, BUY, BOX_OFFER, BOX_ROUTE, BOX_DELIVER }

class Icon extends Node2D:
 enum Shape { PIN, LEFT, RIGHT, PARCEL, CHECK }
 var shape := Shape.PIN

 func _draw() -> void:
  match shape:
   Shape.PIN:
    draw_circle(Vector2(0,-3),8,Color.WHITE)
    draw_colored_polygon([Vector2(-7,0),Vector2(7,0),Vector2(0,11)],Color.WHITE)
    draw_circle(Vector2(0,-3),3,INK)
   Shape.LEFT, Shape.RIGHT:
    var x := 5 if shape == Shape.RIGHT else -5
    draw_polyline([Vector2(-x,-8),Vector2(x,0),Vector2(-x,8)],Color.WHITE,3,true)
   Shape.PARCEL:
    draw_rect(Rect2(-8,-7,16,15),Color.WHITE,false,2)
    draw_line(Vector2(-8,-2),Vector2(8,-2),Color.WHITE,2)
    draw_line(Vector2(0,-7),Vector2(0,2),Color.WHITE,2)
   Shape.CHECK:
    draw_polyline([Vector2(-8,0),Vector2(-2,6),Vector2(9,-7)],Color.WHITE,3,true)

var pin := Icon.new()
var badge := Icon.new()
var dialog := Dialog.NONE
signal cue_requested(cue: String)
var pending_cue := ""
var bank_cue := false
var notice_left := 0.0
var notice_text := ""
var bank_notice_left := 0.0
var bank_report := {}
var objective: Label
var wallet: Label
var hint: Label
var marker: Label
var notice: Label
var banner: Label
var details: Label
var speech: Label
var actions: Label
var pause: Label
var warning: Label
var phone_hint: Label
var health: Label
var stock := StockPanel.new()
var bank := BankPanel.new()
var district_map := BrisaMap.new()
var phone := Phone.new()
var minimap := BrisaMap.View.new()
var bank_open: bool:
 get: return dialog in [Dialog.BANK_GREETING,Dialog.BANK]
var mission_dialog: bool:
 get: return dialog in [Dialog.LIST_OFFER,Dialog.LIST_ADVANCE,Dialog.MAIL_OFFER,Dialog.URGENT_OFFER,Dialog.WEEKLY_OFFER]
var counter_options: Array[Counter] = []
var counter_index := 0
var box_reward := false
var mail_reward := 0
var job_result_text := ""
var reward_notice := false

func card(size: int, color := Color.WHITE, accent := Color.TRANSPARENT) -> Label:
 var label := Label.new()
 var box := StyleBoxFlat.new()
 box.bg_color = INK
 box.set_corner_radius_all(10)
 box.set_content_margin_all(12)
 box.content_margin_left = 18
 box.content_margin_right = 18
 if accent.a > 0:
  box.border_width_left = 4
  box.border_color = accent
 label.add_theme_stylebox_override("normal",box)
 label.add_theme_font_size_override("font_size",size)
 label.add_theme_color_override("font_color",color)
 label.mouse_filter = Control.MOUSE_FILTER_IGNORE
 label.hide()
 add_child(label)
 return label

func _ready() -> void:
 objective = card(21,Color.WHITE,MINT)
 wallet = card(20,GOLD)
 hint = card(18)
 marker = card(17,MINT)
 notice = card(19,Color.WHITE,GOLD)
 for label in [marker,notice]:
  label.get_theme_stylebox("normal").content_margin_left = 44
 marker.add_child(pin)
 notice.add_child(badge)
 pin.position = Vector2(23,24)
 badge.position = Vector2(23,26)
 badge.modulate = GOLD
 banner = card(18,MINT)
 speech = card(20,Color.WHITE,MINT)
 actions = card(18,GOLD)
 details = card(18,Color.WHITE,MINT)
 pause = card(20)
 warning = card(17,Color.WHITE,GOLD)
 phone_hint = card(17,MINT)
 health = card(17,Color.WHITE,MINT)
 add_child(stock)
 add_child(bank)
 minimap.mini = true
 minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(minimap)
 minimap.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 minimap.offset_left = -172
 minimap.offset_right = -24
 minimap.offset_top = -198
 minimap.offset_bottom = -18
 add_child(district_map)
 add_child(phone)
 move_child($Fade,-1)

func show_text(label: Label, value: String, at: Vector2, align := 0.0) -> void:
 if label.text != value:
  label.text = value
  label.reset_size()
 label.position = (at - Vector2(label.size.x*align,0)).round()
 label.show()

func hide_exploration() -> void:
 for item in [objective,wallet,hint,marker,notice,pause,warning,phone_hint,health,minimap,$Prompt]:
  item.hide()

func open_counter(session: Session, box_available: bool) -> void:
 counter_options.clear()
 counter_options.append(Counter.BUY if session.shopping_unlocked else Counter.PARCEL)
 if box_available and session.mis002_unlocked:
  counter_options.append(Counter.BOX_OFFER)
 elif session.box_step == Session.BoxStep.COLLECT:
  counter_options.append(Counter.BOX_ROUTE)
 elif session.box_step == Session.BoxStep.RETURN:
  counter_options.append(Counter.BOX_DELIVER)
 counter_index = 0
 show_dialog(Dialog.MENU)

func show_dialog(next: Dialog, session: Session = null) -> void:
 dialog = next
 for item in [banner,speech,actions,details]:
  item.hide()
 if next != Dialog.BANK:
  bank.hide()
 else:
  stock.hide()
  return
 if next in [Dialog.SHOP,Dialog.INVENTORY]:
  return
 stock.hide()
 if next == Dialog.NONE:
  return
 var size := get_viewport().get_visible_rect().size
 var base := Vector2(size.x/2,size.y-18)
 var title := tr("Comerciante   /   Mercado Brisa")
 var line := ""
 var keys := ""
 match next:
  Dialog.MENU:
   var labels := {
    Counter.PARCEL:tr("Primer reparto"), Counter.BUY:tr("Comprar"),
    Counter.BOX_OFFER:tr("Cajas de vuelta"), Counter.BOX_ROUTE:tr("Ir a la zona de carga"),
    Counter.BOX_DELIVER:tr("Entregar caja")
   }
   var items := PackedStringArray()
   for index in counter_options.size():
    var prefix := ("›  " if index == counter_index else "    ") if counter_options.size() > 1 else ""
    items.append(prefix + labels[counter_options[index]])
   line = "\n".join(items)
   keys = tr("[Intro] Elegir      [Esc] Cerrar")
   if counter_options.size() > 1:
    keys = tr("Arriba / Abajo  Elegir     [Intro] Abrir     [Esc] Cerrar")
  Dialog.OFFER, Dialog.DETAILS:
   line = tr("¡Hola! No te había visto antes por el barrio. ¿Acabas de llegar?\nMe vendría bien que alguien llevara este paquete a una vecina que está en la plaza.\nTe pagaré 20 urbanitos por el recado.")
   title += tr("     ·     Muy fácil   /   Obligatoria   /   Coste 0   /   Sin plazo   /   +20 urbanitos y +10 XP")
   keys = tr("[Intro] Recibir paquete      [Tab] Ver detalles      [Esc] Cerrar")
   keys += tr("      ·      Guardado bloqueado hasta la entrega")
   if next == Dialog.DETAILS:
    show_text(details,tr("Bienvenida a Brisa\n\nReparto único de Mercado Brisa\nDestino   /   Vecina de la plaza\nPaquete protegido   /   1 hueco\nCoste pendiente   /   0 urbanitos\nPenalizaciones   /   Ninguna\nSin abandono ni caducidad"),Vector2(size.x-24,112),1)
    keys = tr("[Esc] Volver a la oferta")
  Dialog.THANKS:
   title = tr("Vecina   /   Plaza de Brisa")
   line = tr("¡Muchas gracias! Estaba esperando este paquete.\nSi estás buscando trabajo, seguro que encuentras a alguien por el barrio que necesite una mano.")
   keys = tr("[Intro] Continuar      [Esc] Cerrar")
  Dialog.BOX_OFFER:
   title = tr("Cajas de vuelta   /   Comerciante de Mercado Brisa")
   line = tr("El transportista se ha dejado una caja en la zona de carga.\nRecógela y tráela al mercado. Si está cerrado, déjala en la recepción exterior.\n\nRecogida única · Fácil · Coste 0 · Sin plazo · Sin penalizaciones\n1 hueco protegido · Recompensa de 25 urbanitos y 15 XP")
   keys = tr("[Intro] Aceptar      [Esc] Posponer     ·     Guardado bloqueado hasta la entrega")
  Dialog.BANK_GREETING:
   title = tr("Ventanilla   /   Banco de Barrio Brisa")
   line = tr("Hola. Aquí puedes consultar el crédito y devolver tus préstamos.")
   keys = tr("[Intro] Operaciones      [Esc] Cerrar")
  Dialog.LIST_OFFER:
   title = tr("La primera lista   /   Vecina de la plaza")
   line = tr("¿Me traes una barra de pan y una botella de leche? También me sirven las de tu mochila.\n\nEncargo único · Fácil · Tras Cajas de vuelta · Mercado de 08:00 a 20:00\nCoste pendiente: %d urbanitos · Recompensa: 30 urbanitos y 20 XP\n10 minutos activos para reunir lo que falte. Entrega en la plaza sin límite.\nPenalizaciones: ninguna. Si caduca, conservas lo propio y las deudas.\nSe retira lo adelantado por la vecina y puedes volver a intentarlo.") % session.list_missing_cost()
   keys = tr("[Intro] Aceptar      [Esc] Posponer     ·     Guardado bloqueado durante el encargo")
   if not session.can_accept_list():
    keys = tr("La compra requiere que abra Mercado Brisa.    [Esc] Cerrar")
  Dialog.LIST_ADVANCE:
   title = tr("Ayuda para la primera lista   /   Vecina de la plaza")
   var cost := session.list_missing_cost()
   line = tr("Dejaré pagado en Mercado Brisa lo que todavía te falta. Confirma allí los productos.\n\n%s\nAdelanto de %d urbanitos · Recompensa neta de %d urbanitos y 20 XP") % [
    StockPanel.list_products(session),cost,Session.LIST_PAY-cost]
   keys = tr("[Intro] Aceptar el adelanto      [Esc] Volver")
  Dialog.MAIL_OFFER:
   title = tr("Correo del barrio   /   Repartidor en la zona de carga")
   keys = tr("[Esc] Cerrar")
   if session.mission_active:
    line = tr("Termina el encargo activo antes de recoger otro sobre.")
   elif session.mail_wait > 0.0:
    line = tr("Próximo reparto en %s") % countdown(session.mail_wait)
   else:
    var bonus := session.mail_night_bonus()
    line = tr("Lleva este sobre a %s.\n\nReparto repetible · Fácil · 24 horas · Coste 0 · Sin plazo\n1 hueco protegido · Penalizaciones: ninguna\nRecompensa: %d urbanitos y %d XP · Plus nocturno: +%d urbanitos") % [
     tr(DESTINATIONS[session.mail_offer]),session.mail_base_pay()+bonus,Session.MAIL_EXPERIENCE,bonus]
    if session.free_slots > 0:
     keys = tr("[Intro] Aceptar      [Esc] Posponer     ·     Guardado bloqueado durante el encargo")
    else:
     keys = tr("Mochila llena. Cierra la oferta y libera un hueco con [I].    [Esc] Cerrar")
   keys += tr("      [Izq./Der.] Recogida urgente")
  Dialog.URGENT_OFFER:
   title = tr("Recogida urgente   /   Repartidor en la zona de carga")
   keys = tr("[Esc] Cerrar")
   if session.urgent_total > 0:
    line = tr("Reúne todas las bolsas y tráelas aquí antes de que se agote el plazo.")
   elif session.mission_active:
    line = tr("Termina el encargo activo antes de aceptar la recogida.")
   elif session.urgent_wait > 0.0:
    line = tr("Próxima recogida en %s") % countdown(session.urgent_wait)
   else:
    var jobs := session.urgent_quote
    var bonus := session.urgent_night_bonus()
    var points := destination_names(session.urgent_offer)
    line = tr("%d bolsas · %s\nRecoge las bolsas y vuelve al repartidor.\nPlazo: %s · Dificultad media · Coste 0\nHuecos libres: %d · 1 por bolsa · Penalización por caducidad: −2 XP\nRecompensa: %d urbanitos y %d XP · Plus nocturno: +%d urbanitos") % [
     session.urgent_offer.size(),points,countdown(jobs.seconds),session.free_slots,jobs.pay+bonus,jobs.xp,bonus]
    if session.free_slots < session.urgent_offer.size():
     line += tr("\nPuedes aceptar. Libera espacio con [I] para recoger todas las bolsas.")
    keys = tr("[Intro] Aceptar      [Esc] Posponer     ·     Guardado bloqueado durante el encargo")
   keys += tr("      [Izq./Der.] Correo del barrio")
  Dialog.WEEKLY_OFFER:
   title = tr("Pedido de la semana   /   Vecina de la plaza")
   keys = tr("[Esc] Cerrar")
   if session.weekly_active:
    line = StockPanel.weekly_status(session)
   elif session.mission_active:
    line = tr("Termina el encargo activo antes de aceptar el pedido.")
   elif session.weekly_wait > 0.0:
    line = tr("Próximo pedido en %s") % countdown(session.weekly_wait)
   else:
    var offer := session.weekly_offer
    var missing := session.weekly_missing()
    var quote := Session.Weekly.quote(offer)
    var cost := Session.Weekly.cost(missing)
    line = tr("%s\nCoste pendiente: %d urbanitos · Recompensa: %d urbanitos y %d XP") % [
     StockPanel.weekly_products(offer,missing),cost,quote.pay,quote.xp]
    if cost == 0:
     line += "\n" + tr("La mochila cubre el pedido. Entrega en la plaza sin límite.")
    else:
     line += "\n" + tr("Compra: %s · Mercado de 08:00 a 20:00 · Entrega sin límite") % countdown(quote.seconds)
     line += "\n" + tr("Si caduca o faltan fondos: −2 XP. Conservas tus compras y deudas.")
    match session.weekly_blocker():
     Session.WeeklyBlocker.FUNDS:
      line += "\n" + tr("El saldo y el crédito disponible no cubren la compra.")
     Session.WeeklyBlocker.ROUTE:
      line += "\n" + tr("El trayecto y el horario del mercado no dejan tiempo suficiente para comprar.")
     _:
      keys = tr("[Intro] Aceptar      [Esc] Posponer     ·     Guardado bloqueado durante el encargo")
 show_text(actions,keys,base,.5)
 actions.position.y -= actions.size.y
 show_text(speech,line,Vector2(base.x,actions.position.y-6),.5)
 speech.position.y -= speech.size.y
 show_text(banner,title,Vector2(base.x,speech.position.y-6),.5)
 banner.position.y -= banner.size.y

func collected(session: Session) -> void:
 pending_cue = "info"
 reward_notice = false
 badge.shape = Icon.Shape.PARCEL
 badge.queue_redraw()
 set_notice_text(tr("Paquete protegido   ·   %d de %d huecos libres") % [session.free_slots,Session.CAPACITY])
 notice_left = 4

func box_pickup_notice(session: Session, collected_box: bool) -> void:
 pending_cue = "info" if collected_box else "warning"
 reward_notice = false
 badge.shape = Icon.Shape.PARCEL
 badge.queue_redraw()
 set_notice_text(tr("Caja protegida   ·   %d de %d huecos libres") % [session.free_slots,session.capacity] if collected_box
  else tr("Mochila llena. Libera un hueco con [I] para recoger la caja."))
 notice_left = 4

func rewarded(status: Autosave.Status, for_box := false, for_mail := 0) -> void:
 pending_cue = "success"
 reward_notice = true
 box_reward = for_box
 mail_reward = for_mail
 job_result_text = ""
 badge.shape = Icon.Shape.CHECK
 badge.queue_redraw()
 reward_text(status)
 notice_left = 7

func urgent_pickup_notice(picked: bool) -> void:
 pending_cue = "info" if picked else "warning"
 reward_notice = false
 badge.shape = Icon.Shape.PARCEL
 badge.queue_redraw()
 set_notice_text(tr("Bolsa protegida") if picked else tr("Mochila llena. Libera un hueco con [I] y vuelve a recoger la bolsa."))
 notice_left = 4

func urgent_result(status: Autosave.Status, success: bool, pay: int, experience: int) -> void:
 job_result_text = tr("Recogida urgente completada\n+%d urbanitos     +%d XP") % [pay,experience] if success \
  else tr("Se acabó el plazo de la recogida\nBolsas devueltas · −%d XP") % experience
 show_job_result(status,success)

func weekly_result(status: Autosave.Status, outcome: Session.Outcome, pay: int, experience: int) -> void:
 match outcome:
  Session.Outcome.SUCCESS:
   job_result_text = tr("Pedido de la semana completado\n+%d urbanitos     +%d XP") % [pay,experience]
  Session.Outcome.EXPIRED:
   job_result_text = tr("Se acabó el plazo de compra\nConservas tus productos · −%d XP") % -experience
  Session.Outcome.FAILURE:
   job_result_text = tr("El saldo y el crédito ya no cubren el pedido\nConservas tus productos · −%d XP") % -experience
 show_job_result(status,outcome == Session.Outcome.SUCCESS)

func show_job_result(status: Autosave.Status, success: bool) -> void:
 pending_cue = "success" if success else "failure"
 reward_notice = true
 badge.shape = Icon.Shape.CHECK if success else Icon.Shape.PARCEL
 badge.queue_redraw()
 reward_text(status)
 notice_left = 7

func list_result(success: bool) -> void:
 pending_cue = "tutorial" if success else "failure"
 reward_notice = false
 badge.shape = Icon.Shape.CHECK if success else Icon.Shape.PARCEL
 badge.queue_redraw()
 set_notice_text(tr("¡Ya formas parte de Barrio Brisa!\nHas completado tus primeros trabajos.\nYa hay nuevos encargos disponibles en el barrio.") if success
  else tr("Se acabó el plazo de compra.\nConservas tus compras y puedes volver a hablar con la vecina."))
 notice_left = 7

func reward_text(status: Autosave.Status) -> void:
 var message := tr("Cajas de vuelta completada\n+%d urbanitos     +%d XP\nSiguiente encargo · La primera lista") % [Session.BOX_PAY,Session.BOX_EXPERIENCE] if box_reward \
  else tr("Reparto completado\n+%d urbanitos     +%d XP\nYa puedes explorar Barrio Brisa") % [Session.PAY,Session.EXPERIENCE]
 if mail_reward > 0:
  message = tr("Correo del barrio completado\n+%d urbanitos     +%d XP") % [mail_reward,Session.MAIL_EXPERIENCE]
 if not job_result_text.is_empty():
  message = job_result_text
 set_notice_text(message + "\n" + (tr("Partida guardada") if status == Autosave.Status.OK else tr("No se pudo guardar")))

func set_notice_text(message: String) -> void:
 notice_text = message
 notice.text = message
 notice.reset_size()

func show_bank_activity(report: Dictionary) -> void:
 bank_report = report
 bank_cue = true
 bank_notice_left = 4

func bank_notice_text(session: Session) -> String:
 var lines := PackedStringArray()
 var oldest := {}
 var has_reminder := false
 var deferred := 0
 for loan in session.credit.loans():
  if loan.id in bank_report.deferred:
   deferred += Session.Credit.due(loan)
  if loan.ages_from == null or loan.collection_pending:
   continue
  has_reminder = has_reminder or loan.id in bank_report.reminders
  if oldest.is_empty() or loan.ages_from < oldest.ages_from:
   oldest = loan
 if has_reminder:
  lines.append(tr("Banco · Deuda total %d urbanitos\nPréstamo más antiguo #%d · %d urbanitos") % [
   session.credit.total,oldest.id,Session.Credit.due(oldest)])
  var age: int = session.clock_minute()-oldest.ages_from
  if age >= Session.Credit.FINAL_NOTICES_HOUR*60:
   var left := Session.Credit.COLLECTION_MINUTES-age
   @warning_ignore("integer_division")
   lines.append(tr("Cobro en %d h %02d min · Si falta saldo, puedes perder XP") % [left/60,left%60])
 if deferred > 0:
  lines.append(tr("Banco · Cobro de %d urbanitos aplazado hasta que termine el encargo") % deferred)
 if bank_report.charged > 0:
  lines.append(tr("Banco · Cobro automático de %d urbanitos") % bank_report.charged)
 if bank_report.cancelled > 0:
  lines.append(tr("Banco · Deuda cancelada por impago: %d urbanitos · XP perdida: %d") % [
   bank_report.cancelled,bank_report.xp_lost])
 return "\n".join(lines)

func retried(status: Autosave.Status) -> void:
 if notice_left > 0 and reward_notice:
  reward_text(status)
 elif notice_left <= 0 and status == Autosave.Status.OK:
  reward_notice = false
  badge.shape = Icon.Shape.CHECK
  badge.queue_redraw()
  set_notice_text(tr("Partida guardada"))
  notice_left = 3
  pending_cue = "info"

func storage_warning(autosave: Autosave, session: Session, width: float) -> void:
 if autosave.status == Autosave.Status.OK:
  warning.hide()
  return
 var reason := ""
 match autosave.status:
  Autosave.Status.RECOVERED:
   reason = tr("Copia recuperada. Revisa el progreso.\nSe conserva el original sin cambios.")
  Autosave.Status.INVALID:
   reason = tr("Datos dañados o distintos.\nSe conservan sin cambios.")
  Autosave.Status.INCOMPATIBLE:
   reason = tr("Versión de partida incompatible.\nSe conservan los datos.")
  Autosave.Status.UNAVAILABLE:
   reason = tr("Almacenamiento local no disponible.")
   if not OS.has_feature("web"):
    reason = tr("El guardado solo está disponible en Chrome.")
  Autosave.Status.WRITE_FAILED:
   reason = tr("No se pudo verificar el guardado.")
 if OS.has_feature("web") and autosave.can_retry(session):
  reason += tr("\n[G] Reintentar al jugar")
 var phone_open := phone.visible or (stock.visible and stock.from_phone)
 var edge := 24.0 if phone_open else width-24.0
 show_text(warning,tr("!   Solo esta sesión") + "\n" + reason,Vector2(edge,90),0 if phone_open else 1)

static func countdown(seconds: float) -> String:
 var left := ceili(seconds)
 @warning_ignore("integer_division")
 return "%d:%02d" % [left/60,left%60]

static func destination_names(ids: Array) -> String:
 var labels := PackedStringArray()
 for id in ids:
  labels.append(TranslationServer.translate(DESTINATIONS[id]))
 return " · ".join(labels)

static func objective_text(session: Session) -> String:
 if session.mail_destination != &"":
  return TranslationServer.translate("Entrega el sobre · %s") % TranslationServer.translate(DESTINATIONS[session.mail_destination])
 if session.urgent_total > 0:
  var remaining := session.urgent_pending.size()
  var task: String = destination_names(session.urgent_pending) if remaining > 0 else TranslationServer.translate("Entrega al repartidor")
  return TranslationServer.translate("Bolsas %d/%d · %s\n%s") % [
   session.urgent_total-remaining,session.urgent_total,countdown(session.urgent_remaining),task]
 if session.weekly_active:
  return StockPanel.weekly_status(session)
 if session.list_step in [Session.ListStep.BUY,Session.ListStep.DELIVER]:
  return StockPanel.list_status(session)
 match session.box_step:
  Session.BoxStep.COLLECT: return "Recoge la caja en la zona de carga"
  Session.BoxStep.RETURN: return "Devuelve la caja a Mercado Brisa"
  _: return OBJECTIVES.get(session.step,"")

func refresh(session: Session, switching: bool, at_limit: bool, delta: float, autosave: Autosave) -> void:
 var size := get_viewport().get_visible_rect().size
 storage_warning(autosave,session,size.x)
 if dialog == Dialog.DETAILS:
  details.position.y = warning.position.y + warning.size.y + 8 if warning.visible else 112.0
 if stock.visible or bank.visible:
  wallet.hide()
 else:
  var time := tr("Barrio · %s") % session.time_label() if session.list_step == Session.ListStep.BUY else session.time_label()
  show_text(wallet,tr("%s     /     %d urbanitos") % [time,session.balance],Vector2(size.x-24,22),1)
 var exploring := dialog == Dialog.NONE and not switching
 phone_hint.visible = exploring and session.controlled
 health.visible = phone_hint.visible
 if phone_hint.visible:
  show_text(phone_hint,tr("T · Teléfono"),Vector2(24,size.y-64))
  show_text(health,tr("Salud 100 %"),phone_hint.position+Vector2(phone_hint.size.x+8,0))
 minimap.visible = exploring
 var goal := objective_text(session)
 objective.visible = exploring and not goal.is_empty()
 if objective.visible:
  show_text(objective,tr(goal),Vector2(24,22))
 hint.visible = exploring and (session.step == Session.Step.EXIT or at_limit)
 if hint.visible:
  show_text(hint,tr("Sigue el marcador para continuar") if at_limit else tr("W A S D    Moverte     ·     Ratón    Mirar     ·     I    Mochila"),Vector2(size.x/2,size.y-82),.5)
 pause.visible = not session.controlled and not switching and not (stock.visible and stock.from_phone) \
  and not ((stock.visible or bank_open or mission_dialog) and OS.has_feature("web"))
 if pause.visible:
  show_text(pause,tr("Pausa   ·   Clic para jugar"),Vector2(size.x/2,90),.5)
 if exploring and session.controlled:
  notice_left = maxf(0,notice_left-delta)
  bank_notice_left = maxf(0,bank_notice_left-delta)
 var message := notice_text if notice_left > 0 else ""
 if exploring and bank_notice_left > 0:
  var bank_text := bank_notice_text(session)
  if not bank_text.is_empty():
   if bank_cue:
    cue_requested.emit("warning")
    bank_cue = false
   message = "\n".join([message,bank_text]) if not message.is_empty() else bank_text
 badge.visible = notice_left > 0
 notice.visible = exploring and not message.is_empty()
 if notice.visible:
  if notice_left > 0 and not pending_cue.is_empty():
   cue_requested.emit(pending_cue)
   pending_cue = ""
  show_text(notice,message,Vector2(24,objective.position.y+objective.size.y+16 if objective.visible else 22))

func guide(camera: Camera3D, origin: Vector3, target, at_limit: bool) -> void:
 if not target:
  marker.hide()
  return
 var size := get_viewport().get_visible_rect().size
 var point: Vector3 = target.point+Vector3.UP*.85
 var offset: Vector3 = target.point-origin
 var distance := Vector2(offset.x,offset.z).length()
 var caption: String = tr(DESTINATIONS[target.id])
 if distance > 4:
  caption += "   %d m" % ceili(distance)
 var pos := camera.unproject_position(point)
 var left := offset.dot(camera.global_basis.x) < 0
 var shape := Icon.Shape.PIN
 offset.y = 0
 if offset.dot(camera.global_basis.z) > 0 or pos.x < 0 or pos.x > size.x:
  pos = Vector2(-1 if left else size.x+1,size.y*.4)
  shape = Icon.Shape.LEFT if left else Icon.Shape.RIGHT
 if pin.shape != shape:
  pin.shape = shape
  pin.queue_redraw()
 var tint := GOLD if at_limit else MINT
 if pin.modulate != tint:
  pin.modulate = tint
  marker.add_theme_color_override("font_color",tint)
 pos.y -= 64
 show_text(marker,caption,pos,.5)
 if target.id == &"merchant" and shape == Icon.Shape.PIN:
  # Leave the shop sign above the counter clear.
  var chest := camera.unproject_position(target.point)
  marker.position.y = chest.y - marker.size.y*.5
  marker.position.x = chest.x + 64 if chest.x < size.x*.7 else chest.x - marker.size.x - 64
 marker.position = marker.position.clamp(Vector2(24,160),size-marker.size-Vector2(24,100))
 if warning.visible and marker.get_rect().intersects(warning.get_rect()):
  marker.position.y = warning.position.y + warning.size.y + 8
 if $Prompt.visible and marker.get_rect().intersects($Prompt.get_rect()):
  marker.position.y = $Prompt.position.y + $Prompt.size.y + 8
 avoid_minimap(marker)

func avoid_minimap(label: Label) -> void:
 if minimap.visible and label.get_rect().intersects(minimap.get_rect()):
  label.position.x = minimap.position.x-label.size.x-12
