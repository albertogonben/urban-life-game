extends Node3D

const Street = preload("res://assets/environment/street.glb")
const Kit = preload("res://assets/environment/brisa_d1.glb")
const Solid = preload("res://scripts/rivermont_assets.gd")
const Extension = preload("res://scripts/mvp/brisa_extension.gd")
const Signs = preload("res://assets/environment/brisa_signs.glb")
# Nested samples keep smaller layouts intact. X, Z and heading in degrees.
const RESIDENTS := [
 Vector3(108.5,10.5,-170), Vector3(113.8,11,125), Vector3(73,3.8,165),
 Vector3(216,17,85), Vector3(217.4,17.4,-105), Vector3(247,21.8,115),
 Vector3(61,154,70), Vector3(62.5,154.5,-115), Vector3(69,162,105),
 Vector3(235,163,15),
 # 15: NW 4, NE 4, SW 5, SE 2.
 Vector3(115,10.2,-55), Vector3(248,21.3,-60), Vector3(59,142,-25),
 Vector3(70.2,161.6,-70), Vector3(202,132.5,-20),
 # 20
 Vector3(70,3.6,155), Vector3(187,38.5,100), Vector3(250,22,-100),
 Vector3(56,157,150), Vector3(236.2,164,-115),
]
const SHIRTS := [Color("#da784c"),Color("#41848c"),Color("#ae6485"),Color("#5764a3"),Color("#dbab47")]
var residents: Array[StaticBody3D] = []

const DISTRICT := Rect2(-12,-50,300,300)
const CORE := Rect2(DISTRICT.position,Vector2(150,150))
const HOME := Vector3(13.5,0,.2)
const STREET_SPAWN := Vector3(13.5,0,2.5)
const MARKET := Vector3(58.5,0,2.5)
const PLAZA := Vector3(108,0,9)
const FOUNTAIN := PLAZA + Vector3.RIGHT*3
const ROOM := Vector3(0,-20,0)
const START := ROOM + Vector3(0,0,3.55)
const RETURN := ROOM + Vector3(0,0,2.3)
const Shop = preload("res://assets/environment/market_d1.glb")
const Loading = preload("res://assets/environment/loading_d3.glb")
const Merchant = preload("res://assets/characters/d1/merchant.glb")
const Neighbor = preload("res://assets/characters/d1/neighbor.glb")
const Courier = preload("res://assets/characters/d5/courier.glb")
const Bank = preload("res://assets/environment/bank_d4.glb")
const Clerk = preload("res://assets/characters/d4/bank_clerk.glb")
const WindowLights = preload("res://scripts/mvp/window_lights.gdshader")
const SHOP := Vector3(20,-20,0)
const SHOP_SPAWN := SHOP + Vector3(0,0,4.25)
const MERCHANT := SHOP + Vector3(.55,0,1.02)
const NEIGHBOR := PLAZA + Vector3(.4,0,-.85)
const BOX := Vector3(86,0,11.55)
const RETURNS := Vector3(60.35,0,1.08)
const BANK := Vector3(76.5,0,0)
const CLERK := BANK + Vector3(.56,0,.91)

class Target:
 var id: StringName
 var mesh: MeshInstance3D
 var point: Vector3
 var body: StaticBody3D
 var available := true

 func _init(key: StringName, visual: MeshInstance3D, anchor: Vector3, npc: StaticBody3D = null):
  id = key
  mesh = visual
  point = anchor
  body = npc

var targets: Array[Target] = []
var glow := StandardMaterial3D.new()
const WEST := 11.0
const MARKET_END := 68.0
const PLAZA_END := 114.0
var west_limit: StaticBody3D
var east_limit: StaticBody3D
var carton: Target
var urgent_bags: Array[Target] = []
var courier: Target
var extension := Extension.new()
var lamps: Array[OmniLight3D] = []
var lamp_glass: StandardMaterial3D
var windows := ShaderMaterial.new()
var market_glass: StandardMaterial3D
var market_front: OmniLight3D
var market_windows: Array[OmniLight3D] = []

# Only the player sees these temporary limits. The camera still sweeps layer 1.
func route_limit(x: float) -> StaticBody3D:
 var body := StaticBody3D.new()
 body.position = Vector3(x,1,9)
 body.collision_layer = 4
 body.collision_mask = 0
 var collider := CollisionShape3D.new()
 var box := BoxShape3D.new()
 box.size = Vector3(.1,2,18)
 collider.shape = box
 body.add_child(collider)
 add_child(body)
 return body

