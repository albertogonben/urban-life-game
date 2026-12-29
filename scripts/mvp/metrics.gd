extends CanvasLayer

const GameAutosave = preload("res://scripts/mvp/storage/game_autosave.gd")

var qa := false
var timer := 0.0
var panel := Label.new()
var probe: JavaScriptObject
var meters := 0.0

func _ready() -> void:
 panel.position = Vector2(24, 670)
 panel.add_theme_constant_override("outline_size",5)
 panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
 panel.hide()
 add_child(panel)
 set_physics_process(false)
 if OS.has_feature("web"):
  qa = bool(JavaScriptBridge.eval("new URLSearchParams(location.search).get('qa') === '1'"))
  if qa and JavaScriptBridge.eval("typeof window.mvpProbe?.draw === 'function'"):
   probe = JavaScriptBridge.get_interface("mvpProbe")
   set_physics_process(true)
   RenderingServer.frame_post_draw.connect(sample_draw)

 elif "--capture-mvp" in OS.get_cmdline_user_args():
  await capture_route()

func _physics_process(_delta: float) -> void:
 # Metrics follows Player in the scene. Only count move_and_slide, never arrive().
 var player: CharacterBody3D = get_parent().player
 if player.is_physics_processing():
  var movement := player.get_position_delta()
  meters += Vector2(movement.x,movement.z).length()

func sample_draw() -> void:
 var main = get_parent()
 probe.draw(meters,main.session.controlled,main.switching,main.inside,main.in_shop)

func capture_route() -> void:
 var main = get_parent()
 await capture("native")
 main.set_process(false)
 main.set_control(true)
 main.inside = false
 main.session.crossed(&"leave_home")
 main.arrive(main.Brisa.STREET_SPAWN,-2.0)
 await capture("native-street")
 main.arrive(main.Brisa.MARKET,0)
 await capture("native-market")
 main.inside = true
 main.in_shop = true
 main.session.crossed(&"market")
 main.arrive(main.Brisa.SHOP_SPAWN,0)
 await capture("native-shop")
 main.arrive(main.Brisa.SHOP+Vector3(-.25,0,2.52),0)
 await capture("native-counter")
 main.start_dialog(&"merchant")
 main.hud.show_dialog(main.Dialog.OFFER)
 await capture("native-offer")
 main.accept_offer()
 main.set_control(true)
 main.arrive(main.Brisa.SHOP+Vector3(2.92,0,3.54),PI/2)
 await capture("native-shelves")
 main.arrive(main.Brisa.SHOP+Vector3(0,0,6.12),PI)
 await capture("native-exit")
 main.inside = false
 main.in_shop = false
 main.arrive(main.Brisa.PLAZA+Vector3(-3,0,2),-1.25)
 await capture("native-plaza")
 main.arrive(main.Brisa.PLAZA+Vector3.LEFT*1.3,-PI/2)
 await capture("native-neighbor")
 main.start_dialog(&"neighbor")
 await capture("native-thanks")
 main.hud.show_dialog(main.Dialog.NONE)
 main.set_control(true)
 await capture("native-reward")

func capture(file: String) -> void:
 for i in 4:
  await get_tree().physics_frame
 # The native fixture disables Main._process to bypass pointer capture.
 get_parent().update_player_visibility()
 await RenderingServer.frame_post_draw
 if get_viewport().get_texture().get_image().save_png("res://builds/qa/"+file+".png") != OK:
  push_error("Native capture failed")

func _unhandled_input(event: InputEvent) -> void:
 if event.is_action_pressed("toggle_fps"):
  panel.visible = not panel.visible

