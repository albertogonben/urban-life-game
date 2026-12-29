extends Node3D

const Brisa = preload("res://scripts/mvp/brisa.gd")
const Hud = preload("res://scripts/mvp/hud.gd")
const Dialog = Hud.Dialog
const Cast = preload("res://scripts/mvp/protagonists.gd")
const Selector = preload("res://scripts/mvp/selector.gd")
const GameAutosave = preload("res://scripts/mvp/storage/game_autosave.gd")
const Saves = GameAutosave.Saves
const Migration = preload("res://scripts/mvp/storage/migration.gd")
const Status = Saves.Status
const PauseMenu = preload("res://scripts/mvp/pause_menu.gd")
var audio := preload("res://scripts/mvp/audio.gd").new()
var settings := preload("res://scripts/mvp/settings.gd").new()
var reference := preload("res://scripts/mvp/reference_view.gd").new()
var pause_menu: PauseMenu
var selector: Selector
var migration: Migration
var offer: Dictionary
var free_slot := 0
var played_seconds := 0.0
var legacy_trial := false
signal talk_requested(id: StringName)
var selected: Brisa.Target
var inside := true
var in_shop := false
var switching := false
var exterior_zoom := 3.2
@onready var world = $BarrioBrisa
const Session = preload("res://scripts/mvp/session/session.gd")
const Browser = preload("res://scripts/mvp/storage/browser.gd")
const Autosave = preload("res://scripts/mvp/storage/autosave.gd")
var session := Session.new()
var autosave: Autosave
var requesting_lock := false
var dialog_escape_ms := -1000
var navigation := Hud.BrisaMap.Navigation.new()
var map_from_phone := false
var mission_from_inventory := false
var list_save_in_progress := false
@onready var player = $Player
@onready var hud: Hud = $HUD
@onready var daylight = $Day

func _enter_tree() -> void:
 # Preserve the isolated D1 and locomotion fixtures.
 var preview := ""
 legacy_trial = "--capture-mvp" in OS.get_cmdline_user_args() or $Player/Visual.character_id == &"rig_trial"
 for id in Cast.IDS:
  if "--"+id in OS.get_cmdline_user_args():
   preview = id
 if OS.has_feature("web"):
  preview = str(JavaScriptBridge.eval("""(() => {
   const params = new URLSearchParams(location.search);
   return params.get('qa') === '1' ? (params.get('model') || (params.has('legacy') ? 'legacy' : '')) : '';
  })()"""))
 legacy_trial = legacy_trial or preview in Cast.IDS or preview == "legacy"
 if preview in Cast.IDS:
  var original := $Player/Visual
  original.replace_by(Cast.visual(preview))
  original.free()
 for binding in [["move_forward",KEY_W],["move_back",KEY_S],["move_left",KEY_A],
  ["move_right",KEY_D],["sprint",KEY_SHIFT],["toggle_fps",KEY_F3],
  ["reset_camera",KEY_R],["interact",KEY_E],["pause",KEY_ESCAPE],
  ["confirm",KEY_ENTER],["details",KEY_TAB],["retry_save",KEY_G],["open_map",KEY_M],["open_phone",KEY_T]]:
  if not InputMap.has_action(binding[0]):
   InputMap.add_action(binding[0])
   var key := InputEventKey.new()
   key.physical_keycode = binding[1]
   InputMap.action_add_event(binding[0],key)

func _ready() -> void:
 add_child(audio)
 add_child(settings)
 settings.closed.connect(restore_menu)
 add_child(reference)
 reference.closed.connect(restore_menu)
 hud.cue_requested.connect(audio.notify)
 talk_requested.connect(start_dialog)
 navigation.initialize(world.targets)
 hud.minimap.navigation = navigation
 hud.district_map.closed.connect(close_map)
 hud.phone.back_requested.connect(phone_back)
 hud.phone.map_requested.connect(open_map)
 hud.phone.inventory_requested.connect(open_phone_inventory)
 hud.stock.phone_back_requested.connect(dialog_back)
 hud.stock.phone_mission_requested.connect(open_inventory_mission)
 if OS.has_feature("web"):
  JavaScriptBridge.eval("""
   window.mvpLost = false;
   const canvas = document.getElementById('canvas');
   document.addEventListener('pointerlockchange', () => {
    if (!document.pointerLockElement) window.mvpLost = true;
   });
   document.addEventListener('pointerlockerror', () => window.mvpLost = true);
   document.addEventListener('visibilitychange', () => {
    if (document.hidden) window.mvpLost = true;
   });
   canvas.addEventListener('wheel', e => {
    if (document.pointerLockElement === canvas) e.preventDefault();
   }, {passive:false});
   window.addEventListener('keydown', e => {
    if (e.key === 'F3' || (e.key === 'Tab' && document.pointerLockElement)) e.preventDefault();
   }, true);
  """)
 pause_game()
 player.rig.camera.make_current()
 if autosave or legacy_trial:
  if not autosave:
   autosave = Autosave.new(Browser.new($Metrics.qa))
  autosave.start(session)
  world.update_route(session.has_package,session.completed,session.tutorial_complete)
  arrive(Brisa.START,0)
  return
 migration = Migration.new($Metrics.qa)
 open_menu()

