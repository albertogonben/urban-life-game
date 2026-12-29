extends Control

const Saves = preload("res://scripts/mvp/storage/saves.gd")
const Status = Saves.Status
const Cast = preload("res://scripts/mvp/protagonists.gd")
const GOLD := Color("ffcd86")
const CARD := Color("203c52")
enum Mode { LIST, TITLE, DELETE }

signal back
signal write_failed
signal create(slot: int)
signal load_requested(point: Dictionary)

var ui
var slots: Saves.Slots
var views := {}
var number := 1
var current := {}
var mode := Mode.LIST
var confirm_delete := false
var busy := false
var cards := {}
var navigation: Label
var heading: Label
var tabs: Label
var info: Label
var footer: Label
var notice: Label
var editor := LineEdit.new()

func setup(selector) -> void:
 ui = selector
 hide()
 ui.label(self,86,80,34,Color.WHITE,"Mis partidas")
 navigation = ui.label(self,807,96,17,ui.MUTED,"Arriba / Abajo    Ranura       Esc    Volver")
 for n in Saves.Format.SLOTS:
  var card: Panel = ui.panel(self,Rect2(86,150+(n-1)*150,526,138),CARD)
  var portrait := TextureRect.new()
  portrait.position = Vector2(18,23)
  portrait.size = Vector2(92,92)
  portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  card.add_child(portrait)
  var title: Label = ui.label(card,125,39,23)
  title.size.x = 380
  title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
  var name_label: Label = ui.label(card,125,72,18)
  name_label.size.x = 380
  name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
  cards[n] = {"panel":card,"portrait":portrait,"status":ui.label(card,125,13,16),
   "title":title,"person":name_label,"time":ui.label(card,125,99,16)}
 ui.panel(self,Rect2(638,150,556,438),CARD)
 heading = ui.label(self,670,178,25,ui.MINT)
 tabs = ui.label(self,670,231,20)
 info = ui.label(self,670,280,20,ui.MUTED)
 info.add_theme_constant_override("line_spacing",10)
 info.size.x = 500
 info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 editor.position = Vector2(670,308)
 editor.size = Vector2(490,56)
 editor.add_theme_font_size_override("font_size",22)
 editor.max_length = 64
 editor.context_menu_enabled = false
 editor.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(editor)
 notice = ui.label(self,86,603,18,GOLD)
 footer = ui.label(self,86,652,19,ui.MINT)

func open(storage: Saves.Slots, slot: int, message := "", kind := "") -> void:
 slots = storage
 for n in Saves.Format.SLOTS:
  views[n] = slots.snapshot(n)
 show()
 choose(slot,kind)
 notice.text = message

func choose(slot: int, kind := "") -> void:
 number = wrapi(slot,1,4)
 var view: Dictionary = views[number]
 current = Saves.newest(view,{},kind)
 if current.is_empty():
  current = Saves.newest(view)
 busy = false
 mode = Mode.LIST
 navigation.show()
 editor.release_focus()
 editor.hide()
 notice.text = ""
 for n in cards:
  draw_card(n)
 draw_detail(view)

func draw_card(n: int) -> void:
 var card: Dictionary = cards[n]
 var view: Dictionary = views[n]
 var selected := n == number
 var color: Color = ui.INK if selected else Color.WHITE
 var state := "OCUPADA"
 match view.status:
  Status.EMPTY: state = "LIBRE"
  Status.INVALID: state = "DATOS DAÑADOS"
  Status.INCOMPATIBLE: state = "VERSIÓN INCOMPATIBLE"
  Status.UNAVAILABLE: state = "SIN ACCESO"
 var entry := current if selected else Saves.newest(view)
 var available := not entry.is_empty()
 var playable: bool = available and view.data.model in Cast.IDS
 if available and not playable:
  state = "MODELO NO DISPONIBLE"
 card.panel.get_theme_stylebox("panel").bg_color = ui.MINT if selected else CARD
 for item in [card.title,card.person,card.time,card.status]:
  item.add_theme_color_override("font_color",color)
 if not selected:
  card.status.add_theme_color_override("font_color",ui.MUTED if view.status in [Status.EMPTY,Status.VALID] else GOLD)
 card.status.text = "0%d    /    %s" % [n,state]
 card.portrait.texture = ui.portrait(view.data.model) if playable else null
 card.title.text = view.data.title if available else ("Nueva partida" if view.status == Status.EMPTY else "Sin punto disponible")
 card.person.text = view.data.name if available else ""
 card.time.text = ""
 if available:
  var point: Dictionary = entry.point
  card.time.text = "Día %d    ·    %s de juego" % [int(point.date.right(2)),duration(point.played)]

static func duration(seconds: int) -> String:
 return "%02d:%02d:%02d" % [seconds / 3600.0,seconds % 3600 / 60.0,seconds % 60]