func update_route(package: bool, completed: bool, tutorial_complete: bool) -> void:
 east_limit.position.x = PLAZA_END if package else MARKET_END
 for limit in [west_limit,east_limit]:
  limit.collision_layer = 0 if completed else 4
 extension.set_open(tutorial_complete)
 courier.body.visible = tutorial_complete
 courier.body.set_deferred("collision_layer",1 if tutorial_complete else 0)

func near_limit(x: float) -> bool:
 return west_limit.collision_layer != 0 and (x < WEST+1 or x > east_limit.position.x-1)

func place(source: Node, part: String, at: Vector3, yaw := 0.0) -> MeshInstance3D:
 var mesh = source.get_node(part).duplicate()
 mesh.position = at
 mesh.rotation.y = yaw
 add_child(mesh)
 return mesh

func build_signs() -> void:
 var kit := Signs.instantiate()
 # Mount the signs on existing lamps, above the pedestrian clearance.
 for mount in [
  ["Mercado",Vector3(21,3.04,13),-PI/2],
  ["CruceCentral",Vector3(101.5,3.04,14),-PI/2],
  ["CruceOlmos",Vector3(185,3.04,38),-PI/2],
  ["CruceSur",Vector3(90.5,3.04,102),PI],
  ["CruceTerrazas",Vector3(56,3.04,143),PI/2],
  ["CruceMuelles",Vector3(200,3.04,134),PI],
  ["NombrePaseo",Vector3(21,3.74,13),-PI/2],
  ["NombreOlmos",Vector3(185,3.74,38),-PI/2],
  ["NombreTerrazas",Vector3(56,3.74,143),PI/2],
  ["NombreMuelles",Vector3(200,3.74,134),PI],
 ]:
  var at: Vector3 = mount[1]
  var yaw: float = mount[2]
  var sign := place(kit,mount[0],at+Vector3.BACK.rotated(Vector3.UP,yaw)*.16,yaw)
  var bounds := sign.get_aabb()
  Solid.collider(sign,bounds.get_center(),bounds.size)
 kit.free()