func open_menu() -> void:
 audio.quiet = 6.0
 audio.clear_notices()
 daylight.update_time(session)
 hud.hide()
 player.hide()
 player.process_mode = PROCESS_MODE_DISABLED
 selector = Selector.new()
 add_child(selector)
 selector.chosen.connect(create_game)
 selector.command.connect(menu_command)
 selector.back.connect(leave_selector)
 selector.games.create.connect(selector.begin)
 selector.games.back.connect(return_to_entry)
 selector.games.load_requested.connect(play_saved)
 selector.games.write_failed.connect(audio.notify.bind("critical"))
 selector.home.visibility_changed.connect(update_menu_camera)
 show_entry()

func update_menu_camera() -> void:
 if settings.visible or reference.visible:
  return
 if selector.home.is_visible_in_tree():
  $MenuCamera.make_current()
 else:
  player.rig.camera.make_current()

func return_to_entry() -> void:
 show_entry("",true)

func show_entry(message := "", restore_focus := false) -> void:
 offer = migration.inspect()
 var actions := {}
 var summary := ""
 if offer.status == Status.PENDING:
  actions[KEY_R] = "[R]    Reintentar recuperación de Lu"
  message += "  Recuperación pendiente en la ranura %d." % offer.pending.slot
 else:
  var latest := scan_slots()
  if not latest.is_empty():
   actions[KEY_C] = "[C]    Continuar"
   summary = "%s\nBarrio Brisa · Día %d · %d urbanitos · %d XP" % [
    latest.data.name,int(latest.point.date.right(2)),latest.point.balance,latest.point.xp]
  actions[KEY_N] = "[N]    Nueva partida"
  actions[KEY_L] = "[L]    Cargar y gestionar partidas"
  if offer.status in [Status.CONFIRM,Status.RECOVERED]:
   actions[KEY_R] = "[R]    Recuperar progreso de Lu"
   if offer.status == Status.RECOVERED:
    message += "\nSe puede recuperar la copia de seguridad de Lu."
  if offer.status == Status.UNAVAILABLE and message == "":
   message = "Solo esta sesión. El guardado requiere almacenamiento disponible en Chrome."
 actions[Selector.Entry.HELP] = "Ayuda y controles"
 actions[Selector.Entry.CREDITS] = "Créditos"
 actions[KEY_NONE] = "Configuración"
 selector.menu(actions,summary,message,restore_focus)

func scan_slots() -> Dictionary:
 var latest := {}
 free_slot = 0
 for number in Saves.Format.SLOTS:
  var record := migration.slots.read(number)
  if record.status == Status.EMPTY and free_slot == 0:
   free_slot = number
  if record.has("data") and record.data.model in Cast.IDS:
   latest = Saves.newest(record,latest)
 return latest

func menu_command(key: int) -> void:
 if key == KEY_NONE:
  open_settings()
  return
 if key in [Selector.Entry.HELP,Selector.Entry.CREDITS]:
  open_reference(reference.Page.HELP if key == Selector.Entry.HELP else reference.Page.CREDITS)
  return
 var latest := scan_slots()
 match key:
  KEY_C:
   if not latest.is_empty():
    play_saved(latest)
   else:
    show_entry("Ya no hay un punto disponible.")
  KEY_L:
   selector.manage(migration.slots,1)
  KEY_N:
   if free_slot:
    selector.begin(free_slot)
   elif migration.slots.read(1).status == Status.UNAVAILABLE:
    selector.begin(1) # Session only. Creation still checks for an empty slot.
   else:
    selector.manage(migration.slots,1,"Las tres ranuras están ocupadas. Selecciona una y pulsa Supr para liberarla.")
  KEY_R:
   if offer.status == Status.PENDING:
    var draft: Dictionary = offer.pending
    selector.destination = draft.slot
    await create_game(draft.model,draft.name,true)
   else:
    selector.begin(offer.free[0],true)

func leave_selector() -> void:
 if selector.from_list:
  selector.manage(migration.slots,selector.destination)
 else:
  return_to_entry()

func create_game(model: String, protagonist: String, migrate: bool) -> void:
 var number := selector.destination
 if migrate:
  if await migration.confirm(number,model,protagonist) == Status.VALID:
   var saved := Saves.newest(migration.slots.read(number))
   if not saved.is_empty() and saved.data.model == model and saved.data.name == protagonist:
    play_saved(saved)
    return
  show_entry("No se pudo verificar la recuperación. Se conserva el original.")
  audio.notify("critical")
  return
 selector.show_preparation()
 # Submit the loading view before synchronous setup or a fast storage result.
 if DisplayServer.get_name() != "headless":
  await RenderingServer.frame_post_draw
  await get_tree().process_frame
 var saves := Saves.new($Metrics.qa)
 saves.slots = migration.slots
 var result := await saves.start(Saves.Format.new_game(number,model,protagonist))
 if result in [Status.VALID,Status.UNAVAILABLE,Status.WRITE_FAILED]:
  enter_studio(saves)
 else:
  selector.manage(migration.slots,number,"No se pudo crear la partida. La ranura ha cambiado. Revisa los datos actualizados.")
  audio.notify("critical")

