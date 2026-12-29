extends Node

const Session = preload("res://scripts/mvp/session/session.gd")
const Brisa = preload("res://scripts/mvp/brisa.gd")
const TRACKS := {
 "menu":preload("res://assets/audio/mvp/menu.ogg"),
 "explore":preload("res://assets/audio/mvp/explore.ogg"),
 "delivery":preload("res://assets/audio/mvp/delivery.ogg"),
 "collection":preload("res://assets/audio/mvp/collection.ogg"),
 "shopping":preload("res://assets/audio/mvp/shopping.ogg"),
}
const BEDS := {
 "studio":preload("res://assets/audio/mvp/studio.ogg"),
 "market":preload("res://assets/audio/mvp/market.ogg"),
 "street":preload("res://assets/audio/mvp/street.ogg"),
 "night":preload("res://assets/audio/mvp/night.ogg"),
 "birds":preload("res://assets/audio/mvp/birds.ogg"),
 "crickets":preload("res://assets/audio/mvp/crickets.ogg"),
 "docks":preload("res://assets/audio/mvp/docks.ogg"),
}
const EFFECTS := {
 "walk":preload("res://assets/audio/mvp/walk.ogg"),
 "run":preload("res://assets/audio/mvp/run.ogg"),
 "navigate":preload("res://assets/audio/mvp/navigate.ogg"),
 "confirm":preload("res://assets/audio/mvp/confirm.ogg"),
 "back":preload("res://assets/audio/mvp/back.ogg"),
 "info":preload("res://assets/audio/mvp/info.ogg"),
 "warning":preload("res://assets/audio/mvp/warning.ogg"),
 "success":preload("res://assets/audio/mvp/success.ogg"),
 "failure":preload("res://assets/audio/mvp/failure.ogg"),
 "tutorial":preload("res://assets/audio/mvp/tutorial.ogg"),
 "critical":preload("res://assets/audio/mvp/critical.ogg"),
}

var counts := {}
var volume := 80
var music: AudioStreamPlayer
var track := ""
var quiet := 6.0
var beds := {}
var fountain := AudioStreamPlayer3D.new()
var steps: AudioStreamPlayer
var stride := 0.0
var alternate := false
var ui: AudioStreamPlayer
var notice: AudioStreamPlayer
var queued: Array[String] = []

func _ready() -> void:
 adjust(0)
 music = channel()
 music.finished.connect(end_exploration)
 steps = channel()
 ui = channel()
 notice = channel()
 notice.finished.connect(next_notice)
 for id in BEDS:
  var bed := channel()
  bed.stream = BEDS[id]
  beds[id] = bed
 fountain.stream = preload("res://assets/audio/mvp/fountain.ogg")
 fountain.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
 fountain.position = Brisa.FOUNTAIN + Vector3.UP
 # Keep the direction apparent over the centered street bed in the orbit camera.
 fountain.panning_strength = 2.6
 fountain.unit_size = 3.5
 fountain.max_distance = 30
 fountain.max_db = -6
 fountain.volume_linear = 0
 add_child(fountain)

# Web uses the same stream mixer as native, including Master and spatial panning.
func channel() -> AudioStreamPlayer:
 var output := AudioStreamPlayer.new()
 output.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
 output.volume_linear = 0
 add_child(output)
 return output

func adjust(change: int) -> String:
 volume = clampi(volume+change,0,100)
 if volume == 0:
  clear_notices()
 AudioServer.set_bus_volume_linear(0,volume/100.0)
 AudioServer.set_bus_mute(0,volume == 0)
 return "Izq. / Der.    Volumen general   %d %%" % volume

func interface_key(key: Key) -> void:
 var cue := ""
 match key:
  KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_TAB,KEY_PAGEUP,KEY_PAGEDOWN:
   cue = "navigate"
  KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_DELETE:
   cue = "confirm"
  KEY_ESCAPE:
   cue = "back"
 if cue != "":
  play_effect(ui,cue,.25)

func play_effect(output: AudioStreamPlayer, cue: String, gain: float) -> void:
 output.stream = EFFECTS[cue]
 output.volume_linear = gain
 output.play()
 counts[cue] = counts.get(cue,0)+1

