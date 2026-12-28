extends WorldEnvironment

const Session = preload("res://scripts/mvp/session/session.gd")
const Brisa = preload("res://scripts/mvp/brisa.gd")

@onready var sun: DirectionalLight3D = $"../Sun"
@onready var world: Brisa = $"../BarrioBrisa"
var indoor: Environment
var minute := -1
var date := ""

func _ready() -> void:
 indoor = environment.duplicate()
 indoor.background_mode = Environment.BG_COLOR
 indoor.fog_enabled = false
 environment = environment.duplicate(true)

func update_time(session: Session) -> void:
 var next_minute := session.minutes if session.tutorial_complete else Session.MINUTES
 if minute == next_minute and date == session.date:
  return
 minute = next_minute
 date = session.date

 var angle := TAU*(minute/1440.0-.25)
 var height := sin(angle)
 var altitude := asin(.92*height)
 var direction := Vector3(cos(angle)*cos(altitude),sin(altitude),sin(angle)*cos(altitude))
 var daylight := smoothstep(-.16,.27,height)
 var twilight := 1.0-smoothstep(.02,.39,absf(height))
 var morning := minute < 720
 var warm := Color("#ffccab") if morning else Color("#ff8961")

 sun.look_at_from_position(Vector3.ZERO,-direction)
 sun.light_color = Color("#ffe4c7").lerp(warm,twilight)
 sun.light_energy = .66*smoothstep(-.02,.52,height)
 sun.visible = sun.light_energy > .001
 var ambient := Color("#a6bde9").lerp(Color("#eaf2ff"),daylight)
 environment.ambient_light_color = ambient.lerp(Color("#dfdbff") if morning else Color("#ffc6ab"),.25*twilight)
 environment.ambient_light_energy = lerpf(.44,.49,daylight)
 environment.fog_light_color = Color("#2d395b").lerp(warm,.27*twilight).lerp(Color("#aecff0"),daylight)

 var sky := environment.sky.sky_material as ShaderMaterial
 sky.set_shader_parameter("daylight",daylight)
 sky.set_shader_parameter("twilight",twilight)
 sky.set_shader_parameter("twilight_color",warm)
 sky.set_shader_parameter("sun_direction",direction)

 var lamps := 1.0-smoothstep(-.19,.10,height)
 @warning_ignore("integer_division")
 var window_band := (minute+60)/180
 world.light_street(lamps,_window_seed(date,window_band),minute >= Session.MARKET_OPEN and minute < Session.MARKET_CLOSE)

func _window_seed(day: String, band: int) -> float:
 # Stable across loads. Change the window pattern every three hours, offset from midnight.
 var calendar_day := floori(Time.get_unix_time_from_datetime_string(day)/86400.0)
 return float(posmod((calendar_day*8+band)*37,997))
