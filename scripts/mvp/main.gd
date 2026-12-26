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
@onready var player = $Player
@onready var hud: Hud = $HUD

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
  ["confirm",KEY_ENTER],["details",KEY_TAB],["retry_save",KEY_G]]:
  if not InputMap.has_action(binding[0]):
   InputMap.add_action(binding[0])
   var key := InputEventKey.new()
   key.physical_keycode = binding[1]
   InputMap.action_add_event(binding[0],key)

func _ready() -> void:
 talk_requested.connect(start_dialog)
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
 if autosave or legacy_trial:
  if not autosave:
   autosave = Autosave.new(Browser.new($Metrics.qa))
  autosave.start(session)
  world.update_route(session.has_package,session.completed)
  arrive(Brisa.START,0)
  return
 hud.hide()
 player.process_mode = PROCESS_MODE_DISABLED
 migration = Migration.new($Metrics.qa)
 selector = Selector.new()
 add_child(selector)
 selector.chosen.connect(create_game)
 selector.resume.connect(continue_game)
 selector.retry_migration.connect(retry_migration)
 show_entry()

func show_entry(message := "") -> void:
 offer = migration.inspect()
 selector.pending = offer.status == Status.PENDING
 selector.can_migrate = offer.status in [Status.CONFIRM,Status.RECOVERED]
 var latest := Saves.new($Metrics.qa).query()
 selector.can_resume = latest.has("point") and latest.data.model in Cast.IDS and not selector.pending
 free_slot = 0
 for number in Saves.Format.SLOTS:
  if migration.slots.read(number).status == Status.EMPTY:
   free_slot = number
   break
 if latest.status == Status.UNAVAILABLE:
  free_slot = 1 # Session only, still subject to the empty-slot check on retry.
 selector.can_create = free_slot != 0 and not selector.pending
 if message == "":
  if selector.pending:
   message = "Recuperación pendiente de %s en la ranura %d." % [offer.pending.name,offer.pending.slot]
  elif not selector.can_create:
   message = "No hay ranuras libres. Se conservan las partidas existentes."
  elif latest.status == Status.UNAVAILABLE:
   message = "Solo esta sesión. El guardado requiere almacenamiento disponible en Chrome."
  elif offer.status == Status.RECOVERED:
   message = "Se puede recuperar la copia de seguridad de Lu."
 selector.menu(message)

func continue_game() -> void:
 play_saved(0)

func retry_migration() -> void:
 var draft: Dictionary = offer.pending
 await create_game(draft.model,draft.name,true)

func create_game(model: String, protagonist: String, migrate: bool) -> void:
 if migrate:
  var number: int = offer.pending.slot if selector.pending else offer.free[0]
  if await migration.confirm(number,model,protagonist) == Status.VALID:
   play_saved(number)
  else:
   show_entry("No se pudo verificar la recuperación. Se conserva el original.")
  return
 var saves := Saves.new($Metrics.qa)
 var result := await saves.start(Saves.Format.new_game(free_slot,model,protagonist))
 if result in [Status.VALID,Status.UNAVAILABLE,Status.WRITE_FAILED]:
  enter_studio(saves)
 else:
  show_entry("No se pudo crear la partida. Revisa las ranuras disponibles.")

func play_saved(number: int) -> void:
 var saves := Saves.new($Metrics.qa)
 saves.load_point(number)
 if saves.identity.get("model") in Cast.IDS:
  enter_studio(saves)
 else:
  show_entry("No se pudo cargar la partida.")

func enter_studio(saves: Saves) -> void:
 selector.queue_free()
 selector = null
 session = saves.session
 autosave = GameAutosave.new(saves)
 player.visual.free()
 player.visual = Cast.visual(saves.identity.model)
 player.visual.display_name = saves.identity.name
 player.add_child(player.visual)
 player.process_mode = PROCESS_MODE_INHERIT
 world.update_route(session.has_package,session.completed)
 arrive(Brisa.START,0)
 pause_game()
 hud.show()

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
 var moving := enabled and not switching and hud.dialog == Dialog.NONE
 player.set_physics_process(moving)
 player.rig.set_physics_process(hud.dialog == Dialog.NONE)
 player.rig.arm.process_mode = PROCESS_MODE_INHERIT if hud.dialog == Dialog.NONE else PROCESS_MODE_DISABLED
 player.rig.set_process_unhandled_input(moving)
 if not moving:
  update_prompt()

