extends Node3D
## Metres; street along Z, eight reusable frontage assemblies.
const INK := Color("29454b")
const CREAM := Color("eee2c9")
const TEAL := Color("287e88")
const WOOD := Color("ac7753")
var building_count := 0

func _ready() -> void:
 _lighting()
 UrbanGeometry.box(self,Vector3(0,-0.3,0),Vector3(64,0.5,84),Color("8caa86"),true)
 UrbanGeometry.box(self,Vector3(0,-0.025,0),Vector3(9,0.05,76),Color("49585d"))
 UrbanGeometry.box(self,Vector3(0,-0.02,-18),Vector3(56,0.06,8),Color("49585d"))
 for side in [-1,1]:
  # Ground-level pedestrian surface avoids a curb step trapping the capsule.
  UrbanGeometry.box(self,Vector3(side*7,0.005,0),Vector3(5,0.06,76),Color("d4cfba"),true)
  for z in range(-36,38,2):
   UrbanGeometry.box(self,Vector3(side*4.65,0.055,z),Vector3(0.26,0.11,1.85),CREAM)
  for i in range(4):
   _building(Vector3(side*15.3,0,24-i*15),side,i)
  for z in [-32,-8,8,30]:
   _tree(Vector3(side*8.15,0.04,z))
  for z in [-27,2,23]:
   _lamp(Vector3(side*5.25,0.04,z))
  _bench(Vector3(side*7.5,0.04,15),side)
  _bench(Vector3(side*7.5,0.04,-3),side)
  UrbanGeometry.cylinder(self,Vector3(side*7.9,0.46,18),0.3,0.85,INK,true)
  for z in range(-36,37,8):
   UrbanGeometry.box(self,Vector3(side*0.1,0.015,z),Vector3(0.08,0.02,3.8),Color("e5d7a4"))
 for z in [-11,18]:
  for x in range(-4,5):
   UrbanGeometry.box(self,Vector3(x,0.025,z),Vector3(0.6,0.025,2.4),CREAM)
 # A pocket garden: low planters and a central sculptural fountain.
 UrbanGeometry.box(self,Vector3(0,0,38),Vector3(24,0.08,4),Color("c3c4a8"),true)
 for x in [-11,11]:
  UrbanGeometry.box(self,Vector3(x,0.32,35),Vector3(3,0.65,2),CREAM,true)
  UrbanGeometry.box(self,Vector3(x,0.7,35),Vector3(2.8,0.3,1.8),Color("688660"),true)
 _car(Vector3(-3.1,0,3),Color("d99054"))
 _car(Vector3(3.1,0,-29),TEAL)
 var npc := preload("res://scenes/npc/resident.tscn").instantiate()
 npc.position = Vector3(-6,0.05,11)
 npc.rotation.y = -0.6
 add_child(npc)
 # Solid boundaries aligned with visible garden walls.
 for x in [-30,30]:
  UrbanGeometry.box(self,Vector3(x,1.2,0),Vector3(0.5,2.4,82),Color("789480"),true)
 for z in [-40,40]:
  UrbanGeometry.box(self,Vector3(0,1.2,z),Vector3(60,2.4,0.5),Color("789480"),true)
  for x in range(-26,30,7):
   _tree(Vector3(x,0,z-2*sign(z)))

func _lighting() -> void:
 var environment := WorldEnvironment.new()
 var env := Environment.new()
 env.background_mode = Environment.BG_SKY
 var sky := Sky.new()
 var atmosphere := ProceduralSkyMaterial.new()
 atmosphere.sky_top_color = Color("70a9c5")
 atmosphere.sky_horizon_color = Color("c4d9d4")
 atmosphere.ground_horizon_color = Color("c4d9d4")
 atmosphere.ground_bottom_color = Color("91a99a")
 sky.sky_material = atmosphere
 env.sky = sky
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color("cedde0")
 env.ambient_light_energy = 0.32
 env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
 environment.environment = env
 add_child(environment)
 var sun := DirectionalLight3D.new()
 sun.rotation_degrees = Vector3(-52,-32,0)
 sun.light_color = Color("fff0d6")
 sun.light_energy = 0.85
 sun.shadow_enabled = true
 sun.directional_shadow_max_distance = 65.0
 add_child(sun)

