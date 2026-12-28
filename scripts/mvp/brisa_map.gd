extends ColorRect

const View = preload("res://scripts/mvp/brisa_map_view.gd")
const Navigation = View.Navigation
const ZOOM := [1.0,1.5,2.3,3.4]
const DESCRIPTIONS := {
 &"neighbor":"Punto de encuentro junto a la fuente.",
 &"home":"Acceso al estudio.",
 &"bank":"Solicita y devuelve préstamos en la ventanilla.",
 &"box":"Recogidas y entregas de la zona de carga.",
 &"pond_mailbox":"El buzón está al final de la pasarela.",
 &"olmos_mailbox":"El buzón está junto al cruce de Los Olmos.",
 &"box_drop":"Recepción junto a la entrada de Mercado Brisa."}

signal closed
var view := View.new()
var places := ItemList.new()
var heading := Label.new()
var detail := Label.new()
var route_label := Label.new()
var mark := Button.new()
var zoom_out := Button.new()
var zoom_in := Button.new()
var reset := Button.new()
var move_hint := Label.new()
var ids: Array[StringName] = []
var names := {}
var selection := 0
var level := 0
var market_open := false
var can_mark := false
var drag_start := Vector2.ZERO
var dragging := false
var moved := false

func _ready() -> void:
 color = Color("08131bf1")
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var margin := MarginContainer.new()
 add_child(margin)
 margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,28)
 var layout := HBoxContainer.new()
 layout.add_theme_constant_override("separation",24)
 margin.add_child(layout)
 var sidebar := VBoxContainer.new()
 sidebar.custom_minimum_size.x = 280
 sidebar.add_theme_constant_override("separation",10)
 layout.add_child(sidebar)
 var title := Label.new()
 title.text = tr("Barrio Brisa")
 title.add_theme_font_size_override("font_size",32)
 sidebar.add_child(title)
 route_label.add_theme_font_size_override("font_size",16)
 sidebar.add_child(route_label)
 places.size_flags_vertical = Control.SIZE_EXPAND_FILL
 places.add_theme_font_size_override("font_size",18)
 places.add_theme_constant_override("v_separation",9)
 places.add_theme_stylebox_override("panel",list_style(Color("12242f")))
 places.add_theme_stylebox_override("selected",list_style(Color("28505a")))
 places.add_theme_stylebox_override("selected_focus",list_style(Color("28505a")))
 places.item_selected.connect(select)
 sidebar.add_child(places)
 heading.add_theme_font_size_override("font_size",20)
 sidebar.add_child(heading)
 detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 detail.custom_minimum_size.y = 48
 detail.modulate = Color("d2dfdf")
 sidebar.add_child(detail)
 mark.pressed.connect(toggle_waypoint)
 add_button(sidebar,mark,"")
 var right := VBoxContainer.new()
 right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 right.add_theme_constant_override("separation",10)
 layout.add_child(right)
 view.size_flags_vertical = Control.SIZE_EXPAND_FILL
 view.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
 view.gui_input.connect(map_mouse)
 right.add_child(view)
 var controls := HBoxContainer.new()
 controls.add_theme_constant_override("separation",10)
 right.add_child(controls)
 add_button(controls,zoom_out,tr("− Alejar"))
 add_button(controls,zoom_in,tr("+ Acercar"))
 add_button(controls,reset,tr("0 · Ver todo"))
 zoom_out.pressed.connect(change_zoom.bind(-1))
 zoom_in.pressed.connect(change_zoom.bind(1))
 reset.pressed.connect(reset_view)
 move_hint.text = tr("WASD o arrastra para desplazar")
 controls.add_child(move_hint)
 controls.add_spacer(false)
 var back := Button.new()
 add_button(controls,back,tr("Esc · Volver"))
 back.pressed.connect(closed.emit)
 hide()

func list_style(background: Color) -> StyleBoxFlat:
 var style := StyleBoxFlat.new()
 style.bg_color = background
 style.set_corner_radius_all(4)
 style.set_content_margin_all(6)
 return style

func add_button(parent: Control, button: Button, caption: String) -> void:
 button.text = caption
 button.focus_mode = Control.FOCUS_NONE
 button.custom_minimum_size.y = 38
 button.add_theme_font_size_override("font_size",16)
 parent.add_child(button)

func open(navigation: Navigation, labels: Dictionary, free: bool, shop_open: bool) -> void:
 view.navigation = navigation
 names = labels
 can_mark = free and navigation.objective == &""
 market_open = shop_open
 ids.assign(Navigation.PLACES.keys())
 for id in navigation.stops:
  if id not in ids:
   ids.append(id)
 if navigation.objective != &"" and navigation.objective not in ids:
  ids.append(navigation.objective)
 places.clear()
 for id in ids:
  places.add_item(place_name(id))
  if id == navigation.active_destination():
   places.set_item_custom_fg_color(places.item_count-1,View.MINT if can_mark else View.GOLD)
 reset_view()
 dragging = false
 show()
 select(maxi(0,ids.find(navigation.active_destination())))
 places.grab_focus()

