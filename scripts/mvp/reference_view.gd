extends CanvasLayer

const UI = preload("res://scripts/mvp/selector.gd")
enum Page { HELP, CREDITS }

const HELP := [
 ["Movimiento y cámara",
  "W y S avanzan y retroceden. A y D desplazan a los lados. Mantén Mayús para correr cuando puedas. Mueve el ratón para girar la cámara, usa la rueda para acercar o alejar y pulsa R para recentrar."],
 ["Interacción",
  "Pulsa E cuando aparezca la indicación para hablar, cruzar una puerta, recoger o entregar. Usa Intro para confirmar cuando se indique. En una oferta de reparto, Tab muestra los detalles."],
 ["Pausa y regreso al juego",
  "Esc cierra primero la interfaz abierta o abre la pausa durante la exploración. En pausa, elige Continuar y pulsa Intro, haz clic en la zona central con Continuar seleccionado o pulsa Esc. Si el juego queda a la espera del ratón, haz clic en el juego para recuperar el control."],
 ["Inventario",
  "Pulsa I al explorar o desde el catálogo del mercado. Arriba y Abajo recorren los objetos. Usa Intro para consumir o Supr para descartar cuando el objeto lo permita. Esc vuelve a la pantalla anterior."],
 ["Mapa",
  "Pulsa M para abrir el mapa. Arriba y Abajo seleccionan un destino e Intro pone o quita el marcador. Acerca o aleja con +, − o la rueda. Con zoom, desplaza la vista con W, A, S y D o arrastrando. Pulsa 0 para restablecer la vista y M o Esc para volver."],
 ["Teléfono",
  "Pulsa T para abrir o cerrar el teléfono. Arriba y Abajo seleccionan e Intro abre. Usa Re Pág y Av Pág para desplazar el contenido. Esc vuelve un nivel."],
 ["Navegación de menús",
  "Arriba y Abajo seleccionan, Intro abre o confirma y Esc vuelve al nivel anterior. En el menú principal también puedes usar las letras indicadas junto a las opciones. En Configuración, Izquierda y Derecha ajustan el volumen y la sensibilidad, e Intro alterna la pantalla completa en su fila."]]

const CREDITS := [
 ["Urban Life Game",
  "Diseño y desarrollo del proyecto. Barrio Brisa, escenarios y utilería propios sobre Rivermont. Modelado de Nico y Diego de autoría local."],
 ["Kayque Rotondo · CC0 1.0",
  "Lu Arantes, Rafa Okumura y el personaje adaptado para el empleado del banco. El esqueleto y parte de la locomoción de Nico y Diego derivan de Lu."],
 ["Quaternius · CC0 1.0",
  "Tree, Car y Flower Group de Street Showcase. Woman Casual y Man adaptados para personajes del barrio."],
 ["Dimitrios Savva · CC0 1.0",
  "Clean Asphalt, textura de asfalto de Poly Haven adaptada para Barrio Brisa."],
 ["Audio",
  "Música, ambientes y efectos generados con Sound de OpenAI y editados para el juego."],
 ["Godot Engine · MIT",
  "Motor y componentes con sus avisos en THIRD_PARTY_NOTICES.txt. La descarga web incluye las atribuciones y licencias en la carpeta licenses, con los avisos históricos de MakeHuman."]]

signal closed

var heading: Label
var scroll: ScrollContainer
var body: VBoxContainer

func _ready() -> void:
 layer = 6
 var sheet := Control.new()
 add_child(sheet)
 var panel := UI.panel(sheet,Rect2(64,78,830,564),UI.INK)
 heading = UI.label(panel,32,24,34)
 scroll = ScrollContainer.new()
 scroll.position = Vector2(32,88)
 scroll.size = Vector2(766,398)
 scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
 scroll.focus_mode = Control.FOCUS_NONE
 panel.add_child(scroll)
 body = VBoxContainer.new()
 body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 body.add_theme_constant_override("separation",18)
 scroll.add_child(body)
 UI.label(panel,32,510,18,UI.MUTED,"Arriba / Abajo o Re Pág / Av Pág   Desplazar      Esc   Volver")
 hide()

func open(page: Page) -> void:
 heading.text = "Ayuda y controles" if page == Page.HELP else "Créditos"
 for child in body.get_children():
  body.remove_child(child)
  child.queue_free()
 for section in HELP if page == Page.HELP else CREDITS:
  var block := VBoxContainer.new()
  block.add_theme_constant_override("separation",4)
  body.add_child(block)
  UI.label(block,0,0,22,UI.MINT,section[0])
  var description := UI.label(block,0,0,20,Color.WHITE,section[1])
  description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 show()
 scroll.scroll_vertical = 0

func handle(event: InputEventKey) -> void:
 if not event.pressed:
  return
 match event.keycode:
  KEY_UP: scroll.scroll_vertical -= 42
  KEY_DOWN: scroll.scroll_vertical += 42
  KEY_PAGEUP: scroll.scroll_vertical -= int(scroll.size.y) - 42
  KEY_PAGEDOWN: scroll.scroll_vertical += int(scroll.size.y) - 42
  KEY_ESCAPE:
   if not event.echo:
    get_parent().audio.interface_key(KEY_ESCAPE)
    hide()
    closed.emit()
