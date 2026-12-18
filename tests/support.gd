extends SceneTree
func _initialize():
 call_deferred("run")

func run():
 var p=load("res://scenes/player/player.tscn").instantiate()
 root.add_child(p)
 var sk=p.visual.skeleton
 var anim=p.visual.animator
 var mesh=sk.find_children("*","MeshInstance3D",true,false)[0]
 var arr=mesh.mesh.surface_get_arrays(0)
 var skin=mesh.skin
 var vertices=arr[Mesh.ARRAY_VERTEX]
 var bones=arr[Mesh.ARRAY_BONES]
 var weights=arr[Mesh.ARRAY_WEIGHTS]
 for state in ["idle","walk","run"]:
  anim.play(p.visual.clips[state],0)
  print(state," ",anim.current_animation_length)
  for i in 20:
   anim.seek(i*.05*anim.current_animation_length,true)
   var transforms=[]
   for j in skin.get_bind_count():
    transforms.append(sk.global_transform*sk.get_bone_global_pose(sk.find_bone(skin.get_bind_name(j)))*skin.get_bind_pose(j))
   var low=[1.,1.]
   for k in vertices.size():
    if vertices[k].y>.15: continue
    var pos=Vector3.ZERO
    for j in 4:
     var n=k*4+j
     pos+=(transforms[bones[n]]*vertices[k])*weights[n]
    var side=int(vertices[k].x>0)
    low[side]=minf(low[side],pos.y)
   print(i," ",round(low[0]*1000)," ",round(low[1]*1000)," ",round((sk.global_transform*sk.get_bone_global_pose(sk.find_bone("Pe_E"))).origin.z*1000))
 quit()