func _building(at: Vector3, side: int, index: int) -> void:
 building_count += 1
 var base := Node3D.new()
 base.position = at
 # Local frontage faces +Z, transform it to face the street.
 base.rotation.y = -PI/2.0 if side > 0 else PI/2.0
 add_child(base)
 var colors: Array[Color] = [Color("dbb18b"),Color("a8b7aa"),Color("d28c72"),Color("d7cdad")]
 var height := 7.8 + (index%3)*1.8
 UrbanGeometry.box(base,Vector3(0,height/2,0),Vector3(11,height,10),colors[(index+(1 if side>0 else 0))%4],true)
 UrbanGeometry.box(base,Vector3(0,0.42,5.08),Vector3(11.25,0.8,0.3),CREAM)
 UrbanGeometry.box(base,Vector3(0,height+0.12,0),Vector3(11.5,0.3,10.5),CREAM,true)
 UrbanGeometry.box(base,Vector3(0,height+0.5,-1),Vector3(9,0.5,7.5),INK)
 for y in range(4,int(height),2):
  for x in [-3.6,-1.2,1.2,3.6]:
   UrbanGeometry.box(base,Vector3(x,y,5.08),Vector3(1.48,1.5,0.16),CREAM)
   UrbanGeometry.box(base,Vector3(x,y,5.19),Vector3(1.25,1.26,0.08),Color("427580"))
   UrbanGeometry.box(base,Vector3(x,y,5.25),Vector3(0.07,1.3,0.05),CREAM)
   UrbanGeometry.box(base,Vector3(x,y-0.8,5.22),Vector3(1.7,0.12,0.38),CREAM)
 for x in [-3.25,3.25]:
  UrbanGeometry.box(base,Vector3(x,1.8,5.11),Vector3(3.6,2.3,0.2),INK)
  UrbanGeometry.box(base,Vector3(x,1.9,5.24),Vector3(3.3,1.9,0.06),Color("61979a"))
  UrbanGeometry.box(base,Vector3(x,3.13,5.65),Vector3(3.9,0.2,1.4),TEAL if index%2==0 else Color("c97553"))
 UrbanGeometry.box(base,Vector3(0,1.5,5.12),Vector3(1.3,3,0.22),INK)
 UrbanGeometry.box(base,Vector3(0,1.65,5.25),Vector3(0.96,2.4,0.06),Color("76a2a3"))
 UrbanGeometry.box(base,Vector3(0,3.55,5.2),Vector3(8,0.65,0.28),TEAL)
 var names := ["CAFÉ BRISA","ESTUDIO LIMA","MERCADO SOL","LIBRERÍA NUBE"]
 var label := Label3D.new()
 label.text = names[(index+(1 if side>0 else 0))%4]
 label.font_size = 64
 label.pixel_size = 0.006
 label.position = Vector3(0,3.54,5.38)
 label.modulate = CREAM
 label.outline_size = 0
 base.add_child(label)
 for x in [-4.6,4.6]:
  UrbanGeometry.box(base,Vector3(x,0.35,5.8),Vector3(0.65,0.7,0.65),WOOD,true)
  UrbanGeometry.cylinder(base,Vector3(x,0.95,5.8),0.43,0.65,Color("66895b"),false,0.26)

func _tree(at: Vector3) -> void:
 UrbanGeometry.box(self,at+Vector3(0,0.07,0),Vector3(1.5,0.12,1.5),CREAM)
 UrbanGeometry.cylinder(self,at+Vector3(0,1.2,0),0.17,2.4,WOOD,true)
 UrbanGeometry.cylinder(self,at+Vector3(0,2.8,0),1.2,1.8,Color("63885f"),false,0.8)
 UrbanGeometry.cylinder(self,at+Vector3(0,3.8,0),0.94,1.5,Color("7a9c69"),false,0.15)

func _lamp(at: Vector3) -> void:
 UrbanGeometry.cylinder(self,at+Vector3(0,2.1,0),0.065,4.2,INK,true)
 UrbanGeometry.cylinder(self,at+Vector3(0,0.18,0),0.22,0.36,INK,true)
 UrbanGeometry.box(self,at+Vector3(0,4.2,0),Vector3(0.7,0.13,0.7),INK)
 UrbanGeometry.box(self,at+Vector3(0,4.03,0),Vector3(0.42,0.28,0.42),Color("f8df9c"))

func _bench(at: Vector3, side: int) -> void:
 var root := Node3D.new()
 root.position = at
 root.rotation.y = side*PI/2
 add_child(root)
 for z in [-0.22,0,0.22]:
  UrbanGeometry.box(root,Vector3(0,0.48,z),Vector3(2,0.12,0.16),WOOD,true)
 for y in [0.78,1.02]:
  UrbanGeometry.box(root,Vector3(0,y,-0.3),Vector3(2,0.15,0.12),WOOD,true)
 for x in [-0.75,0.75]:
  UrbanGeometry.box(root,Vector3(x,0.27,0),Vector3(0.1,0.5,0.65),INK,true)

func _car(at: Vector3, color: Color) -> void:
 var root := Node3D.new()
 root.position = at
 add_child(root)
 UrbanGeometry.box(root,Vector3(0,0.65,0),Vector3(1.65,0.65,3.6),color,true)
 UrbanGeometry.box(root,Vector3(0,1.19,0.1),Vector3(1.42,0.55,1.8),Color("3b6671"),true)
 UrbanGeometry.box(root,Vector3(0,1.5,0.1),Vector3(1.5,0.12,1.9),color)
 for x in [-0.84,0.84]:
  for z in [-1.12,1.12]:
   var wheel := UrbanGeometry.cylinder(root,Vector3(x,0.38,z),0.36,0.15,INK)
   wheel.rotation.z = PI/2
 for x in [-0.54,0.54]:
  UrbanGeometry.box(root,Vector3(x,0.69,-1.82),Vector3(0.34,0.2,0.04),Color("fff0be"))
  UrbanGeometry.box(root,Vector3(x,0.69,1.82),Vector3(0.25,0.18,0.04),Color("ba5847"))
