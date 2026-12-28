extends PanelContainer

const Session = preload("res://scripts/mvp/session/session.gd")
enum Page { HOME, PROFILE, MISSION }

signal map_requested
signal inventory_requested
signal back_requested

var page := Page.HOME
var home_focus := 0
var heading := Label.new()
var status := Label.new()
var apps := VBoxContainer.new()
var content := ScrollContainer.new()
var detail := Label.new()
var map_button := Button.new()
var back_button := Button.new()
var buttons: Array[Button] = []
var session: Session
var protagonist: String
var objective: String

func _ready() -> void:
 set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
 offset_left = -410
 offset_right = -24
 offset_top = -266
 offset_bottom = 266
 var frame := StyleBoxFlat.new()
 frame.bg_color = Color("101f30fa")
 frame.border_color = Color("3c6677")
 frame.set_border_width_all(2)
 frame.set_corner_radius_all(24)
 frame.set_content_margin_all(24)
 add_theme_stylebox_override("panel",frame)
 var layout := VBoxContainer.new()
 layout.add_theme_constant_override("separation",14)
 add_child(layout)
 heading.add_theme_font_size_override("font_size",28)
 heading.modulate = Color("71f1d2")
 layout.add_child(heading)
 status.add_theme_font_size_override("font_size",17)
 status.modulate = Color("ffda81")
 layout.add_child(status)
 layout.add_child(HSeparator.new())
 apps.add_theme_constant_override("separation",12)
 apps.size_flags_vertical = Control.SIZE_EXPAND_FILL
 layout.add_child(apps)
 for label in [tr("Perfil"),tr("Misión"),tr("Mapa"),tr("Inventario")]:
  var button := Button.new()
  add_button(apps,button,label)
  button.pressed.connect(open_app.bind(buttons.size()))
  buttons.append(button)
 detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 detail.add_theme_font_size_override("font_size",19)
 content.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 content.size_flags_vertical = Control.SIZE_EXPAND_FILL
 content.add_child(detail)
 layout.add_child(content)
 add_button(layout,map_button,tr("Ver destino en el mapa"))
 map_button.pressed.connect(map_requested.emit)
 add_button(layout,back_button,"")
 back_button.pressed.connect(back_requested.emit)
 hide()

func add_button(parent: Control, button: Button, caption: String) -> void:
 button.text = caption
 button.custom_minimum_size.y = 48
 button.add_theme_font_size_override("font_size",19)
 parent.add_child(button)

func open(current: Session, name_in_game: String, goal: String) -> void:
 session = current
 protagonist = name_in_game
 objective = goal
 home_focus = 0
 show_page(Page.HOME)

func open_app(index: int) -> void:
 home_focus = index
 match index:
  0: show_page(Page.PROFILE)
  1: show_page(Page.MISSION)
  2: map_requested.emit()
  3: inventory_requested.emit()

func show_page(next: Page) -> void:
 page = next
 show()
 status.text = tr("%s  ·  %s\n%d urbanitos") % [
  session.date,session.time_label(),session.balance]
 apps.visible = page == Page.HOME
 content.visible = page != Page.HOME
 content.scroll_vertical = 0
 map_button.visible = page == Page.MISSION and not objective.is_empty()
 back_button.text = tr("Esc / T · Cerrar") if page == Page.HOME else tr("Esc · Volver")
 match page:
  Page.HOME:
   heading.text = tr("Barrio Brisa")
  Page.PROFILE:
   heading.text = tr("Perfil")
   detail.text = tr("%s\nBarrio Brisa\n\nExperiencia   %d XP\nTrabajos completados   %d\nSaldo   %d urbanitos\nSalud   100 %%") % [
    protagonist,session.xp,session.jobs_completed(),session.balance]
  Page.MISSION:
   heading.text = tr("Misión")
   detail.text = mission_text()
 var focus := buttons[home_focus] if page == Page.HOME else (map_button if map_button.visible else back_button)
 focus.grab_focus()

func handle(key: Key) -> bool:
 var choices: Array[Button] = []
 if apps.visible:
  choices.assign(buttons)
 if map_button.visible:
  choices.append(map_button)
 choices.append(back_button)
 var index := choices.find(get_viewport().gui_get_focus_owner())
 match key:
  KEY_UP, KEY_DOWN:
   choices[posmod(index+(-1 if key == KEY_UP else 1),choices.size())].grab_focus()
  KEY_ENTER, KEY_KP_ENTER:
   choices[maxi(index,0)].pressed.emit()
  KEY_PAGEUP, KEY_PAGEDOWN:
   content.scroll_vertical += -160 if key == KEY_PAGEUP else 160
  _:
   return false
 return true

func mission_text() -> String:
 if objective.is_empty():
  return tr("No tienes ningún encargo activo.")
 var title := tr("Primer reparto")
 var deadline := tr("Sin plazo")
 var pay := Session.PAY
 var experience := Session.EXPERIENCE
 if session.mail_destination != &"":
  title = tr("Correo del barrio")
  pay = session.mail_reward
  experience = Session.MAIL_EXPERIENCE
 elif session.urgent_total > 0:
  title = tr("Recogida urgente")
  deadline = tr("El plazo sigue activo hasta la entrega.")
  pay = session.urgent_reward
  experience = session.urgent_xp
 elif session.weekly_active:
  title = tr("Pedido de la semana")
  deadline = tr("Entrega sin plazo") if session.weekly_delivery else tr("El plazo se aplica a la compra.")
  var quote := Session.Weekly.quote(session.weekly_order)
  pay = quote.pay
  experience = quote.xp
 elif session.list_step in [Session.ListStep.BUY,Session.ListStep.DELIVER]:
  title = tr("La primera lista")
  deadline = tr("Entrega sin plazo") if session.list_step == Session.ListStep.DELIVER else tr("El plazo se aplica a la compra.")
  pay = Session.LIST_PAY-session.list_advance_paid
  experience = Session.LIST_EXPERIENCE
 elif session.box_step in [Session.BoxStep.COLLECT,Session.BoxStep.RETURN]:
  title = tr("Cajas de vuelta")
  pay = Session.BOX_PAY
  experience = Session.BOX_EXPERIENCE
 elif not session.has_package:
  return "%s\n\n%s" % [tr("Guía de bienvenida"),objective]
 return tr("%s\n\n%s\n\n%s\nRecompensa   %d urbanitos y %d XP") % [
  title,objective,deadline,pay,experience]
