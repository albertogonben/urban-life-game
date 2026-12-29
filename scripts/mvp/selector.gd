extends CanvasLayer

const Cast = preload("res://scripts/mvp/protagonists.gd")
const GameList = preload("res://scripts/mvp/game_list.gd")
const BRAND = preload("res://assets/ui/icon.svg")
const BRISA_IMAGE = preload("res://assets/ui/barrio-brisa.png")
const INK := Color("102538")
const MINT := Color("76ead2")
const MUTED := Color("bed1df")
enum Step { HOME, GAMES, BROWSE, EDIT, READY, BUSY }
enum Entry { HELP = -1, CREDITS = -2 }
const HOME_ROW_TOP := 200
const HOME_ROW_PITCH := 43
signal chosen(model: String, protagonist: String, migrate: bool)
signal command(option: int)
signal back

var step := Step.HOME
var index := 0
var migrating := false
var games := GameList.new()
var options := {}
var focus := 0
var from_list := false
var destination := 0
var confirmed := ""
var sheet := Control.new()
var background := ColorRect.new()
var subtitle: Label
var home: Panel
var rows: Array[Label] = []
var checkpoint: Label
var field := LineEdit.new()
var portraits: Array[Panel] = []
var stage := SubViewportContainer.new()
var model: Node3D
var age: Label
var bio: Label
var action: Label
var help: Label
var heading: Label
var warning: Label
var error: Label
var arrows: Label
var preparation: TextureRect

static func panel(parent: Control, rect: Rect2, color: Color) -> Panel:
 var box := Panel.new()
 var style := StyleBoxFlat.new()
 style.bg_color = color
 style.set_corner_radius_all(18)
 box.add_theme_stylebox_override("panel",style)
 box.position = rect.position
 box.size = rect.size
 parent.add_child(box)
 return box

static func label(parent: Control, x: int, y: int, font: int, color := Color.WHITE, value := "") -> Label:
 var item := Label.new()
 item.position = Vector2(x,y)
 item.add_theme_font_size_override("font_size",font)
 item.add_theme_color_override("font_color",color)
 item.text = value
 parent.add_child(item)
 return item

func _ready() -> void:
 layer = 5
 background.color = INK
 background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 add_child(background)
 subtitle = label(background,86,40,19,MINT,"URBAN LIFE    /    BARRIO BRISA")
 home = panel(background,Rect2(64,68,492,635),Color(0.048,0.10,0.15,0.97))
 home.hide()
 label(home,34,28,21,MINT,"Rivermont  /  Barrio Brisa")
 var symbol := TextureRect.new()
 symbol.texture = BRAND
 symbol.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 symbol.position = Vector2(34,63)
 symbol.size = Vector2(62,62)
 home.add_child(symbol)
 label(home,111,53,60,Color.WHITE,"Urban Life")
 checkpoint = label(home,34,137,19,MUTED)
 checkpoint.size.x = 424
 checkpoint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 for i in 7:
  var row := panel(home,Rect2(34,HOME_ROW_TOP+i*HOME_ROW_PITCH,424,38),INK)
  row.get_theme_stylebox("panel").set_corner_radius_all(8)
  rows.append(label(row,14,4,22))
 warning = label(home,34,0,18,Color("ffcd86"))
 warning.size.x = 424
 warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 label(home,34,599,18,MUTED,"Arriba / Abajo   Elegir          Intro   Abrir")
 background.add_child(sheet)
 sheet.hide()
 panel(sheet,Rect2(76,100,456,524),Color("c4e3df"))
 stage.position = Vector2(124,108)
 stage.scale = Vector2(.5,.5)
 sheet.add_child(stage)
 arrows = label(sheet,93,642,18,MUTED,"Izq. / Der.   Girar       Arriba / Abajo   Cambiar")
 heading = label(sheet,603,92,37)
 for id in Cast.IDS:
  var box := panel(sheet,Rect2(604+portraits.size()*108,163,92,92),MINT)
  portraits.append(box)
  var image := TextureRect.new()
  image.position = Vector2(6,6)
  image.scale = Vector2(.5,.5)
  box.add_child(image)
  var portrait := Cast.view(id,get_parent().daylight.indoor,true)
  image.add_child(portrait)
  image.texture = portrait.get_texture()
 age = label(sheet,835,193,23,MUTED)
 label(sheet,604,282,17,MINT,"NOMBRE")
 field.position = Vector2(604,312)
 field.size = Vector2(550,60)
 field.add_theme_font_size_override("font_size",29)
 field.max_length = 18
 field.context_menu_enabled = false
 field.mouse_filter = Control.MOUSE_FILTER_IGNORE
 field.add_theme_color_override("font_uneditable_color",Color.WHITE)
 sheet.add_child(field)
 error = label(sheet,604,376,17,Color("ffcd86"))
 bio = label(sheet,604,416,22,MUTED)
 bio.size.x = 556
 bio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 panel(sheet,Rect2(604,566,552,58),MINT)
 action = label(sheet,628,580,21,INK)
 help = label(sheet,604,642,19,MUTED)
 background.add_child(games)
 games.setup(self)
 preparation = TextureRect.new()
 preparation.texture = BRISA_IMAGE
 preparation.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 preparation.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 background.add_child(preparation)
 preparation.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var status := panel(preparation,Rect2(64,510,390,146),Color("0d2032f2"))
 label(status,24,15,32,Color.WHITE,"Barrio Brisa")
 label(status,26,63,20,MUTED,"Preparando partida…")
 var indicator := ProgressBar.new()
 indicator.position = Vector2(26,107)
 indicator.size = Vector2(338,10)
 indicator.show_percentage = false
 indicator.indeterminate = true
 indicator.modulate = MINT
 status.add_child(indicator)
 preparation.hide()