func _ready() -> void:
 west_limit = route_limit(WEST)
 east_limit = route_limit(MARKET_END)
 var street = Street.instantiate()
 var kit = Kit.instantiate()
 windows.shader = WindowLights
 glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 glow.albedo_color = Color(1,.7,.15,.4)
 glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 add_door(&"leave_home",place(kit,"Door",ROOM+Vector3(0,0,.05)))
 add_door(&"home",place(kit,"Door",HOME))
 build_shop()
 add_npc(&"neighbor",Neighbor,NEIGHBOR,-PI/2,.39,.01)
 place(kit,"Room",ROOM)
 place(kit,"Furniture",ROOM)
 for y in [-.1,3.3]:
  Solid.collider(self,ROOM+Vector3(0,y,3),Vector3(6,.2,6))
 for side in [-1,1]:
  Solid.collider(self,ROOM+Vector3(side*3.06,1.6,3),Vector3(.2,3.2,6))
  Solid.collider(self,ROOM+Vector3(0,1.6,3+side*3.06),Vector3(6,3.2,.2))
 Solid.collider(self,ROOM+Vector3(-2.2,.4,1.62),Vector3(1.36,.8,2.18))
 Solid.collider(self,ROOM+Vector3(2.32,.41,1.5),Vector3(1,.82,1.75))
 Solid.collider(self,ROOM+Vector3(1.47,.52,1.6),Vector3(.54,1.04,.54))
 Solid.collider(self,ROOM+Vector3(-2.46,.58,4.82),Vector3(.98,1.16,1.65))

 for i in 14:
  var x := 9.0*i+4.5
  place(kit,"Paving",Vector3(x-4.5,0,0))
  facade(street,kit,x,0,0,i)
  if x != Extension.SOUTH_GATE.x:
   facade(street,kit,x,18,PI,i+2)
 for z in [4.5,13.5]:
  facade(street,kit,0,z,PI/2,0)
  facade(street,kit,126,z+signf(z-9)*2.6,-PI/2,3)
 build_bank()
 for sign_name in ["Address","MarketSign"]:
  var anchor := HOME if sign_name == "Address" else MARKET
  var sign_at := Vector3(anchor.x+(1.6 if sign_name == "Address" else 3.9),0,1.1)
  place(kit,sign_name,sign_at,PI/2)
  Solid.collider(self,sign_at+Vector3.UP*3.2,Vector3(.14,.84,1.94))
 for z in [4,14]:
  for x in [104,116]:
   var bed := Vector3(x,0,z)
   place(kit,"Planter",bed)
   Solid.collider(self,bed+Vector3.UP*.17,Vector3(1.82,.34,.81))
   for j in 6:
    var flowers = place(street,"flowers",bed+Vector3(-.7+j*.28,.33,.06*(-1 if j%2 else 1)),j)
    var petals = flowers.get_active_material(0)
    petals.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
    petals.cull_mode = BaseMaterial3D.CULL_DISABLED
   place(street,"tree",bed+Vector3.UP*.32,x)
   Solid.collider(self,bed+Vector3.UP*2.84,Vector3(.84,5,.84))
  for x in [101.5,118.5]:
   add_lamp(street,Vector3(x,0,z))
  place(street,"bench",Vector3(111,0,z),PI if z<9 else 0.0)
  Solid.collider(self,Vector3(111,.51,z),Vector3(2.06,1.02,.68))
 for i in 10:
  for z in [5,13]:
   var x := 6.0+9*i+(3 if z>9 else 0)
   var at := Vector3(x,0,z)
   var tree = place(street,"tree",at,i*1.7)
   for surface in tree.mesh.get_surface_count():
    var material = tree.get_active_material(surface)
    if "Leaves" in material.resource_name:
     material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
     material.alpha_scissor_threshold = .48
     material.cull_mode = BaseMaterial3D.CULL_DISABLED
     material.backlight_enabled = true
   Solid.collider(self,at+Vector3.UP*2.7,Vector3(.84,5.4,.84))
   if i%2 == 0:
    place(street,"bench",at+Vector3(2,0,0),PI if z<9 else 0.0)
    Solid.collider(self,at+Vector3(2,.51,0),Vector3(2.06,1.02,.68))
   else:
    add_lamp(street,at+Vector3(3,0,0))
 build_signs()
 var center := FOUNTAIN
 place(kit,"Fountain",center)
 var basin := StaticBody3D.new()
 var shape := CylinderShape3D.new()
 shape.radius = 2
 shape.height = .68
 var rim := CollisionShape3D.new()
 rim.shape = shape
 basin.position = center+Vector3.UP*.34
 basin.add_child(rim)
 add_child(basin)
 Solid.collider(self,center+Vector3.UP*2.24,Vector3(1.6,3.12,1.6))
 var loading := Loading.instantiate()
 var sign_at := BOX + Vector3.BACK*1.04
 place(loading,"LoadingSign",sign_at,PI)
 Solid.collider(self,sign_at+Vector3.UP*.62,Vector3(1.34,1.24,.15))
 carton = add_prop(&"box",place(loading,"EmptyCarton",BOX,PI),Vector3(.63,.48,.66),.42)
 courier = add_npc(&"courier",Courier,BOX+Vector3.RIGHT*1.1,PI,.39,.003)
 courier.body.hide()
 courier.body.collision_layer = 0
 add_prop(&"box_drop",place(loading,"Returns",RETURNS),Vector3(.74,.91,.49),.81)
 update_box(false)
 loading.free()
 extension.name = "Extension"
 add_child(extension)
 extension.build(self,street,kit)
 var count := 15
 if OS.has_feature("web"):
  var requested := str(JavaScriptBridge.eval("""(() => {
   const query = new URLSearchParams(location.search);
   return query.get('qa') === '1' ? query.get('population') : '';
  })()"""))
  if requested in ["10","20"]:
   count = int(requested)
 populate(count)
 street.free()
 kit.free()

func add_lamp(street: Node, at: Vector3) -> void:
 var post := place(street,"lamp",at)
 if lamps.is_empty():
  lamp_glass = glass_material(post,"Marfil.001",Color("#ffce93"))
 else:
  post.set_surface_override_material(1,lamp_glass)
 Solid.collider(self,at+Vector3.UP*2.14,Vector3(.4,4.28,.4))
 var light := OmniLight3D.new()
 light.position.y = 3.92
 light.light_color = Color("#ffdbac")
 light.omni_range = 10.0
 light.omni_attenuation = .8
 post.add_child(light)
 lamps.append(light)

