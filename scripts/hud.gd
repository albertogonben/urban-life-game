extends CanvasLayer
var panel := Label.new()
var recent := PackedFloat64Array()
var frames := PackedFloat64Array()
var active := false
var previous := 0
var last_ui := 0
var distance := 0.0
var result := ""
@onready var player = get_parent().get_node("Player")

func _ready():
 add_child(panel)
 panel.position = Vector2(18,18)
 var bg := StyleBoxFlat.new()
 bg.bg_color = Color(.025,.055,.085,.91)
 bg.set_content_margin_all(14)
 bg.set_corner_radius_all(8)
 panel.add_theme_stylebox_override("normal",bg)
 panel.add_theme_font_size_override("font_size",18)
 panel.hide()
 if OS.has_feature("web"):
  JavaScriptBridge.eval("window.addEventListener('keydown',e=>{if(['F3','F8'].includes(e.key))e.preventDefault()},true)")

 if "--bench" in OS.get_cmdline_user_args() or (OS.has_feature("web") and JavaScriptBridge.eval("location.search==='?bench=1'")):
  benchmark()

func _input(e):
 if not e is InputEventKey or not e.pressed or e.echo:
  return
 if e.keycode == KEY_F3:
  panel.visible = not panel.visible
  last_ui = 0
 if e.keycode == KEY_F8:
  toggle()
 if e.keycode == KEY_F9 and result != "":
  if OS.has_feature("web"):
   JavaScriptBridge.download_buffer(result.to_utf8_buffer(),"Barrio-Brisa.txt","text/plain")
  else:
   DisplayServer.clipboard_set(result)

func toggle():
 if active and frames.size()<2:
  return
 active = not active
 if active:
  frames.clear()
  result = ""
  distance = 0
  previous = 0
 else:
  var total = 0.0
  var counts = [0,0,0]
  for ms in frames:
   total += ms
   for i in 3:
    if ms > [33.3,50,100][i]:
     counts[i]+=1
  frames.sort()
  var n = frames.size()
  result = "%.3f s · %d frames · %.2f FPS · %.2f m\nP95 %.2f ms · P99 %.2f ms · máx %.2f ms\n>33,3 / 50 / 100 ms   %d / %d / %d" % [total/1000,n,n*1000/total,distance,frames[ceili(.95*n)-1],frames[ceili(.99*n)-1],frames[-1],counts[0],counts[1],counts[2]]
  result += "\nP50 %.2f ms · primitivas / llamadas / objetos al cierre %s" % [frames[(n-1)>>1],render_stats()]
  print(result)
  panel.show()
  last_ui = 0

func _physics_process(_dt):
 if active and previous:
  distance += Vector2(player.get_position_delta().x,player.get_position_delta().z).length()

func _process(_dt):
 var now = Time.get_ticks_usec()
 if previous and now>previous:
  var ms = (now-previous)/1000.0
  if active:
   frames.append(ms)
  recent.append(ms)
  if recent.size()>120:
   recent.remove_at(0)
 previous = now
 if not panel.visible or now-last_ui<300000 or recent.is_empty():
  return
 last_ui = now
 var sum = 0.0
 var worst = 0.0
 for v in recent:
  sum += v
  worst = max(worst,v)
 var render = render_stats()
 var mem = Performance.get_monitor(Performance.MEMORY_STATIC)
 panel.text = "BARRIO BRISA    /    %s    ·    %s\n" % [get_viewport().get_texture().get_size(),"Midiendo · F8 terminar" if active else "F8 iniciar"]
 panel.text += "%d FPS   ·   %.2f ms   ·   media %.1f   ·   mín %.1f\n" % [Engine.get_frames_per_second(),recent[-1],1000*recent.size()/sum,1000/worst]
 panel.text += "Primitivas %s   ·   llamadas %s   ·   objetos %s\nMemoria Godot  %s" % [render[0],render[1],render[2],"%.1f MiB"%(mem/1048576) if mem>0 else "N/D"]
 if result != "":
  panel.text += "\n\n"+result+"\nF9 "+("descargar" if OS.has_feature("web") else "copiar")

func render_stats():
 var render = []
 for metric in [Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME,Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME,Performance.RENDER_TOTAL_OBJECTS_IN_FRAME]:
  var value = Performance.get_monitor(metric)
  render.append(str(int(value)) if value>0 else "N/D")
 return render

func benchmark():
 await get_tree().create_timer(3).timeout
 player.input_override = true
 for phase in ["idle","walk","run","tour"]:
  player.position = Vector3(-5,0,3.15)
  player.velocity = Vector3.ZERO
  player.rig.rotation.y = -PI/2
  player.rig.yaw = -PI/2
  player.test_running = phase=="run"
  player.test_direction = Vector2.ZERO if phase=="idle" else Vector2.UP
  panel.hide()
  toggle()
  var start = Time.get_ticks_msec()
  var focused = 0
  var route = [Vector2(10.9,3),Vector2(10.9,15),Vector2(-5,15),Vector2(-5,3)]
  var waypoint = 0
  while Time.get_ticks_msec()-start < (120100 if phase=="tour" else 21000):
   if player.position.x>6:
    player.test_direction = Vector2.DOWN
   if player.position.x< -6:
    player.test_direction = Vector2.UP
   if phase == "tour":
    var t = (Time.get_ticks_msec()-start)*.001
    var offset = route[waypoint]-Vector2(player.position.x,player.position.z)
    if offset.length()<.45:
     waypoint = (waypoint+1)%route.size()
    player.test_running = int(t/7)%2 == 1
    player.rig.yaw = atan2(-offset.x,-offset.y)+.45*sin(t)
    player.rig.desired_distance = 3.8+1.9*sin(.6*t)
    player.test_direction = offset.normalized().rotated(player.rig.rotation.y)
   if DisplayServer.window_is_focused():
    focused+=1
   await get_tree().process_frame
  toggle()
  var line = phase+" | focus "+str(focused)+" | "+result.replace("\n"," | ")
  print( "POC03 ",line)
  if OS.has_feature("web"):
   JavaScriptBridge.eval("window.runs=(window.runs||[]).concat("+JSON.stringify(line)+")")
 player.input_override = false
 if not OS.has_feature("web"):
  get_tree().quit()