func _process(delta: float) -> void:
 timer += delta
 if timer < 0.1:
  return
 timer = 0
 if panel.visible:
  panel.text = "%d FPS" % Engine.get_frames_per_second()
 if qa:
  var main = get_parent()
  var p = main.player
  var camera := get_viewport().get_camera_3d()
  var settings = main.settings
  var config := {}
  if settings.visible:
   config = {"choice":settings.choice,"sensitivity":settings.sensitivity_percent,
    "fullscreen":settings.fullscreen,"text":settings.rows[settings.Row.FULLSCREEN].text}
  var reference = main.reference
  var reading := {}
  if reference.visible:
   var text: Array[String] = []
   for block in reference.body.get_children():
    for label in block.get_children():
     text.append(label.text)
   reading = {"title":reference.heading.text,"text":"\n".join(text),"scroll":reference.scroll.scroll_vertical}
  if main.selector:
   var ui = main.selector
   var state := {"audio":main.audio.snapshot(),"step":ui.Step.keys()[ui.step],"name":ui.field.text,
    "model":ui.Cast.IDS[ui.index],"active":main.session.controlled,
    "turn":ui.model.rotation.y if ui.model else 0,"moving":p.is_physics_processing(),
    "warning":ui.warning.text,"error":ui.error.text,"focus":OS.get_keycode_string(ui.focus) if ui.focus >= 0 else ui.options[ui.focus],
    "checkpoint":ui.checkpoint.text,"camera":str(camera.name),"view":str(camera.global_transform)}
   if ui.games.visible:
    var games = ui.games
    state.merge({"slot":games.number,"mode":games.Mode.keys()[games.mode],
     "heading":games.heading.text,"info":games.info.text,"choice":games.tabs.text,
     "title":games.cards[games.number].title.text,"edit":games.editor.text,
     "person":games.cards[games.number].person.text,"message":games.notice.text})
   if not config.is_empty():
    state.settings = config
   if not reading.is_empty():
    state.reference = reading
   JavaScriptBridge.eval("window.mvpQA = " + JSON.stringify(state))
   return
  var hud = main.hud
  var session = main.session
  var destination = main.destination()
  var stats := {"population":main.world.residents.size(),"scene":main.scene_file_path,"players":get_tree().get_nodes_in_group("player").size(),
   "objective":hud.objective.text if hud.objective.visible else "",
   "destination":destination.id if destination else "","marker":hud.marker.visible,
   "hint":hud.hint.text if hud.hint.visible else "","dialog":main.Dialog.keys()[hud.dialog],
   "notice":hud.notice.text if hud.notice.visible else "","seconds":hud.notice_left,
   "warning":hud.warning.text if hud.warning.visible else "","date":session.date,
   "save":main.Autosave.Status.keys()[main.autosave.status],"shop":main.in_shop,
   "restricted":main.world.west_limit.collision_layer != 0 or main.world.east_limit.collision_layer != 0,
   "balance":session.balance,"xp":session.xp,"free":session.free_slots,"parcel":session.has_package,
   "completed":session.completed,"shopping":session.shopping_unlocked,"next":session.mis002_unlocked,
   "next_list":session.mis003_unlocked,"box_step":main.Session.BoxStep.keys()[session.box_step],
   "list_step":main.Session.ListStep.keys()[session.list_step],"list_remaining":session.list_remaining,
   "unlocked_repeatables":session.unlocked_repeatables,
   "camera":str(camera.name),"view":str(camera.global_transform),"facing":p.visual.rotation.y,
   "model":p.visual.character_id,"name":p.visual.display_name,"motion":p.visual.current_state,"pitch":p.rig.pitch,
   "visible":p.visual.visible,"arm":p.rig.camera.global_position.distance_to(p.rig.global_position),
   "time":main.session.time_label(),"active":main.session.controlled,"x":p.position.x,"z":p.position.z,
   "inside":main.inside,"prompt":main.get_node("HUD/Prompt").text if main.selected else "",
   "target":main.selected.id if main.selected else "",
   "door":main.selected != null and not main.selected.body,"switching":main.switching,
   "speed":p.velocity.length(),"yaw":p.rig.yaw,"zoom":p.rig.desired_distance,"metrics":panel.visible}
  stats.audio = main.audio.snapshot()
  if not config.is_empty():
   stats.settings = config
  if not reading.is_empty():
   stats.reference = reading
  stats.daylight = {"minute":main.daylight.minute,
   "lamps":main.world.lamps[0].visible,"showcase":main.world.market_glass.emission_energy_multiplier}
  var map = hud.district_map
  var navigation = main.navigation
  stats.navigation = {"open":map.visible,"mini":hud.minimap.visible and hud.visible,
   "objective":navigation.objective,"waypoint":navigation.waypoint,"stops":navigation.stops,
   "path":navigation.path.size(),"heading":navigation.heading,
   "x":navigation.position.x,"z":navigation.position.y}
  if map.visible:
   stats.navigation.merge({"selected":map.view.selected,"zoom":map.view.zoom,
    "center_x":map.view.center.x,"center_z":map.view.center.y,"mark":map.mark.visible,
    "detail":map.detail.text})
  if hud.phone.visible:
   var phone = hud.phone
   var focus := get_viewport().gui_get_focus_owner() as Button
   stats.phone = {"page":phone.Page.keys()[phone.page],"status":phone.status.text,
    "detail":phone.detail.text if phone.content.visible else "","map":phone.map_button.visible,
    "focus":focus.text if focus else ""}
  if hud.stock.visible:
   var stock = hud.stock
   stats.stock = {"rows":stock.rows.item_count,"detail":stock.detail.text,
    "message":stock.message.text,"action":stock.Action.keys()[stock.action],"confirm":stock.confirm}
  if hud.dialog == main.Dialog.MENU:
   stats.counter = hud.speech.text
  stats.mail_wait = session.mail_wait
  stats.urgent_wait = session.urgent_wait
  stats.urgent_remaining = session.urgent_remaining
  stats.urgent_pending = session.urgent_pending
  stats.weekly_wait = session.weekly_wait
  stats.weekly_remaining = session.weekly_remaining
  stats.weekly_missing = session.weekly_missing() if session.weekly_active else {}
  if hud.dialog == main.Dialog.WEEKLY_OFFER:
   stats.weekly_offer = session.weekly_offer
   stats.weekly_speech = hud.speech.text
  if hud.dialog == main.Dialog.URGENT_OFFER:
   stats.urgent_offer = session.urgent_offer
   stats.urgent_quote = session.urgent_quote
   stats.urgent_speech = hud.speech.text
  if hud.dialog == main.Dialog.MAIL_OFFER:
   stats.mail_offer = session.mail_offer
   stats.mail_speech = hud.speech.text
  if main.autosave is GameAutosave:
   stats.pause = main.pause_menu.Page.keys()[main.pause_menu.page] if main.pause_menu else ""
   if main.pause_menu:
    stats.choice = main.pause_menu.choice
    stats.message = main.pause_menu.message.text
   stats.played = main.autosave.saves.played
   stats.game = main.autosave.saves._base.get("game","")
  JavaScriptBridge.eval("window.mvpQA = " + JSON.stringify(stats))
