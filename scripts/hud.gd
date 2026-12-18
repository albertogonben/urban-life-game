extends CanvasLayer
var fps: Label
var hint: Label
var timer := 0.0

func _ready() -> void:
 var root := Control.new()
 root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 root.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(root)
 var header := PanelContainer.new()
 header.position = Vector2(26,24)
 var style := StyleBoxFlat.new()
 style.bg_color = Color(0.055,0.14,0.17,0.94)
 style.corner_radius_top_left = 12
 style.corner_radius_top_right = 12
 style.corner_radius_bottom_left = 12
 style.corner_radius_bottom_right = 12
 style.content_margin_left = 20
 style.content_margin_right = 20
 style.content_margin_top = 14
 style.content_margin_bottom = 14
 header.add_theme_stylebox_override("panel",style)
 header.mouse_filter = Control.MOUSE_FILTER_IGNORE
 root.add_child(header)
 var stack := VBoxContainer.new()
 header.add_child(stack)
 _label(stack,"U R B A N   L I F E",24,Color("f4e6cc"))
 _label(stack,"BARRIO BRISA    /    PoC 0.0.1",12,Color("8bc3bc"))
 var bottom := PanelContainer.new()
 bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
 bottom.position = Vector2(26,-112)
 bottom.add_theme_stylebox_override("panel",style)
 bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
 root.add_child(bottom)
 var controls := VBoxContainer.new()
 bottom.add_child(controls)
 _label(controls,"WASD  Mover     SHIFT  Correr     RATÓN  Cámara",16,Color("f4e6cc"))
 _label(controls,"ESC  Liberar ratón     F3  Mostrar / ocultar FPS",13,Color("a9c6c5"))
 hint = _label(controls,"Clic para explorar el barrio",14,Color("edbe80"))
 fps = _label(root,"",15,Color("f4e6cc"))
 fps.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
 fps.position = Vector2(-190,30)
 fps.visible = false

func _label(parent: Node, text: String, size: int, color: Color) -> Label:
 var label := Label.new()
 label.text = text
 label.add_theme_font_size_override("font_size",size)
 label.add_theme_color_override("font_color",color)
 label.mouse_filter = Control.MOUSE_FILTER_IGNORE
 parent.add_child(label)
 return label

func _process(delta: float) -> void:
 hint.text = "Exploración libre · Luz de mediodía" if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else "Clic para explorar el barrio"
 timer += delta
 if timer > 0.5:
  fps.text = "%d FPS · Compatibility" % Engine.get_frames_per_second()
  timer = 0.0

func _unhandled_input(event: InputEvent) -> void:
 if event.is_action_pressed("toggle_fps"):
  fps.visible = not fps.visible