func glass_material(mesh: MeshInstance3D, surface_name: String, tint: Color) -> StandardMaterial3D:
 for index in mesh.mesh.get_surface_count():
  var source := mesh.mesh.surface_get_material(index) as StandardMaterial3D
  if source.resource_name == surface_name:
   var copy := source.duplicate() as StandardMaterial3D
   copy.emission_enabled = true
   copy.emission = tint
   mesh.set_surface_override_material(index,copy)
   return copy
 push_error("Missing glass material: " + surface_name)
 return StandardMaterial3D.new()

func light_street(level: float, window_seed: float, market_open: bool) -> void:
 for lamp in lamps:
  lamp.visible = level > .001
  lamp.light_energy = 2.8*level
 lamp_glass.emission_energy_multiplier = 1.15*level
 windows.set_shader_parameter("light_level",level)
 windows.set_shader_parameter("interval_seed",window_seed)
 market_glass.emission_energy_multiplier = .55 if market_open else .035
 market_front.light_energy = .72*level
 market_front.visible = level > .001
 for light in market_windows:
  light.visible = market_open
  light.light_energy = lerpf(.38,1.25,level)

func light_market_facade(building: MeshInstance3D) -> void:
 market_glass = glass_material(building,"Vidrio_escaparate",Color("#ffc488"))
 market_front = OmniLight3D.new()
 market_front.position = Vector3(0,3.2,2.0)
 market_front.light_color = Color("#ffe4bb")
 market_front.omni_range = 6.5
 building.add_child(market_front)
 for x in [-2.85,2.85]:
  var light := OmniLight3D.new()
  light.position = Vector3(x,1.9,.55)
  light.light_color = Color("#ffce99")
  light.omni_range = 3.2
  building.add_child(light)
  market_windows.append(light)

func add_prop(id: StringName, mesh: MeshInstance3D, size: Vector3, anchor_height: float) -> Target:
 var at := mesh.position
 var body := StaticBody3D.new()
 body.position = at+Vector3.UP*size.y/2
 body.collision_mask = 0
 var collider := CollisionShape3D.new()
 var shape := BoxShape3D.new()
 shape.size = size
 collider.shape = shape
 body.add_child(collider)
 add_child(body)
 var target := Target.new(id,mesh,at+Vector3.UP*anchor_height,body)
 targets.append(target)
 return target

func update_box(collecting: bool) -> void:
 carton.mesh.visible = collecting
 carton.body.collision_layer = 1 if collecting else 0

func update_urgent_bags(pending: Array) -> void:
 for bag in urgent_bags:
  var active := bag.id in pending
  bag.mesh.visible = active
  bag.body.collision_layer = 1 if active else 0

func add_door(id: StringName, door: MeshInstance3D) -> void:
 var front := door.basis.z
 var width := 2.5 if id in [&"market",&"leave_market"] else 1.42
 Solid.collider(self,door.position+Vector3.UP*1.2+front*.11,Vector3(width,2.4,.22))
 targets.append(Target.new(id,door,door.position+front*.26+Vector3.UP*1.5))

func spawn_person(id: StringName, scene: PackedScene, at: Vector3, yaw: float, scale_factor: float, lift: float) -> StaticBody3D:
 var body := StaticBody3D.new()
 body.name = id
 body.position = at
 body.rotation.y = yaw
 add_child(body)
 var collider := CollisionShape3D.new()
 var shape := CapsuleShape3D.new()
 shape.height = 1.8
 shape.radius = .34
 collider.shape = shape
 collider.position.y = .9
 body.add_child(collider)
 var model = scene.instantiate()
 model.scale *= scale_factor
 model.position.y = lift
 body.add_child(model)
 var mesh = model.find_children("*","MeshInstance3D",true,false)[0]
 if id in [&"merchant",&"bank"]:
  mesh.get_active_material(0).texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 var animator = model.find_children("*","AnimationPlayer",true,false)[0]
 animator.play(animator.get_animation_list()[0])
 return body