func place_name(id: StringName) -> String:
 if id == &"leave_home":
  return tr("Salida del estudio")
 if id == &"leave_market":
  return tr("Salida de Mercado Brisa")
 return tr(Navigation.PLACES.get(id,names.get(id,String(id))))

func select(index: int) -> void:
 selection = index
 places.select(index)
 places.ensure_current_is_visible()
 var id := ids[index]
 view.selected = id
 heading.text = place_name(id)
 if id == &"market":
  detail.text = tr("Horario · 08:00–20:00\nAbierto") if market_open else tr("Horario · 08:00–20:00\nCerrado · Próxima apertura a las 08:00")
 else:
  detail.text = tr(DESCRIPTIONS.get(id,""))
 update_waypoint()
 view.queue_redraw()

func update_waypoint() -> void:
 var navigation := view.navigation
 var active := navigation.active_destination()
 route_label.text = tr("Encargo · %s") % place_name(active) if navigation.objective != &"" else (
  tr("Destino · %s") % place_name(active) if active != &"" else tr("Lugares"))
 route_label.modulate = View.GOLD if navigation.objective != &"" else View.MINT
 mark.visible = can_mark
 mark.text = tr("Intro · Quitar destino") if navigation.waypoint == view.selected else tr("Intro · Marcar destino")
 for i in ids.size():
  places.set_item_custom_fg_color(i,route_label.modulate if ids[i] == active else Color.WHITE)

func toggle_waypoint() -> void:
 if not can_mark:
  return
 var navigation := view.navigation
 navigation.waypoint = &"" if navigation.waypoint == view.selected else view.selected
 update_waypoint()

func reset_view() -> void:
 level = 0
 view.center = View.DISTRICT_CENTER
 update_zoom()

func change_zoom(direction: int) -> void:
 var next := clampi(level+direction,0,ZOOM.size()-1)
 if next == 0:
  reset_view()
  return
 if level == 0 and view.navigation.markers.has(view.selected):
  view.center = view.navigation.markers[view.selected]
 level = next
 update_zoom()

func update_zoom() -> void:
 view.zoom = ZOOM[level]
 zoom_out.disabled = level == 0
 zoom_in.disabled = level == ZOOM.size()-1
 reset.visible = level > 0
 move_hint.visible = level > 0
 view.queue_redraw()

func pan(offset: Vector2) -> void:
 view.center = (view.center+offset/view.scale_map()).clamp(
  Navigation.DISTRICT.position,Navigation.DISTRICT.end)
 view.queue_redraw()

func handle(event: InputEventKey) -> void:
 if not event.pressed:
  return
 if not event.echo:
  if event.is_action_pressed("pause") or event.is_action_pressed("open_map"):
   closed.emit()
   return
  if event.is_action_pressed("confirm"):
   toggle_waypoint()
   return
 match event.keycode:
  KEY_UP: select(posmod(selection-1,ids.size()))
  KEY_DOWN: select(posmod(selection+1,ids.size()))
  KEY_PLUS, KEY_KP_ADD, KEY_EQUAL: change_zoom(1)
  KEY_MINUS, KEY_KP_SUBTRACT: change_zoom(-1)
  KEY_0, KEY_KP_0: reset_view()
 if level > 0:
  if event.is_action("move_forward"): pan(Vector2(0,-24))
  if event.is_action("move_back"): pan(Vector2(0,24))
  if event.is_action("move_left"): pan(Vector2(-24,0))
  if event.is_action("move_right"): pan(Vector2(24,0))

func map_mouse(event: InputEvent) -> void:
 if event is InputEventMouseButton:
  match event.button_index:
   MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
    if event.pressed:
     change_zoom(1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
   MOUSE_BUTTON_LEFT:
    if event.pressed:
     dragging = true
     moved = false
     drag_start = event.position
    elif dragging:
     dragging = false
     if not moved:
      select_at(event.position)
  accept_event()
 elif event is InputEventMouseMotion and dragging and level > 0:
  if not moved and event.position.distance_squared_to(drag_start) > 25:
   moved = true
   pan(drag_start-event.position)
  elif moved:
   pan(-event.relative)
  accept_event()

func select_at(point: Vector2) -> void:
 var closest := 15.0
 var index := -1
 for i in ids.size():
  var distance := view.screen_point(view.navigation.markers[ids[i]]).distance_to(point)
  if distance <= closest:
   closest = distance
   index = i
 if index >= 0:
  select(index)
  places.grab_focus()