func play_saved(expected: Dictionary) -> void:
 var saves := Saves.new($Metrics.qa)
 saves.slots = migration.slots
 var number: int = expected.data.slot
 var result := saves.load_point(number,expected.point.kind,expected)
 if result in [Status.VALID,Status.READ_ONLY,Status.RECOVERED] and saves.identity.model in Cast.IDS:
  enter_studio(saves)
 else:
  selector.manage(migration.slots,number,"La ranura ha cambiado. Revisa los datos antes de cargar.")

func enter_studio(saves: Saves) -> void:
 selector.set_process_input(false)
 selector.hide()
 selector.queue_free()
 selector = null
 inside = true
 in_shop = false
 exterior_zoom = 3.2
 played_seconds = 0.0
 navigation.waypoint = &""
 hud.notice_left = 0
 hud.bank_notice_left = 0
 session = saves.session
 daylight.update_time(session)
 session.bank_activity.connect(hud.show_bank_activity)
 session.weekly_resolved.connect(finish_weekly)
 autosave = GameAutosave.new(saves)
 autosave.write_failed.connect(audio.notify.bind("critical"))
 if autosave.status != Autosave.Status.OK:
  audio.notify("warning" if autosave.status == Autosave.Status.RECOVERED else "critical")
 player.visual.free()
 player.visual = Cast.visual(saves.identity.model)
 player.visual.display_name = saves.identity.name
 player.add_child(player.visual)
 player.rig.camera.make_current()
 player.show()
 player.process_mode = PROCESS_MODE_INHERIT
 world.update_route(session.has_package,session.completed,session.tutorial_complete)
 world.update_box(false)
 world.update_urgent_bags([])
 arrive(Brisa.START,0)
 pause_game()
 hud.show()

func open_pause() -> void:
 if switching or not autosave is GameAutosave:
  pause_game()
  return
 pause_game()
 hud.hide()
 audio.interface_key(KEY_ESCAPE)
 player.rig.set_physics_process(false)
 player.rig.arm.process_mode = PROCESS_MODE_DISABLED
 pause_menu = PauseMenu.new()
 add_child(pause_menu)
 pause_menu.open(autosave)
 pause_menu.resume.connect(resume_pause)
 pause_menu.leave.connect(leave_game)
 pause_menu.configure.connect(open_settings)
 pause_menu.controls.connect(open_reference.bind(reference.Page.HELP))

func open_settings() -> void:
 settings.open()
 hide_origin_menu()

func open_reference(page: int) -> void:
 reference.open(page)
 hide_origin_menu()

func hide_origin_menu() -> void:
 if selector:
  selector.hide()
 else:
  pause_menu.hide()

func restore_menu() -> void:
 if selector:
  selector.step = Selector.Step.HOME
  selector.show()
 else:
  pause_menu.show()

func close_pause() -> void:
 pause_menu.hide()
 pause_menu.queue_free()
 pause_menu = null

func resume_pause() -> void:
 close_pause()
 hud.show()
 request_control()

func leave_game() -> void:
 close_pause()
 session = Session.new()
 world.update_box(false)
 world.update_urgent_bags([])
 autosave = null
 open_menu()

func request_control() -> void:
 if OS.has_feature("web"):
  JavaScriptBridge.eval("window.mvpLost = false")
 requesting_lock = true
 Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func pause_game() -> void:
 requesting_lock = false
 Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
 set_control(false)

func set_control(enabled: bool) -> void:
 for action in ["move_forward","move_back","move_left","move_right","sprint"]:
  if Input.is_action_pressed(action):
   for binding in InputMap.action_get_events(action):
    var release = binding.duplicate()
    release.pressed = false
    Input.parse_input_event(release)
   Input.action_release(action)
 player.velocity = Vector3.ZERO
 player.visual.motion_speed = 0.0
 session.controlled = enabled
 var viewing := hud.dialog != Dialog.NONE or hud.district_map.visible or hud.phone.visible
 var moving := enabled and not switching and not viewing
 player.set_physics_process(moving)
 player.rig.set_physics_process(not viewing)
 player.rig.arm.process_mode = PROCESS_MODE_DISABLED if viewing else PROCESS_MODE_INHERIT
 player.rig.set_process_unhandled_input(moving)
 if not moving:
  update_prompt()