func clear_notices() -> void:
 queued.clear()
 notice.stop()

func notify(cue: String) -> void:
 # A failed save can coincide with a result. Let both finish, without replay on refresh.
 if volume == 0:
  return
 queued.append(cue)
 if not notice.playing:
  next_notice()

func next_notice() -> void:
 if not queued.is_empty():
  var cue := queued.pop_front() as String
  play_effect(notice,cue,.34 if cue == "info" else .48)

func end_exploration() -> void:
 track = ""
 quiet = 45.0

func update_music(delta: float, session: Session, menu: bool, outside: bool) -> void:
 var wanted := ""
 if menu:
  wanted = "menu"
 elif session.has_package or session.mail_destination != &"":
  wanted = "delivery"
 elif session.urgent_total > 0 or session.box_step in [Session.BoxStep.COLLECT,Session.BoxStep.RETURN]:
  wanted = "collection"
 elif session.weekly_active or session.list_step in [Session.ListStep.BUY,Session.ListStep.DELIVER]:
  wanted = "shopping"
 elif outside:
  if session.controlled:
   quiet -= delta
  if quiet <= 0:
   wanted = "explore"
 if wanted in ["delivery","collection","shopping"]:
  quiet = 12.0
 if track != wanted:
  if track != "":
   music.volume_linear = move_toward(music.volume_linear,0,delta*1.25)
   if music.volume_linear > .001:
    return
   music.stop()
   if track == "explore":
    quiet = 45.0
  track = wanted
  if track != "":
   music.stream = TRACKS[track]
   music.play()
 if track != "":
  var gain := .56 if menu else .30
  music.volume_linear = move_toward(music.volume_linear,gain,delta*1.5)

func ambience(delta: float, menu: bool, inside: bool, shop: bool, position: Vector3, minute: int) -> void:
 var levels := {}
 if not menu:
  if inside:
   levels = {"market":.15} if shop else {"studio":.11}
  else:
   var night := minute < 360 or minute >= 1080
   var east := position.x >= Brisa.CORE.end.x
   var south := position.z >= Brisa.CORE.end.y
   var garden := east and not south
   levels["night" if night else "street"] = .07 if garden else (.12 if night else .20)
   if garden:
    levels["crickets" if night else "birds"] = .13 if night else .32
   elif south and east:
    levels.docks = .32
   elif south:
    levels["crickets" if night else "birds"] = .055 if night else .11
 for id in beds:
  var bed: AudioStreamPlayer = beds[id]
  var gain: float = levels.get(id,0.0)
  if gain > 0 and not bed.playing:
   bed.play()
  if bed.playing:
   bed.volume_linear = move_toward(bed.volume_linear,gain,delta*.26)
   if gain == 0 and bed.volume_linear < .001:
    bed.stop()
 var near := not menu and not inside and position.distance_to(Brisa.FOUNTAIN) < 34
 if near and not fountain.playing:
  fountain.play()
 if fountain.playing:
  fountain.volume_linear = move_toward(fountain.volume_linear,.62 if near else 0.0,delta)
  if not near and fountain.volume_linear < .001:
   fountain.stop()

func footsteps(delta: float, speed: float) -> void:
 if speed < .12:
  if steps.playing:
   steps.stop()
  stride = 0
  return
 var running := speed > 2.4
 stride -= speed*delta
 if stride <= 0:
  stride += 1.35 if running else .78
  alternate = not alternate
  steps.pitch_scale = 1.04 if alternate else .96
  play_effect(steps,"run" if running else "walk",.34 if running else .27)

func snapshot() -> Dictionary:
 var active := {}
 for id in beds:
  if beds[id].playing:
   active[id] = beds[id].volume_linear
 return {"volume":volume,"track":track if music.playing else "","beds":active,
  "water":fountain.playing,"steps":steps.playing,"counts":counts}

func _physics_process(delta: float) -> void:
 var main = get_parent()
 var menu: bool = main.selector != null
 var player = main.player
 update_music(delta,main.session,menu,not main.inside)
 ambience(delta,menu,main.inside,main.in_shop,player.position,main.daylight.minute)
 footsteps(delta,player.visual.motion_speed if player.is_physics_processing() and player.is_on_floor() else 0.0)