func show_preparation() -> void:
 step = Step.BUSY
 sheet.hide()
 subtitle.hide()
 preparation.show()

func portrait(id: String) -> Texture2D:
 return portraits[Cast.IDS.find(id)].get_child(0).texture

func menu(actions: Dictionary, summary: String, message: String, restore_focus: bool) -> void:
 options = actions
 if not restore_focus or focus not in options:
  focus = options.keys()[0]
 step = Step.HOME
 games.hide()
 sheet.hide()
 subtitle.hide()
 background.color = Color.TRANSPARENT
 checkpoint.text = summary
 warning.position.y = HOME_ROW_TOP + HOME_ROW_PITCH*options.size() + 2
 warning.text = message.strip_edges()
 update_rows()
 home.show()

func update_rows() -> void:
 var keys := options.keys()
 for i in rows.size():
  var item := rows[i]
  var row: Panel = item.get_parent()
  row.visible = i < keys.size()
  if row.visible:
   var selected: bool = keys[i] == focus
   row.get_theme_stylebox("panel").bg_color = MINT if selected else INK
   item.add_theme_color_override("font_color",INK if selected else Color.WHITE)
   item.text = ("›   " if selected else "     ") + options[keys[i]]

func hide_home() -> void:
 home.hide()
 subtitle.show()
 background.color = INK

func manage(storage: GameList.Saves.Slots, slot: int, message := "") -> void:
 preparation.hide()
 step = Step.GAMES
 sheet.hide()
 hide_home()
 games.open(storage,slot,message)

func begin(number: int, migrate := false) -> void:
 from_list = step == Step.GAMES
 destination = number
 migrating = migrate
 games.hide()
 select_model(0)

func browse() -> void:
 step = Step.BROWSE
 arrows.show()
 heading.text = "Recuperar progreso de Lu" if migrating else "Elige protagonista    /    %d" % destination
 action.text = "Intro     Editar nombre"
 help.text = "Esc     Volver"
 error.text = ""
 field.editable = false
 field.focus_mode = Control.FOCUS_NONE
 field.text = confirmed

func select_model(next: int) -> void:
 hide_home()
 sheet.show()
 index = wrapi(next,0,Cast.IDS.size())
 for i in portraits.size():
  portraits[i].get_theme_stylebox("panel").bg_color = MINT if index == i else Color("506579")
 if stage.get_child_count():
  stage.get_child(0).free()
 var id: String = Cast.IDS[index]
 var view := Cast.view(id,get_parent().daylight.indoor)
 stage.add_child(view)
 model = view.get_node("Visual")
 confirmed = model.display_name
 age.text = "%d años" % Cast.PEOPLE[id].age
 bio.text = Cast.PEOPLE[id].bio
 browse()

func edit() -> void:
 step = Step.EDIT
 arrows.hide()
 field.editable = true
 field.focus_mode = Control.FOCUS_ALL
 field.grab_focus()
 field.edit()
 field.select_all()
 action.text = "Intro     Confirmar nombre"
 help.text = "Esc     Cancelar edición     ·     Máximo 18 caracteres"

func confirm_name() -> void:
 var value := field.text.strip_edges()
 if RegEx.create_from_string("[^\\s\\p{Z}]").search(value) == null:
  error.text = "Escribe un nombre que no esté en blanco."
  return
 confirmed = value
 browse()
 step = Step.READY
 action.text = "Intro     Recuperar e iniciar" if migrating else "Intro     Iniciar partida"
 help.text = "Esc     Revisar selección"

func _input(event: InputEvent) -> void:
 if not visible:
  return
 if not event is InputEventKey or not event.pressed:
  return
 var key: Key = event.keycode
 if step == Step.GAMES:
  if not event.echo and not games.busy and (games.mode != GameList.Mode.TITLE or key in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]):
   get_parent().audio.interface_key(key)
  games.handle(event)
  return
 if step == Step.EDIT and key not in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]:
  return # Only LineEdit receives text, selection and cursor movement.
 get_viewport().set_input_as_handled()
 if event.echo or step == Step.BUSY:
  return
 get_parent().audio.interface_key(KEY_ENTER if step == Step.HOME and key in options else key)
 if step == Step.HOME:
  if key in [KEY_UP,KEY_DOWN]:
   var index_next := options.keys().find(focus) + (1 if key == KEY_DOWN else -1)
   focus = options.keys()[wrapi(index_next,0,options.size())]
   update_rows()
   return
  var option := focus if key in [KEY_ENTER,KEY_KP_ENTER] else int(key)
  if option in options:
   focus = option
   step = Step.BUSY
   command.emit(option)
 elif key == KEY_ESCAPE:
  if step == Step.BROWSE:
   back.emit()
  else:
   browse()
 elif key in [KEY_ENTER,KEY_KP_ENTER]:
  match step:
   Step.BROWSE: edit()
   Step.EDIT: confirm_name()
   Step.READY:
    step = Step.BUSY
    action.text = "Preparando partida…"
    chosen.emit(Cast.IDS[index],confirmed,migrating)
 elif key in [KEY_UP,KEY_DOWN]:
  select_model(index + (1 if key == KEY_DOWN else -1))
 elif key in [KEY_LEFT,KEY_RIGHT]:
  model.rotate_y(PI/6 if key == KEY_RIGHT else -PI/6)