func start_dialog(id: StringName) -> void:
 if list_save_in_progress:
  return
 if id == &"courier":
  show_courier_offer(Dialog.MAIL_OFFER)
  pause_panel()
  return
 if id == &"bank":
  hud.show_dialog(Dialog.BANK_GREETING)
  pause_panel()
  return
 if not session.can_talk(id):
  return
 if id == &"merchant":
  hud.open_counter(session,autosave is GameAutosave)
 elif session.list_step == Session.ListStep.DELIVER:
  await deliver_list()
  return
 elif session.mis003_unlocked or session.can_approve_list_advance():
  hud.show_dialog(Dialog.LIST_OFFER if session.mis003_unlocked else Dialog.LIST_ADVANCE,session)
  pause_panel()
  return
 elif session.tutorial_complete:
  if session.weekly_delivery:
   session.deliver_weekly()
  else:
   session.offer_weekly()
   hud.show_dialog(Dialog.WEEKLY_OFFER,session)
   pause_panel()
  return
 elif session.deliver():
  hud.show_dialog(Dialog.THANKS)
  set_control(true)
  await autosave.save_result(session)
  world.update_route(session.has_package,session.completed,session.tutorial_complete)
  hud.rewarded(autosave.status)
  return
 set_control(true)

func deliver_list() -> void:
 var store := autosave
 list_save_in_progress = true
 if OS.has_feature("web"):
  # Chrome can end the page while the slot lock is still being acquired.
  JavaScriptBridge.eval("""
   window.mvpListCloseGuard = event => {
    event.preventDefault();
    event.returnValue = true;
   };
   window.addEventListener('beforeunload', window.mvpListCloseGuard);
  """)
 var delivered := session.deliver_list()
 if delivered:
  world.update_route(session.has_package,session.completed,session.tutorial_complete)
  await store.save_result(session)
 if OS.has_feature("web"):
  JavaScriptBridge.eval("""
   window.removeEventListener('beforeunload', window.mvpListCloseGuard);
   delete window.mvpListCloseGuard;
  """)
 list_save_in_progress = false
 if delivered and store == autosave:
  hud.list_result(true)

func show_courier_offer(dialog: Dialog) -> void:
 if dialog == Dialog.MAIL_OFFER:
  session.offer_mail()
 else:
  session.offer_urgent()
 hud.show_dialog(dialog,session)

func accept_offer() -> void:
 if hud.dialog == Dialog.OFFER and session.accept():
  world.update_route(session.has_package,session.completed,session.tutorial_complete)
  hud.collected(session)
  hud.show_dialog(Dialog.NONE)

func deliver_box() -> void:
 if not session.deliver_box():
  return
 hud.show_dialog(Dialog.NONE)
 set_control(session.controlled)
 var store := autosave
 await store.save_result(session)
 if store == autosave:
  hud.rewarded(store.status,true)

func deliver_mail(id: StringName) -> void:
 var reward := session.mail_reward
 if not session.deliver_mail(id):
  return
 update_prompt()
 var store := autosave
 await store.save_result(session)
 if store == autosave:
  hud.rewarded(store.status,false,reward)

func deliver_urgent() -> void:
 var reward := session.urgent_reward
 var experience := session.urgent_xp
 if session.deliver_urgent():
  finish_urgent(true,reward,experience)

func finish_urgent(success: bool, reward: int, experience: int) -> void:
 world.update_urgent_bags([])
 update_prompt()
 var store := autosave
 await store.save_result(session)
 if store == autosave:
  hud.urgent_result(store.status,success,reward,experience)

func finish_weekly(outcome: Session.Outcome, reward: int, experience: int) -> void:
 update_prompt()
 var store := autosave
 await store.save_result(session)
 if store == autosave:
  hud.weekly_result(store.status,outcome,reward,experience)

func open_inventory() -> void:
 var from_shop := hud.dialog == Dialog.SHOP
 hud.show_dialog(Dialog.INVENTORY)
 hud.stock.open_inventory(session,from_shop)
 pause_panel()

func open_phone() -> void:
 mission_from_inventory = false
 hud.phone.open(session,player.visual.display_name,tr(Hud.objective_text(session)))
 pause_game()
 hud.hide_exploration()

func open_phone_inventory() -> void:
 hud.phone.hide()
 hud.show_dialog(Dialog.INVENTORY)
 hud.stock.open_inventory(session,false,true)

func open_inventory_mission() -> void:
 mission_from_inventory = true
 hud.show_dialog(Dialog.NONE)
 hud.phone.objective = tr(Hud.objective_text(session))
 hud.phone.show_page(Hud.Phone.Page.MISSION)

func phone_back() -> void:
 if mission_from_inventory:
  mission_from_inventory = false
  hud.phone.hide()
  hud.show_dialog(Dialog.INVENTORY)
  hud.stock.show()
 elif hud.phone.page == Hud.Phone.Page.HOME:
  close_phone()
 else:
  hud.phone.show_page(Hud.Phone.Page.HOME)

func close_phone() -> void:
 if map_from_phone:
  hud.district_map.hide()
  map_from_phone = false
 if hud.dialog == Dialog.INVENTORY:
  hud.show_dialog(Dialog.NONE)
 hud.phone.hide()
 mission_from_inventory = false
 dialog_escape_ms = Time.get_ticks_msec()
 request_control()

