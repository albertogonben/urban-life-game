extends "res://scripts/main.gd"

func _ready() -> void:
 super()
 if "--movie" in OS.get_cmdline_user_args():
  movie()
 else:
  capture()

func capture():
 var p = $Player
 var tag = "docs/art/validation/poc-v0.0.3/native"
 for i in 45:
  await get_tree().process_frame
 var cam = Camera3D.new()
 add_child(cam)
 cam.fov = 35
 for a in [["initial"],["front",0,3.35,.93],["back",180,3.35,.93],["market",-8,6,1.65,Vector3(-.6,0,1.12)],["vegetation",22,6,1.6,Vector3(-3,0,4)],["shops",165,8,2,Vector3(-6,0,15)],["panorama",65,15,2]]:
  if a[0]=="panorama":
   cam.fov = 70
  if a.size()>1:
   cam.make_current()
   p.position = a[4] if a.size()>4 else Vector3(-3,-.06,9)
   p.visual.rotation.y = PI
   var target=p.position+Vector3.UP*a[3]
   cam.position=target+Vector3(0,10 if a[0]=="panorama" else .06,a[2]).rotated(Vector3.UP,deg_to_rad(a[1]))
   cam.look_at(target)
  for i in 5:
   await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://")+tag+"-"+a[0]+".png")
 get_tree().quit()



func movie():
 var p=$Player
 p.input_override=true
 p.rig.yaw=-PI/2
 for i in 300:
  if i==30: p.test_direction=Vector2.UP
  if i==86: p.test_running=true
  if i==122: p.test_running=false
  if i==143: p.test_direction=Vector2.ZERO
  if i>=145 and i<200: p.rig.yaw+=PI/55
  if i==202: p.test_direction=Vector2.UP
  if i==226: p.test_direction=Vector2.LEFT
  if i==250: p.test_direction=Vector2.UP
  if i==280: p.test_direction=Vector2.ZERO
  await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://")+"builds/poc-v0.0.3/movie/%03d.jpg"%i,.91)
 get_tree().quit()
