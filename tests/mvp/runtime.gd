extends SceneTree

func _initialize() -> void:
 run.call_deferred()

func check(ok: bool, message: String) -> void:
 if not ok:
  push_error(message)
  quit(1)

func run() -> void:
 var main = load("res://scenes/mvp/main.tscn").instantiate()
 root.add_child(main)
 var session = main.session
 var player = main.player
 check(get_nodes_in_group("player").size() == 1 and not session.controlled, "startup")
 check(player.visual.character_id == &"lu_arantes" and player.visual.skeleton != null, "Lu")
 main.set_process(false) # No pointer lock on the headless display.
 main.set_control(true)
 player.input_override = true
 player.test_direction = Vector2.UP
 var start: Vector3 = player.position
 for i in 30:
  await physics_frame
 check(player.position.distance_to(start) > 0.4 and player.is_on_floor(), "walk")
 player.test_running = true
 for i in 20:
  await physics_frame
 check(player.velocity.length() > 4, "run")
 main.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
 main.pause_game()
 var stopped: Vector3 = player.position
 for i in 20:
  await physics_frame
 check(player.position == stopped and player.velocity == Vector3.ZERO, "pause")
 check(session == main.session and session.time_label() == "10:00", "session")
 print("MVP OK")
 quit()