func open_map() -> void:
 map_from_phone = hud.phone.visible
 hud.phone.hide()
 update_navigation(destination())
 hud.district_map.open(navigation,Hud.DESTINATIONS,session.completed,session.market_open)
 pause_game()
 hud.hide_exploration()

func close_map() -> void:
 hud.district_map.hide()
 if map_from_phone:
  map_from_phone = false
  hud.phone.show_page(hud.phone.page)
  return
 dialog_escape_ms = Time.get_ticks_msec()
 request_control()

func update_navigation(target: Brisa.Target) -> void:
 var objective := target.id if target else &""
 var position_on_map := navigation.map_position(player.position,inside,in_shop)
 var heading: float = player.visual.rotation.y+PI if inside and not in_shop else -player.visual.rotation.y
 var changed := (navigation.position != position_on_map or navigation.heading != heading
  or navigation.objective != objective or navigation.stops != session.urgent_pending)
 navigation.objective = objective
 if navigation.stops != session.urgent_pending:
  navigation.stops.assign(session.urgent_pending)
 navigation.position = position_on_map
 navigation.heading = heading
 changed = changed or navigation.last_destination != navigation.active_destination()
 navigation.update_route(player.position,inside,in_shop,session.tutorial_complete,get_world_3d().direct_space_state)
 if not changed:
  return
 if hud.district_map.visible:
  hud.district_map.view.queue_redraw()
 else:
  hud.minimap.queue_redraw()

func pause_panel() -> void:
 # Leave Escape available to the canvas while navigating the panels in Chrome.
 if OS.has_feature("web"):
  pause_game()
 else:
  set_control(session.controlled)

func dialog_back() -> void:
 dialog_escape_ms = Time.get_ticks_msec()
 var stock_open := hud.stock.visible
 var bank_open := hud.bank_open
 var mission_open := hud.mission_dialog
 if stock_open and hud.stock.back():
  return
 if stock_open and hud.stock.from_phone:
  hud.show_dialog(Dialog.NONE)
  hud.phone.objective = tr(Hud.objective_text(session))
  hud.phone.show_page(Hud.Phone.Page.HOME)
  return
 if hud.bank.visible and hud.bank.back():
  return
 if hud.dialog == Dialog.INVENTORY and hud.stock.from_shop:
  hud.show_dialog(Dialog.SHOP)
  hud.stock.return_to_shop()
 else:
  hud.show_dialog(Dialog.OFFER if hud.dialog == Dialog.DETAILS else Dialog.NONE)
 if hud.dialog == Dialog.NONE:
  if (stock_open or bank_open or mission_open) and OS.has_feature("web"):
   request_control()
  else:
   set_control(session.controlled)

func dialog_input(event: InputEvent) -> void:
 if event.is_action_pressed("pause"):
  dialog_back()
  return
 if hud.bank.visible:
  if event is InputEventKey and event.pressed and not event.echo:
   hud.bank.handle(event.physical_keycode)
  return
 if hud.stock.visible:
  if event is InputEventKey and event.pressed and not event.echo:
   if event.physical_keycode == KEY_I and hud.dialog == Dialog.SHOP:
    if hud.stock.action == Hud.StockPanel.Action.NONE:
     open_inventory()
   elif event.physical_keycode in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_ENTER,KEY_DELETE,KEY_SPACE,KEY_TAB]:
    hud.stock.handle(event.physical_keycode)
  return
 if event.is_action_pressed("details") and hud.dialog == Dialog.OFFER:
  hud.show_dialog(Dialog.DETAILS)
 elif hud.dialog in [Dialog.MAIL_OFFER,Dialog.URGENT_OFFER] and event is InputEventKey \
  and event.pressed and not event.echo and event.physical_keycode in [KEY_LEFT,KEY_RIGHT]:
  show_courier_offer(Dialog.MAIL_OFFER if hud.dialog == Dialog.URGENT_OFFER else Dialog.URGENT_OFFER)
 elif hud.dialog == Dialog.MENU and event is InputEventKey and event.pressed and not event.echo \
   and event.physical_keycode in [KEY_UP,KEY_DOWN]:
  var direction := 1 if event.physical_keycode == KEY_DOWN else -1
  hud.counter_index = posmod(hud.counter_index+direction,hud.counter_options.size())
  hud.show_dialog(Dialog.MENU)
 elif event.is_action_pressed("confirm"):
  match hud.dialog:
   Dialog.MENU:
    match hud.counter_options[hud.counter_index]:
     Hud.Counter.PARCEL:
      hud.show_dialog(Dialog.OFFER)
     Hud.Counter.BUY:
      hud.show_dialog(Dialog.SHOP)
      hud.stock.open_shop(session)
      pause_panel()
     Hud.Counter.BOX_OFFER:
      hud.show_dialog(Dialog.BOX_OFFER)
     Hud.Counter.BOX_ROUTE:
      hud.show_dialog(Dialog.NONE)
     Hud.Counter.BOX_DELIVER:
      deliver_box()
   Dialog.OFFER:
    accept_offer()
   Dialog.BOX_OFFER:
    if session.accept_box():
     world.update_box(true)
     hud.show_dialog(Dialog.NONE)
   Dialog.THANKS:
    hud.show_dialog(Dialog.NONE)
   Dialog.BANK_GREETING:
    hud.show_dialog(Dialog.BANK)
    hud.bank.open(session)
   Dialog.LIST_OFFER:
    if session.accept_list():
     dialog_back()
   Dialog.LIST_ADVANCE:
    if session.approve_list_advance():
     dialog_back()
   Dialog.MAIL_OFFER:
    if session.accept_mail():
     dialog_back()
   Dialog.URGENT_OFFER:
    if session.accept_urgent():
     world.update_urgent_bags(session.urgent_pending)
     dialog_back()
   Dialog.WEEKLY_OFFER:
    if session.accept_weekly():
     dialog_back()
 if hud.dialog == Dialog.NONE:
  set_control(session.controlled)