func draw_detail(view: Dictionary) -> void:
 heading.text = "Ranura %d" % number
 tabs.text = ""
 footer.text = ""
 info.text = ""
 if view.status == Status.EMPTY:
  tabs.text = "Hay sitio para otra historia."
  info.text = "Elige un protagonista y dale un nombre.\nEmpezarás en tu estudio de Barrio Brisa."
  footer.text = "Intro    Crear en esta ranura"
  return
 if view.status == Status.UNAVAILABLE:
  info.text = "No se puede consultar el almacenamiento local. Vuelve a intentarlo más tarde."
  return
 footer.text = "Supr    Eliminar"
 if current.is_empty():
  tabs.text = "No se puede cargar esta partida."
  info.text = "Los datos se conservan. Solo elimínalos si quieres perderlos definitivamente."
  return
 var p: Dictionary = current.point
 var both: bool = view.data.manual != null and view.data.auto != null
 heading.text = "Manual" if p.kind == "manual" else "Automático"
 if both:
  tabs.text = "Izq. / Der.    Ver " + ("automático" if p.kind == "manual" else "manual")
 else:
  tabs.text = "Sin otro punto de guardado"
 var saved := Time.get_datetime_string_from_unix_time(p.written,true)
 info.text = "Guardado    %s UTC\nTiempo jugado    %s\n%d urbanitos     ·     %d XP\n%s\n\nEstudio    /    Barrio Brisa\n%s    ·    %02d:%02d" % [
  saved,duration(p.played),p.balance,p.xp,"Sin encargos resueltos" if p.completed.is_empty() else "Completado    " + ", ".join(p.completed),
  p.date,p.minutes / 60.0,p.minutes % 60]
 if view.status == Status.VALID:
  footer.text = "R    Renombrar        " + footer.text
 elif current.status == Status.RECOVERED:
  info.text += "\nCopia recuperada. Solo esta sesión."
 else:
  info.text += "\nPunto de solo lectura. Solo esta sesión."
 if view.data.model in Cast.IDS:
  footer.text = "Intro    Cargar        " + footer.text

func update_choice() -> void:
 tabs.text = "[ Cancelar ]          Eliminar" if not confirm_delete else "Cancelar          [ Eliminar ]"

func handle(event: InputEventKey) -> void:
 var key := event.keycode
 if mode == Mode.TITLE and key not in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]:
  return
 get_viewport().set_input_as_handled()
 if busy or event.echo:
  return
 var enter := key in [KEY_ENTER,KEY_KP_ENTER]
 var view: Dictionary = views[number]
 var kind: String = current.point.kind if not current.is_empty() else ""
 if key == KEY_ESCAPE:
  if mode == Mode.LIST:
   back.emit()
  else:
   choose(number,kind)
  return
 if mode == Mode.DELETE:
  if key in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
   confirm_delete = not confirm_delete
   update_choice()
  elif enter:
   if confirm_delete:
    await change(view)
   else:
    choose(number,kind)
  return
 if mode == Mode.TITLE:
  if enter:
   var title := editor.text.strip_edges()
   if RegEx.create_from_string("[^\\s\\p{Z}]").search(title) == null:
    notice.text = "Escribe un título que no esté en blanco."
   elif title == view.data.title:
    choose(number,kind)
   else:
    await change(view,title)
  return
 if key in [KEY_UP,KEY_DOWN]:
  choose(number + (1 if key == KEY_DOWN else -1))
 elif key in [KEY_LEFT,KEY_RIGHT] and kind != "":
  choose(number,"auto" if kind == "manual" else "manual")
 elif enter and view.status == Status.EMPTY:
  create.emit(number)
 elif enter and kind != "" and view.data.model in Cast.IDS:
  load_requested.emit(current)
 elif key == KEY_R and view.status == Status.VALID:
  mode = Mode.TITLE
  navigation.hide()
  heading.text = "Renombrar partida"
  tabs.text = "El nombre del protagonista se conserva."
  info.text = ""
  notice.text = ""
  footer.text = "Intro    Guardar título        Esc    Cancelar        Máximo 64 caracteres"
  editor.show()
  editor.text = view.data.title
  editor.grab_focus()
  editor.edit()
  editor.select_all()
 elif key == KEY_DELETE and view.status not in [Status.EMPTY,Status.UNAVAILABLE]:
  mode = Mode.DELETE
  navigation.hide()
  confirm_delete = false
  update_choice()
  heading.text = "¿Eliminar la ranura %d?" % number
  info.text = "Perderás los puntos manual y automático y todas sus copias.\n\nEsta acción no se puede deshacer."
  notice.text = ""
  footer.text = "Izq. / Der.    Elegir        Intro    Confirmar        Esc    Cancelar"

func change(view: Dictionary, title := "") -> void:
 busy = true
 editor.release_focus()
 editor.hide()
 footer.text = "Verificando…"
 var result: int
 if mode == Mode.DELETE:
  result = await slots.erase(view)
 else:
  result = await slots.rename(view,title)
 var message := "Ranura liberada." if mode == Mode.DELETE else "Título actualizado."
 if result != Status.VALID:
  write_failed.emit()
 if result == Status.CONFLICT:
  message = "La ranura ha cambiado en otra pestaña. Revisa los datos actualizados."
 elif result != Status.VALID:
  message = "No se pudo verificar el cambio. Revisa la ranura y vuelve a intentarlo."
 open(slots,number,message,current.point.kind if not current.is_empty() else "")
