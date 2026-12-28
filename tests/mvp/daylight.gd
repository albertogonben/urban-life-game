extends "res://tests/mvp/selector.gd"

const Data = preload("res://tests/mvp/saves.gd")
const Brisa = preload("res://scripts/mvp/brisa.gd")
const Session = Data.Format.Session

func check(ok: bool, message: String) -> void:
 if not ok:
  push_error("FAIL: "+message)
  quit(1)

func run() -> void:
 var saves := Data.service(Data.Store.new())
 await saves.start(Data.Format.new_game(1,"nico","Álex"))
 main = load("res://scenes/mvp/main.tscn").instantiate()
 root.add_child(main)
 main.enter_studio(saves)
 main.set_process(false)
 main.set_control(true)
 var lighting = main.daylight
 var street: Brisa = main.world
 var state := saves.session
 main.inside = false
 main.arrive(Brisa.PLAZA+Vector3(-7,0,1.3),-PI/2)
 state.advance_time(3600.0)
 await physics_frame
 check(state.minutes == Session.MINUTES and lighting.minute == Session.MINUTES
  and not street.lamps[0].visible,"the full tutorial holds the morning light")

 preload("res://tests/mvp/list_mission.gd").after_boxes(state)
 state.inventory.receive("bread",1)
 state.inventory.receive("milk",1)
 state.accept_list()
 check(state.deliver_list(),"tutorial completion")
 var targets := street.targets.size()
 var sun: DirectionalLight3D = lighting.sun
 var sky := lighting.environment.sky.sky_material as ShaderMaterial
 var times := {"dawn":360,"noon":720,"dusk":1080,"night":1380}
 var directions: Array[Vector3] = []
 var twilights: Array[Color] = []
 for phase: String in times:
  state.minutes = times[phase]
  await capture(phase,"daylight")
  directions.append(sun.global_basis.z)
  twilights.append(sky.get_shader_parameter("twilight_color"))
  check(street.targets.size() == targets and main.player.rig.camera.environment == null,"same exterior population and camera")
  for lamp in street.lamps:
   check(lamp.visible == (phase != "noon") and not lamp.shadow_enabled,"automatic street lamps")
 check(not directions[0].is_equal_approx(directions[1]) and not directions[1].is_equal_approx(directions[2])
  and sun.shadow_enabled and not sun.visible,"moving solar shadows and no solar light at night")
 check(twilights[0] != twilights[2],"distinct dawn and dusk")

 var sky_camera := Camera3D.new()
 main.add_child(sky_camera)
 sky_camera.position = Brisa.PLAZA+Vector3.UP*14.0
 sky_camera.make_current()
 for phase: String in ["noon","night"]:
  state.minutes = 12*60 if phase == "noon" else 21*60
  await physics_frame
  await physics_frame
  var light_direction := sun.global_basis.z if phase == "noon" else -sun.global_basis.z
  sky_camera.look_at(sky_camera.position+light_direction)
  await capture("sky-"+phase,"daylight")
 sky_camera.free()
 main.player.rig.camera.make_current()

 state.minutes = 23*60+59
 await physics_frame
 await physics_frame
 var last_seed = street.windows.get_shader_parameter("interval_seed")
 state.advance_time(Session.ACTIVE_SECONDS_PER_MINUTE)
 await physics_frame
 await physics_frame
 check(lighting.minute == 0 and street.windows.get_shader_parameter("interval_seed") == last_seed,
  "window pattern stays stable across midnight")

 main.arrive(Brisa.MARKET+Vector3.FORWARD*.6,0)
 state.minutes = Session.MARKET_CLOSE-1
 await capture("market-open","daylight")
 var glass_open := street.market_glass.emission_energy_multiplier
 state.minutes = Session.MARKET_CLOSE
 await capture("market-closed","daylight")
 check(not state.market_open and street.market_glass.emission_energy_multiplier < glass_open
  and not street.market_windows[0].visible and street.market_front.visible
  and street.market_front.light_energy > 0.0,"showcase dims, frontage stays lit")
 state.minutes = 23*60
 await physics_frame
 await physics_frame
 var saved_seed = street.windows.get_shader_parameter("interval_seed")
 check(await saves.save_mission_result() == Data.Status.VALID,"save the nighttime point")
 main.open_pause()
 main.leave_game()
 check(lighting.minute == Session.MINUTES,"returning to the menu restores morning")
 check(saves.load_point(1,"auto") == Data.Status.VALID,"load the nighttime point")
 main.enter_studio(saves)
 check(lighting.minute == 23*60 and street.lamps[0].visible
  and street.windows.get_shader_parameter("interval_seed") == saved_seed
  and main.player.rig.camera.environment == lighting.indoor,"saved night applied before the first frame")
 main.free()
 print("daylight complete")
 quit()