func _notification(what: int) -> void:
 if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not pause_menu:
  pause_game()

func _input(event: InputEvent) -> void:
 if reference.visible:
  if event is InputEventKey:
   get_viewport().set_input_as_handled()
   reference.handle(event)
  return
 if settings.visible:
  get_viewport().set_input_as_handled()
  settings.handle(event)
  return
 if selector:
  return
 if pause_menu:
  get_viewport().set_input_as_handled()
  pause_menu.handle(event)
  return
 if event is InputEventKey and event.pressed and not event.echo and (
   hud.district_map.visible or hud.phone.visible or hud.dialog != Dialog.NONE):
  audio.interface_key(event.keycode)
 if hud.district_map.visible:
  if event is InputEventKey:
   if map_from_phone and event.is_action_pressed("open_phone"):
    close_phone()
   else:
    hud.district_map.handle(event)
   get_viewport().set_input_as_handled()
  return
 if hud.phone.visible:
  if event is InputEventKey and event.pressed:
   if event.is_action_pressed("open_phone"):
    close_phone()
   elif event.is_action_pressed("pause"):
    phone_back()
   elif event.echo or not hud.phone.handle(event.physical_keycode):
    return
   get_viewport().set_input_as_handled()
  return
 if event.is_action_pressed("retry_save") and session.controlled and not switching and not hud.stock.visible and not hud.bank_open and autosave.can_retry(session):
  get_viewport().set_input_as_handled()
  await autosave.retry(session)
  hud.retried(autosave.status)
  return
 var panel_keyboard := (hud.stock.visible or hud.bank_open or hud.mission_dialog) and OS.has_feature("web")
 if hud.stock.visible and hud.stock.from_phone:
  if event.is_action_pressed("open_phone") and hud.stock.action == Hud.StockPanel.Action.NONE:
   close_phone()
  elif event is InputEventKey:
   dialog_input(event)
  else:
   return
  get_viewport().set_input_as_handled()
  return
 if hud.dialog != Dialog.NONE and (session.controlled or panel_keyboard or event.is_action_pressed("pause")):
  if not event.is_action_pressed("toggle_fps"):
   dialog_input(event)
   get_viewport().set_input_as_handled()
  return
 if event.is_action_pressed("interact"):
  if selected and selected == choose_target():
   if selected.id == session.mail_destination:
    deliver_mail(selected.id)
   elif selected.id in session.urgent_pending:
    var picked := session.collect_urgent(selected.id)
    hud.urgent_pickup_notice(picked)
    if picked:
     world.update_urgent_bags(session.urgent_pending)
     update_prompt()
   elif selected.id == &"courier" and session.urgent_total > 0 and session.urgent_pending.is_empty():
    deliver_urgent()
   else:
    match selected.id:
     &"box":
      var picked := session.collect_box()
      hud.box_pickup_notice(session,picked)
      if picked:
       world.update_box(false)
       update_prompt()
     &"box_drop":
      deliver_box()
     &"merchant", &"neighbor", &"bank", &"courier":
      talk_requested.emit(selected.id)
     _:
      if selected.id != &"market" or session.market_open:
       cross_door(selected.id)
   get_viewport().set_input_as_handled()
 elif event is InputEventKey and event.physical_keycode == KEY_I and event.pressed and not event.echo \
   and session.controlled and not switching:
  open_inventory()
  get_viewport().set_input_as_handled()
 elif event.is_action_pressed("open_map") and session.controlled and not switching:
  open_map()
  get_viewport().set_input_as_handled()
 elif event.is_action_pressed("open_phone") and session.controlled and not switching:
  open_phone()
  get_viewport().set_input_as_handled()
 elif event.is_action_pressed("pause"):
  open_pause()
  get_viewport().set_input_as_handled()
 elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not session.controlled:
  request_control()

func update_player_visibility() -> void:
 # A compressed spring arm can put the lens inside the player's shoulders.
 player.visual.visible = player.rig.camera.global_position.distance_to(player.rig.global_position) > .85

