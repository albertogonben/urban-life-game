extends Node3D
const RivermontAssets = preload("res://scripts/rivermont_assets.gd")

func solid(x,y,z,w,h,d):
 RivermontAssets.collider(self,Vector3(x,y,z),Vector3(w,h,d))

func _ready():
 for m in $Street.find_children("*","MeshInstance3D",true,false):
  for i in m.mesh.get_surface_count():
   var mat = m.get_active_material(i)
   if mat and ("Leaves" in mat.resource_name or "Flowers" in mat.resource_name):
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
    mat.alpha_scissor_threshold = 0.48
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    mat.backlight_enabled = true
    mat.backlight = Color(0.33,0.38,0.16)
 solid(0,-.56,9,38,1,8)
 for z in [2.7,15.3]:
  solid(0,-.5,z,38,1,5.4)
 for z in [-3,21]:
  solid(0,5,z,38,10,6)
 for x in [-18.5,18.5]:
  solid(x,4,9,.2,9,20)
 for p in [[-2,4.6],[8.95,4.45],[2.9,13.46],[-4,.54],[4,.54],[-8.5,16.9]]:
  solid(p[0],.22,p[1],1.84,.44,.85)
  if p[1]>2 and p[1]<15:
   solid(p[0],2.7,p[1],.84,5.4,.84)
 for p in [[3.49,4.96],[-10.2,4.84],[7.7,13.24]]:
  solid(p[0],2.14,p[1],.4,4.28,.4)
 solid(1.5,.51,4.73,2.06,1.02,.68)
 solid(-7,.51,13.27,2.06,1.02,.68)
 solid(-.04,.46,4.78,.63,.92,.63)
 solid(1.99,.65,1.24,.71,1.3,.42)
 solid(1,.65,6.85,4.22,1.43,1.81)

 # Extend the promenade with shared meshes from the approved street.
 for x in [-16.8, 16.8]:
  var z = 4.5 if x < 0 else 13.45
  repeat_prop("tree",Vector3(x,0,z),x,.93)
  solid(x,2.7,z,.84,5.4,.84)
  repeat_prop("lamp",Vector3(x,0,18-z))
  solid(x,2.14,18-z,.4,4.28,.4)
 repeat_prop("bench",Vector3(13,0,4.73))
 solid(13,.51,4.73,2.06,1.02,.68)
 repeat_prop("car",Vector3(-12,-.063,11.1),PI)
 solid(-12,.65,11.1,4.22,1.43,1.81)

func repeat_prop(source: String, at: Vector3, turn := 0.0, factor := 1.0) -> void:
 var prop = $Street.get_node(source).duplicate()
 prop.position = at
 prop.rotate_y(turn)
 prop.scale *= factor
 add_child(prop)
