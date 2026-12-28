extends Node3D

const District = preload("res://assets/environment/brisa_d5.glb")
const DispatchBag = preload("res://assets/environment/urgent_bag_d5.glb")
const Solid = preload("res://scripts/rivermont_assets.gd")
const Routes = preload("res://scripts/mvp/brisa_routes.gd")
const Urgent = preload("res://scripts/mvp/session/urgent.gd")
const EAST_GATE := Vector3(128.8,0,9)
const SOUTH_GATE := Vector3(94.5,0,19.5)

var tutorial_gates: Array[Node3D] = []

func build(world: Node3D, street: Node, kit: Node) -> void:
 var art := District.instantiate()
 add_child(art)
 var gate := art.get_node("TutorialGate") as MeshInstance3D
 var mailbox := art.get_node("Mailbox") as MeshInstance3D
 var service := art.get_node("ServicePost") as MeshInstance3D
 art.remove_child(gate)
 art.remove_child(mailbox)
 art.remove_child(service)
 # The render surfaces are flush. A single floor supports all of the ground outside interiors.
 Solid.collider(self,Vector3(138,-.2,100),Vector3(300,.4,300))
 add_gate(gate,EAST_GATE,PI/2)
 add_gate(gate,SOUTH_GATE,0)
 gate.free()
 for id in [&"pond_mailbox",&"olmos_mailbox"]:
  var at: Vector3 = Routes.POINTS[id]+Vector3(0,0,-1.15)
  world.add_prop(id,place(mailbox,id,at),Vector3(.65,1.34,.4),1.1)
 mailbox.free()
 var bag := DispatchBag.instantiate()
 var bag_mesh := bag.get_node("UrgentBag") as MeshInstance3D
 for id: StringName in Urgent.POINTS:
  var spot: Vector3 = Routes.POINTS[id]
  var approach := Vector3.RIGHT if id == &"terrace_collection" else Vector3.FORWARD
  var at := spot+approach*1.25
  place(service,StringName("post_"+String(id)),at)
  Solid.collider(self,at+Vector3.UP*.6,Vector3(.68,1.2,.23))
  var mesh := place(bag_mesh,id,spot+approach*.65)
  # Targets and their colliders must share the same world-local coordinates.
  mesh.reparent(world,false)
  world.urgent_bags.append(world.add_prop(id,mesh,Vector3(.48,.51,.33),.4))
 world.update_urgent_bags([])
 bag.free()
 service.free()

 # Existing Brisa facades retain their authored width, depth and storey height.
 for z in [-22,-10,2,14,26]:
  for x in [144,180]:
   housing(world,kit,Vector3(x,0,z),PI/2 if x < 161 else -PI/2)
 for x in [22,34,46,58,70,82]:
  housing(world,kit,Vector3(x,0,64),PI)
  housing(world,kit,Vector3(x,0,182),PI)
 for z in [66,81,120,128]:
  for x in [178,208]:
   housing(world,kit,Vector3(x,0,z),PI/2 if x < 192 else -PI/2)
 for x in [109,121,133,145,157,169]:
  housing(world,kit,Vector3(x,0,95),0)
  housing(world,kit,Vector3(x,0,120),PI)
 for x in [18,30,42,54,66,78]:
  housing(world,kit,Vector3(x,0,136),0)
 for x in [209,221,233,245]:
  housing(world,kit,Vector3(x,0,83),0)

 for row in [
  [-46, -5, 151, 171, 190, 213, 237, 262, 281],
  [42, 4, 17, 47, 67, 83, 169, 205, 244, 270, 281],
  [78, 16, 37, 58, 79, 111, 130, 149, 166, 226, 259, 277],
  [128, 12, 27, 109, 124, 142, 161, 220, 243, 264, 280],
  [194, 11, 34, 59, 84, 108, 132, 166, 189, 213, 254, 276],
  [237, 8, 29, 50, 72, 94, 117, 140, 164, 185, 208, 230, 253, 276],
 ]:
  for i in range(1,row.size()):
   var at := Vector3(row[i],0,row[0]+sin(row[i])*.75)
   world.place(street,"tree",at,row[i]*1.7)
   Solid.collider(self,at+Vector3.UP*2.7,Vector3(.84,5.4,.84))
 for at in [
  Vector3(218,0,13),Vector3(219,0,28),Vector3(245,0,13),Vector3(246,0,30),
  Vector3(253,0,12),Vector3(255,0,30),Vector3(51,0,152),Vector3(78,0,150),
  Vector3(54,0,162),Vector3(74,0,164),Vector3(180,0,101),Vector3(207,0,112),
 ]:
  world.place(kit,"Planter",at)
  Solid.collider(self,at+Vector3.UP*.17,Vector3(1.82,.34,.81))
  world.place(street,"tree",at+Vector3.UP*.32,at.x)
  Solid.collider(self,at+Vector3.UP*2.84,Vector3(.84,5,.84))
 for at in [Vector3(217,0,16),Vector3(251,0,23),Vector3(54,0,156),Vector3(75,0,161)]:
  world.place(street,"bench",at)
  Solid.collider(self,at+Vector3.UP*.51,Vector3(2.06,1.02,.68))
 for at in [
  Vector3(157,0,-45), Vector3(157,0,-19), Vector3(169,0,13),
  Vector3(185,0,38), Vector3(217,0,23), Vector3(245,0,23), Vector3(259,0,52),
  Vector3(-7,0,53.7), Vector3(22,0,53.7), Vector3(52,0,44.4), Vector3(87,0,44),
  Vector3(90.5,0,36), Vector3(90.5,0,76), Vector3(90.5,0,102),
  Vector3(131,0,102), Vector3(170,0,110), Vector3(196,0,101),
  Vector3(227,0,110), Vector3(257,0,102), Vector3(283,0,110),
  Vector3(56,0,143), Vector3(68,0,163), Vector3(39,0,156),
  Vector3(200,0,134), Vector3(232,0,162), Vector3(207,0,171),
  Vector3(233,0,199), Vector3(188,0,215), Vector3(156,0,231), Vector3(148,0,245),
 ]:
  world.add_lamp(street,at)

func housing(world: Node3D, kit: Node, at: Vector3, yaw: float) -> void:
 var facade: MeshInstance3D = world.place(kit,"Block" if int(at.x+at.z)%3 else "House",at,yaw)
 world.light_residence(facade)
 var depth := Vector3(0,0,-3).rotated(Vector3.UP,yaw)
 var shape := Vector3(6.6,9.3,9) if abs(yaw) == PI/2 else Vector3(9,9.3,6.6)
 Solid.collider(self,at+depth+Vector3.UP*4.65,shape)

func place(template: MeshInstance3D, id: StringName, at: Vector3) -> MeshInstance3D:
 var model := MeshInstance3D.new()
 model.name = id
 model.mesh = template.mesh
 model.position = at
 add_child(model)
 return model

func add_gate(template: MeshInstance3D, at: Vector3, yaw: float) -> void:
 var gate := Node3D.new()
 gate.position = at
 gate.rotation.y = yaw
 add_child(gate)
 for offset in [-3.6,-1.2,1.2,3.6]:
  var section := MeshInstance3D.new()
  section.mesh = template.mesh
  section.position.x = offset
  gate.add_child(section)
 Solid.collider(gate,Vector3.UP*.5,Vector3(9.55,1,.31))
 tutorial_gates.append(gate)

func set_open(open: bool) -> void:
 for gate in tutorial_gates:
  gate.visible = not open
  gate.get_child(-1).set_deferred("collision_layer",0 if open else 1)