func _process(_delta: float) -> void:
 if selector or pause_menu or hud.district_map.visible or hud.phone.visible:
  return
 update_player_visibility()
 if not requesting_lock and not session.controlled:
  return
 var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
 if OS.has_feature("web"):
  if JavaScriptBridge.eval("document.hidden || !document.hasFocus()"):
   pause_game()
   return
  captured = bool(JavaScriptBridge.eval("!!document.pointerLockElement"))
  if JavaScriptBridge.eval("window.mvpLost") or (session.controlled and not captured):
   # Chrome may consume Escape itself and deliver only the pointer unlock.
   if session.controlled and autosave is GameAutosave and Time.get_ticks_msec()-dialog_escape_ms > 300:
    if hud.dialog == Dialog.NONE:
     open_pause()
     return
    dialog_back()
   pause_game()
   return
 if requesting_lock and captured:
  requesting_lock = false
  set_control(true)
 elif session.controlled and not captured:
  pause_game()

func arrive(at: Vector3, yaw: float) -> void:
 player.position = at + Vector3.UP*.03
 player.recovery_point = player.position
 var rig = player.rig
 rig.camera.environment = daylight.indoor if inside else null
 rig.yaw = yaw
 rig.rotation.y = yaw
 rig.pitch = -.25 if inside else -.08
 rig.arm.rotation.x = rig.pitch
 rig.camera.fov = 74 if inside else 61
 rig.home_distance = 2.2 if inside else 3.2
 rig.zoom_limit = 2.8 if inside else 6.0
 rig.desired_distance = rig.home_distance if inside else exterior_zoom
 rig.arm.spring_length = rig.desired_distance
 rig.global_position = player.position + Vector3.UP*1.3
 player.visual.rotation.y = yaw

func choose_target() -> Brisa.Target:
 if not session.controlled or switching or hud.dialog != Dialog.NONE:
  return null
 var camera: Camera3D = player.rig.camera
 var origin: Vector3 = player.position + Vector3.UP*1.48
 var forward: Vector3 = -player.rig.global_basis.z
 var space := get_world_3d().direct_space_state
 var best: Brisa.Target
 var best_alignment := -INF
 var nearest := INF
 for target in world.targets:
  if target.id != session.mail_destination:
   if target.id in [&"merchant",&"neighbor"] and not session.can_talk(target.id):
    continue
   if target.id in [&"olmos_mailbox",&"pond_mailbox"]:
    continue
  if target.id == &"box_drop" and (session.market_open or session.box_step != Session.BoxStep.RETURN):
   continue
  var offset: Vector3 = target.point-origin
  var distance := offset.length()
  if not target.available or not target.mesh.is_visible_in_tree():
   continue
  if distance > (2.1 if target.body else 1.4):
   continue
  if target.id == &"merchant" and player.position.z < Brisa.SHOP.z+2.14:
   continue
  if not camera.is_position_in_frustum(target.point):
   continue
  if not target.body and offset.dot(target.mesh.basis.z) >= 0:
   continue
  var alignment := forward.dot(offset.normalized())
  if alignment < 0:
   continue
  if is_equal_approx(alignment,best_alignment):
   if distance >= nearest:
    continue
  elif alignment < best_alignment:
   continue
  if not clear_path(space,origin,target) or not clear_path(space,camera.global_position,target):
   continue
  best = target
  nearest = distance
  best_alignment = alignment
 return best

func clear_path(space: PhysicsDirectSpaceState3D, origin: Vector3, target: Brisa.Target) -> bool:
 var ray := PhysicsRayQueryParameters3D.create(origin,target.point,1)
 if target.body:
  ray.exclude = [target.body.get_rid()]
 return space.intersect_ray(ray).is_empty()

func destination() -> Brisa.Target:
 var id: StringName
 if session.mail_destination != &"":
  id = (&"leave_market" if in_shop else &"leave_home") if inside else session.mail_destination
 elif session.urgent_total > 0:
  if inside:
   id = &"leave_market" if in_shop else &"leave_home"
  elif session.urgent_pending.is_empty():
   return world.courier
  else:
   var nearest: Brisa.Target
   var distance := INF
   for bag: Brisa.Target in world.urgent_bags:
    if bag.id in session.urgent_pending:
     var next_distance: float = player.position.distance_squared_to(bag.point)
     if next_distance < distance:
      nearest = bag
      distance = next_distance
   return nearest
 elif session.weekly_active:
  var weekly_target := &"neighbor" if session.weekly_delivery else &"market"
  if not session.weekly_delivery and session.weekly_shortfall > 0:
   weekly_target = &"bank"
  if in_shop:
   id = &"merchant" if weekly_target == &"market" else &"leave_market"
  else:
   id = &"leave_home" if inside else weekly_target
 elif session.list_step in [Session.ListStep.BUY,Session.ListStep.DELIVER]:
  var list_target := &"market"
  if session.list_step == Session.ListStep.DELIVER or session.list_help() == Session.ListHelp.NEIGHBOR:
   list_target = &"neighbor"
  elif session.list_help() == Session.ListHelp.BANK:
   list_target = &"bank"
  if in_shop:
   id = &"merchant" if list_target == &"market" else &"leave_market"
  else:
   id = &"leave_home" if inside else list_target
 elif session.box_step in [Session.BoxStep.COLLECT,Session.BoxStep.RETURN]:
  var collecting: bool = session.box_step == Session.BoxStep.COLLECT
  if in_shop:
   id = &"leave_market" if collecting else &"merchant"
  elif inside:
   id = &"leave_home"
  elif collecting:
   id = &"box"
  else:
   id = &"market" if session.market_open else &"box_drop"
 elif session.completed:
  return null
 elif in_shop:
  id = &"leave_market" if session.has_package else &"merchant"
 elif inside:
  id = &"leave_home"
 else:
  id = &"neighbor" if session.has_package else &"market"
 for target in world.targets:
  if target.id == id:
   return target
 return null

