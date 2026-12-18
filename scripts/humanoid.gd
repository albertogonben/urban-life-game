extends Node3D
## Original articulated low-poly human, local forward is -Z.
@export var shirt_color := Color("287e88")
var phase := 0.0
var motion_speed := 0.0
var limbs: Array[Node3D] = []
var torso: Node3D

func _ready() -> void:
 var skin := Color("dca47b")
 var pants := Color("283d50")
 torso = Node3D.new()
 add_child(torso)
 UrbanGeometry.box(torso, Vector3(0,1.22,0), Vector3(0.53,0.57,0.3), shirt_color)
 UrbanGeometry.box(torso, Vector3(0,0.93,0), Vector3(0.43,0.16,0.29), pants)
 UrbanGeometry.cylinder(torso, Vector3(0,1.55,0),0.09,0.14,skin)
 UrbanGeometry.box(torso, Vector3(0,1.76,-0.01), Vector3(0.32,0.38,0.3), skin)
 UrbanGeometry.box(torso, Vector3(0,1.95,0.01), Vector3(0.34,0.12,0.32), Color("3b302f"))
 UrbanGeometry.box(torso, Vector3(0,1.84,0.13), Vector3(0.34,0.24,0.08), Color("3b302f"))
 for x in [-0.08,0.08]:
  UrbanGeometry.box(torso, Vector3(x,1.79,-0.165),Vector3(0.035,0.035,0.014),Color("273943"))
 for x in [-0.34,0.34]:
  var arm := Node3D.new()
  arm.position = Vector3(x,1.45,0)
  torso.add_child(arm)
  UrbanGeometry.box(arm,Vector3(0,-0.15,0),Vector3(0.16,0.32,0.22),shirt_color)
  UrbanGeometry.box(arm,Vector3(0,-0.42,0),Vector3(0.13,0.3,0.16),skin)
  limbs.append(arm)
 for x in [-0.13,0.13]:
  var leg := Node3D.new()
  leg.position = Vector3(x,0.92,0)
  add_child(leg)
  UrbanGeometry.box(leg,Vector3(0,-0.37,0),Vector3(0.19,0.72,0.23),pants)
  UrbanGeometry.box(leg,Vector3(0,-0.82,-0.07),Vector3(0.22,0.17,0.36),Color("f1e4ce"))
  limbs.append(leg)

func _process(delta: float) -> void:
 var walking := motion_speed > 0.15
 phase += delta * (motion_speed * 2.2 if walking else 1.7)
 var swing := sin(phase) * minf(motion_speed * 0.11,0.78) if walking else sin(phase) * 0.025
 limbs[0].rotation.x = swing
 limbs[1].rotation.x = -swing
 limbs[2].rotation.x = -swing
 limbs[3].rotation.x = swing
 torso.position.y = absf(cos(phase)) * 0.045 if walking else sin(phase) * 0.012
 torso.rotation.x = -0.07 if motion_speed > 5.0 else 0.0

func animation_state() -> String:
 return "run" if motion_speed > 5.0 else ("walk" if motion_speed > 0.15 else "idle")