func start_dialog(id: StringName) -> void:
 if not session.can_talk(id):
  return
 if id == &"merchant":
  hud.show_dialog(Dialog.MENU)
 elif session.deliver():
  hud.show_dialog(Dialog.THANKS)
  set_control(true)
  await autosave.save_result(session)
  world.update_route(session.has_package,session.completed)
  hud.rewarded(autosave.status)
  return
 set_control(true)

func accept_offer() -> void:
 if hud.dialog == Dialog.OFFER and session.accept():
  world.update_route(session.has_package,session.completed)
  hud.collected(session)
  hud.show_dialog(Dialog.NONE)

func dialog_input(event: InputEvent) -> void:
 if event.is_action_pressed("pause"):
  hud.show_dialog(Dialog.OFFER if hud.dialog == Dialog.DETAILS else Dialog.NONE)
 elif event.is_action_pressed("details") and hud.dialog == Dialog.OFFER:
  hud.show_dialog(Dialog.DETAILS)
 elif event.is_action_pressed("confirm"):
  match hud.dialog:
   Dialog.MENU:
    hud.show_dialog(Dialog.OFFER)
   Dialog.OFFER:
    accept_offer()
   Dialog.THANKS:
    hud.show_dialog(Dialog.NONE)
 if hud.dialog == Dialog.NONE:
  set_control(true)

func _notification(what: int) -> void:
 if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
  pause_game()

func _input(event: InputEvent) -> void:
 if selector:
  return
 if event.is_action_pressed("retry_save") and session.controlled and not switching and autosave.can_retry(session):
  get_viewport().set_input_as_handled()
  await autosave.retry(session)
  hud.retried(autosave.status)
  return
 if session.controlled and hud.dialog != Dialog.NONE:
  if not event.is_action_pressed("toggle_fps"):
   dialog_input(event)
   get_viewport().set_input_as_handled()
  return
 if event.is_action_pressed("interact"):
  if selected and selected == choose_target():
   if selected.body:
    talk_requested.emit(selected.id)
   else:
    cross_door(selected.id)
   get_viewport().set_input_as_handled()
 elif event.is_action_pressed("pause"):
  pause_game()
  get_viewport().set_input_as_handled()
 elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not session.controlled:
  if OS.has_feature("web"):
   JavaScriptBridge.eval("window.mvpLost = false")
  requesting_lock = true
  Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func update_player_visibility() -> void:
 # A compressed spring arm can put the lens inside the player's shoulders.
 player.visual.visible = player.rig.camera.global_position.distance_to(player.rig.global_position) > .85

func _process(_delta: float) -> void:
 if selector:
  return
 update_player_visibility()
 if not requesting_lock and not session.controlled:
  return
 var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
 if OS.has_feature("web"):
  if JavaScriptBridge.eval("window.mvpLost || document.hidden || !document.hasFocus()"):
   pause_game()
   return
  captured = bool(JavaScriptBridge.eval("!!document.pointerLockElement"))
 if requesting_lock and captured:
  requesting_lock = false
  set_control(true)
 elif session.controlled and not captured:
  pause_game()

func arrive(at: Vector3, yaw: float) -> void:
 player.position = at + Vector3.UP*.03
 player.recovery_point = player.position
 var rig = player.rig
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
  if target.body and not session.can_talk(target.id):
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
 if session.completed:
  return null
 var id: StringName
 if in_shop:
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
 if selector:
  return
 if autosave is GameAutosave and session.controlled:
  played_seconds += delta
  autosave.saves.played += int(played_seconds)
  played_seconds = fmod(played_seconds,1.0)
 update_prompt()
 var limit: bool = not inside and world.near_limit(player.position.x)
 hud.refresh(session,switching,limit,delta,autosave)
 var target := destination()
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
   if selected.body:
    prompt.text = tr("[E] Entregar") if selected.id == &"neighbor" else tr("[E] Hablar")
   else:
    prompt.text = tr("[E] Salir") if inside else tr("[E] Entrar")
   prompt.reset_size()
 if selected:
  var point := selected.point+Vector3.UP*(.52 if selected.body else .6)
  var size := get_viewport().get_visible_rect().size
  var pos: Vector2 = player.rig.camera.unproject_position(point)
  prompt.position = (pos-prompt.size*.5).clamp(Vector2(16,154),size-prompt.size-Vector2(16,100))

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