func populate(count: int) -> void:
 for i in range(residents.size(),count):
  var spot: Vector3 = RESIDENTS[i]
  var woman := i % 2 == 1
  var body := spawn_person("Resident%d" % i,Neighbor if woman else Courier,
   Vector3(spot.x,0,spot.y),deg_to_rad(spot.z),.39,.01 if woman else .003)
  var mesh := body.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
  var shirt := mesh.get_active_material(0).duplicate() as StandardMaterial3D
  shirt.albedo_color = SHIRTS[i % SHIRTS.size()]
  mesh.set_surface_override_material(0,shirt)
  var animator := body.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
  animator.seek(animator.current_animation_length * fposmod(.37*i,1.0),true)
  residents.append(body)

func add_npc(id: StringName, scene: PackedScene, at: Vector3, yaw: float, scale_factor: float, lift: float) -> Target:
 var body := spawn_person(id,scene,at,yaw,scale_factor,lift)
 var mesh := body.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
 var target := Target.new(id,mesh,at+Vector3.UP*1.48,body)
 targets.append(target)
 return target

func build_bank() -> void:
 var bank := Bank.instantiate()
 place(bank,"BankFacade",BANK)
 place(bank,"BankCounter",BANK)
 Solid.collider(self,BANK+Vector3(0,5,-3),Vector3(9,10,6.7))
 Solid.collider(self,BANK+Vector3(0,.57,1.41),Vector3(2.44,1.14,.68))
 Solid.collider(self,BANK+Vector3(0,2.63,.91),Vector3(2.85,.24,1.54))
 Solid.collider(self,BANK+Vector3(0,3.62,.37),Vector3(5.26,.65,.14))
 add_npc(&"bank",Clerk,CLERK,0,1.0,.003)
 bank.free()

func build_shop() -> void:
 var kit = Shop.instantiate()
 place(kit,"Shop",SHOP)
 add_door(&"market",place(kit,"ShopDoor",Vector3(MARKET.x,0,.31)))
 add_door(&"leave_market",place(kit,"ShopDoor",SHOP+Vector3(0,0,6.94),PI))
 for y in [-.1,3.5]:
  Solid.collider(self,SHOP+Vector3(0,y,3.5),Vector3(8,.2,7))
 for side in [-1,1]:
  Solid.collider(self,SHOP+Vector3(side*4.06,1.7,3.5),Vector3(.2,3.4,7))
  Solid.collider(self,SHOP+Vector3(0,1.7,3.5+side*3.53),Vector3(8,3.4,.25))
  for z in [1.95,4.55]:
   var bay := SHOP+Vector3(side*3.68,0,z)
   place(kit,"GroceryBay",bay,-side*PI/2)
   Solid.collider(self,bay+Vector3.UP*1.06,Vector3(.58,2.12,2.5))
  var rear := SHOP+Vector3(side*2.08,0,.34)
  place(kit,"GroceryBay",rear)
  Solid.collider(self,rear+Vector3.UP*1.06,Vector3(2.5,2.12,.58))
 place(kit,"Counter",SHOP)
 Solid.collider(self,SHOP+Vector3(0,.515,1.75),Vector3(3.6,1.03,.79))
 Solid.collider(self,SHOP+Vector3(-1.23,1.22,1.77),Vector3(.52,.38,.43))
 add_npc(&"merchant",Merchant,MERCHANT,0,1.0,.003)
 kit.free()

func facade(street,kit,x,z,yaw,index) -> void:
 var at := Vector3(x,0,z)
 if at == BANK:
  return
 var front := Vector3.BACK.rotated(Vector3.UP,yaw)
 var part = ["Block","Block","FLORISTERÍA","Café  Rivermont"][index%4]
 if x == HOME.x and z == 0:
  part = "House"
 if x == MARKET.x and z == 0:
  part = "Brisa"
 if part in ["House","Block"]:
  light_residence(place(kit,part,at,yaw))
 else:
  var building := place(street,part,at,yaw)
  if part == "Brisa":
   light_market_facade(building)
  else:
   var awning := Vector3(8.7,.45,1.0) if z == 0 or z == 18 else Vector3(1,.45,8.7)
   Solid.collider(self,at+front*.78+Vector3.UP*2.34,awning)
 var size := Vector3(9,10,6.6) if yaw == 0 or yaw == PI else Vector3(6.6,10,9)
 Solid.collider(self,at-front*3+Vector3.UP*5,size)

func light_residence(building: MeshInstance3D) -> void:
 for surface in building.mesh.get_surface_count():
  if building.mesh.surface_get_material(surface).resource_name == "405568":
   building.set_surface_override_material(surface,windows)
