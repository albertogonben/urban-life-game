extends CanvasLayer

const UI = preload("res://scripts/mvp/selector.gd")
const MIN_SENSITIVITY := 50
const MAX_SENSITIVITY := 150
const SENSITIVITY_STEP := 25
enum Row { VOLUME, SENSITIVITY, FULLSCREEN }

signal closed

var choice := Row.VOLUME
var sensitivity_percent := 100
var fullscreen := false
var windowed_mode := Window.MODE_WINDOWED
var rows: Array[Label] = []

func _ready() -> void:
 layer = 6
 var sheet := Control.new()
 add_child(sheet)
 var panel := UI.panel(sheet,Rect2(64,154,492,412),UI.INK)
 UI.label(panel,30,27,34,Color.WHITE,"Configuración")
 for i in Row.size():
  var row := UI.panel(panel,Rect2(30,100+i*55,432,47),Color("1a354c"))
  row.get_theme_stylebox("panel").set_corner_radius_all(8)
  rows.append(UI.label(row,14,9,22))
 UI.label(panel,30,289,19,UI.MUTED,"Arriba / Abajo   Seleccionar")
 UI.label(panel,30,319,19,UI.MUTED,"Izq. / Der.   Ajustar     Intro   Alternar pantalla")
 UI.label(panel,30,349,19,UI.MUTED,"Esc   Volver")
 hide()

func open() -> void:
 choice = Row.VOLUME
 fullscreen = effective_fullscreen()
 render()
 show()

func effective_fullscreen() -> bool:
 if OS.has_feature("web"):
  return bool(JavaScriptBridge.eval("!!document.fullscreenElement"))
 return get_window().mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN]

func toggle_fullscreen() -> void:
 if OS.has_feature("web"):
  JavaScriptBridge.eval("""
   if (document.fullscreenElement) document.exitFullscreen().catch(() => {});
   else document.getElementById('canvas').requestFullscreen().catch(() => {});
  """)
 elif effective_fullscreen():
  get_window().mode = windowed_mode
 else:
  windowed_mode = get_window().mode
  get_window().mode = Window.MODE_FULLSCREEN

func _process(_delta: float) -> void:
 if visible:
  var effective := effective_fullscreen()
  if effective != fullscreen:
   fullscreen = effective
   render()

func render() -> void:
 var values: Array[String] = [
  "Volumen general   %d %%" % get_parent().audio.volume,
  "Sensibilidad de cámara   %d %%" % sensitivity_percent,
  "Pantalla completa   %s" % ("Sí" if fullscreen else "No")]
 for i in rows.size():
  var row: Panel = rows[i].get_parent()
  row.get_theme_stylebox("panel").bg_color = UI.MINT if i == choice else Color("1a354c")
  rows[i].add_theme_color_override("font_color",UI.INK if i == choice else Color.WHITE)
  rows[i].text = ("›   " if i == choice else "     ") + values[i]

func handle(event: InputEvent) -> void:
 if not event is InputEventKey or not event.pressed or event.echo:
  return
 var key: Key = event.keycode
 get_parent().audio.interface_key(key)
 match key:
  KEY_UP,KEY_DOWN:
   choice = wrapi(choice + (1 if key == KEY_DOWN else -1),0,Row.size())
  KEY_LEFT,KEY_RIGHT:
   var direction := 1 if key == KEY_RIGHT else -1
   if choice == Row.VOLUME:
    get_parent().audio.adjust(10*direction)
   elif choice == Row.SENSITIVITY:
    sensitivity_percent = clampi(sensitivity_percent + SENSITIVITY_STEP*direction,MIN_SENSITIVITY,MAX_SENSITIVITY)
    var rig = get_parent().player.rig
    rig.sensitivity = rig.SENSITIVITY*sensitivity_percent/100.0
  KEY_ENTER,KEY_KP_ENTER:
   if choice == Row.FULLSCREEN:
    toggle_fullscreen()
  KEY_ESCAPE:
   hide()
   closed.emit()
   return
 render()
