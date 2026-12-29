extends CanvasLayer

const UI = preload("res://scripts/mvp/selector.gd")
const Adapter = preload("res://scripts/mvp/storage/game_autosave.gd")
const Status = Adapter.Saves.Status
const HUD = preload("res://scripts/mvp/hud.gd")
enum Page { PAUSE, EXIT, OVERWRITE }
const PAUSE_OPTIONS := ["Continuar","Guardar partida","Volver al menú principal","Controles","Configuración"]
signal resume
signal leave
signal configure
signal controls

var adapter: Adapter
var page := Page.PAUSE
var choice := 0
var leaving := false
var busy := false
var heading: Label
var options: Array[Label] = []
var current: Label
var checkpoint: Label
var message: Label
var view := {}

func open(service: Adapter) -> void:
 adapter = service
 layer = 4
 var sheet := Control.new()
 add_child(sheet)
 var left := UI.panel(sheet,Rect2(32,150,368,379),HUD.INK)
 heading = UI.label(left,22,22,26,UI.MINT)
 for i in PAUSE_OPTIONS.size():
  options.append(UI.label(left,22,85+45*i,21))
 UI.label(left,22,325,16,UI.MUTED,"Arriba / Abajo     Intro   Elegir     Esc   Volver")
 var main = get_parent()
 if not main.player.visual.visible or main.player.rig.camera.global_position.distance_to(main.player.rig.global_position) <= .85:
  # A wall can compress the camera inside the model. Preserve the lens and use its T07 portrait.
  var portrait := TextureRect.new()
  portrait.position = Vector2(560,220)
  sheet.add_child(portrait)
  var view := UI.Cast.view(adapter.saves.identity.model,main.daylight.indoor,true)
  portrait.add_child(view)
  portrait.texture = view.get_texture()
 var right := UI.panel(sheet,Rect2(878,96,370,454),HUD.INK)
 UI.label(right,22,22,19,UI.MINT,"ESTADO ACTUAL")
 current = UI.label(right,22,62,20)
 UI.label(right,22,249,19,UI.MINT,"ÚLTIMO PUNTO GUARDADO")
 checkpoint = UI.label(right,22,289,18)
 var footer := UI.panel(sheet,Rect2(32,605,1216,76),HUD.INK)
 message = UI.label(footer,22,12,19,HUD.GOLD)
 select_page(Page.PAUSE)

func render(note := "") -> void:
 var saves := adapter.saves
 var session := saves.session
 var game := saves.current_game
 var labels := PAUSE_OPTIONS
 heading.text = "Pausa"
 if page == Page.EXIT:
  labels = ["Cancelar","Salir sin guardar","Guardar y salir"]
  heading.text = "Volver al menú principal"
 elif page == Page.OVERWRITE:
  labels = ["Cancelar","Sobrescribir manual"]
  heading.text = "Sustituir punto manual"
 for i in options.size():
  options[i].visible = i < labels.size()
  if options[i].visible:
   var blocked := session.mission_active and ((page == Page.PAUSE and i == 1) or (page == Page.EXIT and i == 2))
   options[i].modulate = Color("a3aeb5") if blocked else (UI.MINT if i == choice else Color.WHITE)
   options[i].text = ("›   " if i == choice else "     ") + labels[i]
 var goal := HUD.objective_text(session)
 current.text = "%s   ·   Ranura %d\n%s   ·   %s\n%d urbanitos   ·   %d XP\n%s de juego\n%s" % [
  game.name,game.slot,session.date,session.time_label(),session.balance,session.xp,
  UI.GameList.duration(saves.played),tr("Exploración libre") if goal.is_empty() else tr(goal)]
 current.size.x = 328
 current.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 var latest := Adapter.Saves.newest(view) if view.get("data",{}).get("game") == game.game else {}
 if latest.is_empty():
  checkpoint.text = "Sin punto válido disponible"
 else:
  var p: Dictionary = latest.point
  checkpoint.text = "%s   ·   %s UTC\n%s   ·   %02d:%02d\n%d urbanitos   ·   %d XP\n%s de juego" % [
   "Manual" if p.kind == "manual" else "Automático",Time.get_datetime_string_from_unix_time(p.written,true),
   p.date,p.minutes / 60.0,p.minutes % 60,p.balance,p.xp,UI.GameList.duration(p.played)]
 if note == "" and page == Page.EXIT:
  note = "Si sales sin guardar, perderás toda la sesión." if latest.is_empty() else "Salir sin guardar descarta el progreso posterior al último punto."
 if page == Page.OVERWRITE and note == "":
  note = "El nuevo punto sustituirá el guardado manual de esta ranura."
 if session.mission_active:
  note += ("\n" if note else "") + "No puedes guardar mientras haya una misión activa"
 if saves.session_only:
  note = "Solo esta sesión.   " + note
 message.text = note
 message.get_parent().visible = not note.is_empty()

func select_page(next: Page) -> void:
 page = next
 choice = 0
 view = adapter.saves.slots.snapshot(adapter.saves.current_game.slot)
 render()

func handle(event: InputEvent) -> void:
 if not busy and page == Page.PAUSE and choice == 0 and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and Rect2(410,96,450,460).has_point(event.position):
  resume.emit()
  return
 if busy or not event is InputEventKey or not event.pressed or event.echo:
  return
 if event.keycode in [KEY_LEFT,KEY_RIGHT]:
  return
 get_parent().audio.interface_key(event.keycode)
 match event.keycode:
  KEY_UP,KEY_DOWN:
   choice = wrapi(choice + (1 if event.keycode == KEY_DOWN else -1),0,PAUSE_OPTIONS.size() if page == Page.PAUSE else (2 if page == Page.OVERWRITE else 3))
   render()
  KEY_ESCAPE:
   back()
  KEY_ENTER,KEY_KP_ENTER:
   if choice == 0:
    back()
   elif page == Page.PAUSE and choice == 2:
    select_page(Page.EXIT)
   elif page == Page.PAUSE and choice == 3:
    controls.emit()
   elif page == Page.PAUSE and choice == 4:
    configure.emit()
   elif page == Page.EXIT and choice == 1:
    if not adapter.writing:
     leave.emit()
   elif not adapter.saves.session.mission_active and not adapter.writing:
    if page != Page.OVERWRITE:
     leaving = page == Page.EXIT
     if adapter.saves.current_game.manual != null:
      select_page(Page.OVERWRITE)
      return
    busy = true
    var result := await adapter.saves.save("manual",adapter.saves.played,page == Page.OVERWRITE,view.records)
    adapter.sync_status(result)
    busy = false
    if result == Status.VALID and leaving:
     leave.emit()
     return
    select_page(Page.PAUSE)
    if result == Status.VALID:
     render("Partida guardada.")
    elif result == Status.CONFLICT:
     render("La ranura ha cambiado en otra pestaña. Tu sesión sigue en pausa.")
    else:
     render("No se pudo verificar el guardado. Tu sesión sigue en pausa.")

func back() -> void:
 if page == Page.PAUSE:
  resume.emit()
 elif page == Page.OVERWRITE and leaving:
  select_page(Page.EXIT)
 else:
  select_page(Page.PAUSE)