func _physics_process(delta: float) -> void:
 if selector or pause_menu:
  return
 if hud.district_map.visible:
  update_navigation(destination())
  return
 if hud.phone.visible:
  hud.storage_warning(autosave,session,get_viewport().get_visible_rect().size.x)
  return
 if autosave is GameAutosave and session.controlled and not hud.stock.visible and not hud.bank_open:
  played_seconds += delta
  autosave.saves.played += int(played_seconds)
  played_seconds = fmod(played_seconds,1.0)
 if session.controlled and not switching and hud.dialog == Dialog.NONE:
  var urgent := session.urgent_total > 0
  var weekly := session.weekly_active
  var penalty := mini(session.xp,Session.Urgent.PENALTY)
  if session.advance_time(delta):
   if urgent:
    finish_urgent(false,0,penalty)
   elif not weekly:
    hud.list_result(false)
 daylight.update_time(session)
 update_prompt()
 var limit: bool = not inside and world.near_limit(player.position.x)
 hud.refresh(session,switching,limit,delta,autosave)
 var target := destination()
 if hud.minimap.visible:
  update_navigation(target)
 if switching or hud.dialog != Dialog.NONE or selected == target:
  target = null
 hud.guide(player.rig.camera,player.position,target,limit)

func update_prompt() -> void:
 var next := choose_target()
 var prompt = $HUD/Prompt
 if selected != next:
  if selected:
   selected.mesh.material_overlay = null
  selected = next
  prompt.visible = selected != null
  if selected:
   selected.mesh.material_overlay = world.glow
 if selected:
  var action: String
  match selected.id:
   &"box": action = tr("[E] Recoger")
   &"box_drop": action = tr("[E] Entregar caja")
   &"neighbor":
    var delivering := (session.has_package or session.list_step == Session.ListStep.DELIVER
     or session.mail_destination == &"neighbor" or session.weekly_delivery)
    action = tr("[E] Entregar") if delivering else tr("[E] Hablar")
   &"olmos_mailbox", &"pond_mailbox": action = tr("[E] Depositar")
   &"bank": action = tr("[E] Entregar") if session.mail_destination == &"bank" else tr("[E] Hablar")
   &"merchant": action = tr("[E] Hablar")
   &"courier": action = tr("[E] Entregar bolsas") if session.urgent_total > 0 and session.urgent_pending.is_empty() else tr("[E] Hablar")
   &"market": action = tr("[E] Entrar") if session.market_open else tr("Cerrado · 08:00–20:00 · Abre a las 08:00")
   _:
    action = tr("[E] Recoger bolsa") if selected.id in session.urgent_pending else (tr("[E] Salir") if inside else tr("[E] Entrar"))
  if prompt.text != action:
   prompt.text = action
   prompt.reset_size()
  var point := selected.point+Vector3.UP*(.52 if selected.body else .6)
  var size := get_viewport().get_visible_rect().size
  var pos: Vector2 = player.rig.camera.unproject_position(point)
  prompt.position = (pos-prompt.size*.5).clamp(Vector2(16,154),size-prompt.size-Vector2(16,100))
  hud.avoid_minimap(prompt)

func cross_door(id: StringName) -> void:
 switching = true
 set_control(session.controlled)
 update_prompt()
 await create_tween().tween_property($HUD/Fade,"color:a",1.0,.16).finished
 if not inside:
  exterior_zoom = player.rig.desired_distance
 inside = not inside
 in_shop = id == &"market"
 session.crossed(id)
 match id:
  &"home": arrive(Brisa.RETURN,PI)
  &"leave_home": arrive(Brisa.STREET_SPAWN,-2.0)
  &"market": arrive(Brisa.SHOP_SPAWN,0)
  &"leave_market": arrive(Brisa.MARKET,-2.0)
 await get_tree().physics_frame
 await get_tree().physics_frame
 await create_tween().tween_property($HUD/Fade,"color:a",0.0,.18).finished
 switching = false
 set_control(session.controlled)
