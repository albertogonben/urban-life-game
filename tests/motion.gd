extends SceneTree

func _initialize():
 call_deferred("run")

func run():
 var street = load("res://scenes/main/main.tscn").instantiate()
 root.add_child(street)
 var p = street.get_node("Player")
 p.input_override = true
 for test in [[Vector3(0,.1,2),Vector2.UP,0.3],[Vector3(1,.1,10),Vector2.UP,8.06],[Vector3(6,.1,4),Vector2.DOWN,8.7]]:
  p.position = test[0]
  p.velocity = Vector3.ZERO
  p.rig.yaw = 0
  p.rig.rotation.y = 0
  p.test_direction = test[1]
  for i in 180:
   await physics_frame
  print("Position ",p.position," floor ",p.is_on_floor()," arm ",p.rig.arm.get_hit_length())
  if not p.is_on_floor() or abs(p.position.z-test[2])>.25:
   quit(1)
   return

 p.position=Vector3(6,-.058,7)
 p.velocity=Vector3.ZERO
 p.test_direction=Vector2.UP
 var air=0
 for i in 115:
  await physics_frame
  if not p.is_on_floor(): air+=1
 verify("curb up",p.position.z<5 and abs(p.position.y)<.01 and air<5,[p.position,air])
 p.position=Vector3(-6,0,3)
 p.velocity=Vector3.ZERO
 for axis in [Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN,Vector2.UP,Vector2(1,1).normalized()]:
  p.test_direction=axis
  for i in 28: await physics_frame
  var v=Vector2(p.velocity.x,p.velocity.z)
  verify("axis",v.distance_to(axis*1.6)<.01,[axis,v])
 p.test_direction=Vector2.RIGHT
 p.test_running=true
 for i in 24: await physics_frame
 verify("run",abs(p.velocity.x-4.5)<.01 and p.visual.animation_state()=="run",p.velocity)
 p.test_running=false
 for i in 18: await physics_frame
 verify("walk",p.visual.animation_state()=="walk",p.velocity)
 p.test_direction=Vector2.ZERO
 for i in 10: await physics_frame
 verify("stop",p.visual.animation_state()=="idle",p.velocity)
 p.rig.yaw=-PI/2
 p.test_direction=Vector2.UP
 for i in 32: await physics_frame
 verify("orbit",p.velocity.x>1.59,p.velocity)
 for i in 3:
  p.test_direction=-p.test_direction
  var peak=0.0
  for j in 20:
   var before=p.visual.rotation.y
   await physics_frame
   peak=max(peak,abs(angle_difference(before,p.visual.rotation.y)))
  verify("reverse",peak<.31 and abs(p.velocity.x)>1.59,peak)
 p.rig.yaw=0
 p.rig.rotation.y=0
 p.velocity=Vector3.ZERO
 p.position=Vector3(-7.5,.001,.32)
 p.test_direction=Vector2(1,-1).normalized()
 for i in 60: await physics_frame
 verify("wall slide",p.position.x>-6.7 and p.position.z>.28,p.position)
 p.test_direction=Vector2.UP
 for i in 24: await physics_frame
 verify("wall idle",p.visual.animation_state()=="idle",p.visual.motion_speed)
 print("Failures ",failures)
 quit(1 if failures else 0)

var failures=0
func verify(label,ok,value):
 print("PASS " if ok else "FAIL ",label," ",value)
 if not ok: failures+=1
