import bpy as B, random, math, sys
from pathlib import Path
from mathutils import Vector as V, Matrix as M
from math import pi,sin,cos
from collections import defaultdict
P=Path(__file__).resolve().parents[1]
R=P.parents[1]
A=R/'assets/environment/rivermont'
D=R/'docs/art/validation/art-lab-02'
B.ops.wm.read_factory_settings(use_empty=True)
S=B.context.scene
random.seed(64)
ink='293440'; milk='fff0cf'; red='ae3434'; gold='ffa927'; green='107568'
def obj(n,d):
 o=B.data.objects.new(n,d); S.collection.objects.link(o);return o
def mat(c):
 if c in B.data.materials:return B.data.materials[c]
 m=B.data.materials.new(c);m.use_nodes=True
 b=m.node_tree.nodes.get('Principled BSDF')
 if c in ['stone','road','wood','plaster']:
  t=m.node_tree.nodes.new('ShaderNodeTexImage');t.image=B.data.images.load(str(P/'textures'/(c+'.jpg')))
  m.node_tree.links.new(t.outputs[0],b.inputs[0])
 else:
  rgb=tuple((a/255)**2.2 for a in bytes.fromhex(c))+(1,)
  b.inputs[0].default_value=rgb
  if c in ('ffe08e','ffbb60'):
   b.inputs['Emission Color'].default_value=rgb;b.inputs['Emission Strength'].default_value=.65
 b.inputs['Roughness'].default_value=.74
 return m
batch=defaultdict(list)
def box(x,y,z,w,d,h,c,b=0,a=0):
 batch[c,b].append(((x,y,z),(w,d,h),a))
def flush(name):
 out=[]
 for (c,b),parts in batch.items():
  vs=[];fs=[]
  for p,s,a in parts:
   i=len(vs)
   for k in range(8):
    x,y,z=[s[j]*(.5 if k&(1<<j) else -.5) for j in range(3)]
    vs.append((p[0]+x,p[1]+y*cos(a)-z*sin(a),p[2]+z*cos(a)+y*sin(a)))
   fs.extend(tuple(i+j for j in f) for f in [(0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)])
  m=B.data.meshes.new(c);m.from_pydata(vs,[],fs);m.materials.append(mat(c));m.update()
  if c in ['stone','road','wood','plaster']:
   uv=m.uv_layers.new();scale={'road':4,'wood':1}.get(c,2.4)
   for f in m.polygons:
    for j in f.loop_indices:
     x,y,z=m.vertices[m.loops[j].vertex_index].co
     uv.data[j].uv=((y if abs(f.normal.x)>.5 else x)/scale,(y if abs(f.normal.z)>.5 else z)/scale)
  o=obj(name+'_'+c,m);out.append(o)
  if b:
   mod=o.modifiers.new('Round','BEVEL');mod.width=b;mod.segments=1;mod.harden_normals=True
 batch.clear();return out
def label(t,x,y,z,size,c):
 d=B.data.curves.new(t,'FONT');d.body=t;d.align_x='CENTER';d.align_y='CENTER';d.size=size;d.extrude=.009;d.offset=.003;d.resolution_u=4;d.materials.append(mat(c))
 o=obj(t,d);o.location=(x,y,z);o.rotation_euler.x=pi/2;return o
def read(p):
 B.ops.import_scene.gltf(filepath=str(p));B.context.view_layer.update()
 out=[]
 for o in list(B.context.selected_objects):
  if o.type=='MESH':
   m=o.matrix_world.copy();o.parent=None;o.data=o.data.copy();o.data.transform(m);o.matrix_world=M.Identity(4);out.append(o)
 for o in list(S.objects):
  if o.type=='EMPTY':B.data.objects.remove(o,do_unlink=True)
 return out
def group(name,ls):
 B.ops.object.select_all(action='DESELECT')
 for o in ls:o.select_set(True)
 B.context.view_layer.objects.active=ls[0];B.ops.object.convert(target='MESH')
 if len(ls)>1:B.ops.object.join()
 o=B.context.object;o.name=name
 B.ops.object.transform_apply(location=True,rotation=True,scale=True)
 o.rotation_mode='XYZ'
 B.ops.object.material_slot_remove_unused()
 return o
def copy(o,x=0,y=0,z=0,a=0,s=(1,1,1)):
 n=o.copy();S.collection.objects.link(n);n.location=(x,y,z);n.rotation_euler.z=a;n.scale=s;return n
# recover original facade and move the front two racks into the display case
market=[]
for o in read(R/'Rivermont/entrega/mercado_ensamblado.glb'):
 n=o.name.split('.')[0];y=o.data.vertices[0].co.y
 if n in 'Horario Rotulo_24_7 Texto_frescos Texto_precio Cartel_promocion Tablon_respaldo Tablon_asiento Base_acera Bordillo Junta Junta_transversal Encimera Paquete Copa Mostrador Jardinera Tronco Sustrato Respaldo_soporte Pata_banco Caja_registradora Cinta_paquete Tubo_luz'.split() or (n in ['Producto','Balda','Soporte_estante'] and y>0):
  B.data.objects.remove(o,do_unlink=True);continue
 if n in ['Producto','Balda','Soporte_estante']:
  o.data.transform(M.Translation((0,.24,.31))@M.Diagonal((1,.78,1,1))@M.Translation((0,1.35,0)))
 else:o.data.transform(M.Translation((0,3,0)))
 market.append(o)
for x in [-3,0,3]:
 box(x,.49,1.45,2.95,.1,2.9,'ba713e' if x else '774635')
 for z in [.59,1.11,1.63,2.15,2.48]:
  box(x,.325,z+.05,2.5 if x else .01,.04,.055,'ffe08e')
  if x:
   for j in range(9):
    if z<2.4:box(x-1+j*.245,.079,z+.16,.117,.012,.071,milk)
 if x:
  for k in range(11):
   c=gold if k%2==0 else 'ffcd59'
   box(x+(k-5)*.264,-.53,2.59,.265,.99,.065,c,.012,.24)
   box(x+(k-5)*.264,-1,2.39,.264,.05,.22,c,.024)
  u=x+(.83 if x<0 else -.83)
  box(u,-.093,1.65,.53,.025,.66,red,.012)
  market+=[label('FRESCO',u,-.118,1.8,.115,milk),label('2,50',u,-.118,1.57,.196,gold)]
 else:
  for k in range(-4,5):box(k*.29,.39,1.25,.04,.06,2.5,'wood')
  box(0,.29,1.5,1.22,.04,.47,green)
  market.append(label('BIENVENIDOS',0,.244,1.5,.145,milk))
 for z in [3.95,6.75]:
  box(x,-.34,z,1.96,.5,.105,milk,.015)
  for j in range(13):box(x+(j-6)*.15,-.55,z+.36,.027,.035,.68,ink)
  box(x,-.55,z+.7,1.94,.054,.06,ink,.01)
  box(x+.46,-.61,z+.41,.78,.26,.24,'wood',.018)
market.append(label('MERCADO   BRISA',0,-.37,3.015,.545,milk))
for x in [-1.42,1.42]:
 box(x,-.24,2.18,.16,.28,.46,ink,.025)
 box(x,-.395,2.18,.118,.04,.32,'ffe08e')
for x in [-3.32,3.32]:
 market.append(label('•  •  •',x,-.37,3.02,.29,gold))
 box(x,2,9.78,.6,.7,1.35,'c77454',.035);box(x,2,10.48,.78,.86,.12,milk)
market=group('Brisa',market+flush('Mercado'))
for m in market.data.materials:
 if m.name.startswith('Producto'):
  b=m.node_tree.nodes.get('Principled BSDF')
  b.inputs['Emission Color'].default_value=b.inputs[0].default_value
  b.inputs['Emission Strength'].default_value=.31
 if m.name.startswith('Vidrio'):
  b=m.node_tree.nodes.get('Principled BSDF');b.inputs['Alpha'].default_value=.115
def source(n):return group(n,read(P/'sources'/(n+'.glb')))
car=source('car')
for m in car.data.materials:
 c={'Blue':'397ac6','Windows':'253e55','Headlights':'fff2c2','TailLights':'e62a19','Black':'222330','Grey':'afb8c0'}[m.name]
 m.node_tree.nodes.get('Principled BSDF').inputs[0].default_value=mat(c).node_tree.nodes.get('Principled BSDF').inputs[0].default_value
car.data.transform(M.Diagonal((1,1,1.17,1)))
tree=source('tree');tree.data.transform(M.Diagonal((1.12,1.06,.87,1)))
for v in tree.data.vertices:
 f=min(1,.48+max(0,v.co.z-1.6)*.45)
 v.co.x*=f;v.co.y*=f
flower=source('flowers')
for o in [tree,flower]:
 for m in o.data.materials:
  b=m.node_tree.nodes.get('Principled BSDF');b.inputs['Metallic'].default_value=0
  for t in m.node_tree.nodes:
   if t.type=='TEX_IMAGE':
    t.image.scale(512,512);t.image.pack()
# staggered slab courses and curb
for y0 in [-5.4,-18]:
 for j in range(9):
  for i in range(-23,23):
   x=i*.89+(j%2)*.445
   box(x,y0+.3+j*.6,-.077,.886,.596,.154,'stone',.009)
 for i in range(-20,21):
  box(i,y0+(.09 if y0>-10 else 5.31),.008,.995,.18,.035,milk,.008)
box(0,-9,-.22,46,7.2,.32,'road')
for i in range(-6,7):
 if i!=2:box(i*3,-9,-.057,1.55,.105,.004,milk)
for j in range(9):box(5.9,-5.84-.79*j,-.056,2.28,.43,.005,milk)
for y in [-5.64,-12.36]:box(0,y,-.057,43,.07,.004,gold)
paving=group('Paseo',flush('Suelo'))
# Soft local occlusion sampled at paving vertices
ao=paving.data.color_attributes.new(name='Contact',type='BYTE_COLOR',domain='POINT')
for v in paving.data.vertices:
 x,y,z=v.co
 dist=min(abs(y),abs(y+18))
 f=.98-.34*math.exp(-dist*2)
 for u,w,r in [(-2,-4.6,1),(8.95,-4.45,1),(2.9,-13.46,1),(-4,-.54,1),(4,-.54,1),(1.5,-4.73,1),(-7,-13.27,1),(0,-4.78,.5),(2,-1.24,.5)]:
  f-=.39*math.exp(-((x-u)/r)**2-((y-w)/.55)**2)
 ao.data[v.index].color=(f,f,f,1)
# cafe and residential elevations
def facade(name,col,sign,levels):
 ls=[]
 H=3.45+levels*2.83
 box(0,3,H/2,8.94,5.96,H,col)
 for z in [3.39,H,H+.29]:box(0,3,z,9.12,6.35,.17,'plaster',.024)
 for x in [-3,0,3]:
  box(x,-.04,1.36,2.67,.16,2.68,ink)
  for dx in [-.63,.63]:
   box(x+dx,-.14,1.38,1.2,.05,2.34,'945137')
   for k in range(3):box(x+dx,-.18,.67+k*.65,1.18,.06,.085,'wood')
   box(x+dx,-.21,2.13,.37,.09,.16,'ffe08e',.035)
  for dx in [-1.25,0,1.25]:box(x+dx,-.245,1.36,.055,.12,2.64,ink)
  box(x,-.25,.62,2.55,.14,.12,'wood')
  for k in range(8):
   u=x-1.08+k*.304
   h=random.choice([.24,.34,.28])
   c=random.choice([green,'e68837',milk,'ab422d'])
   box(u,-.206,.68+h/2,.14,.063,h,c,.02)
   box(u,-.205,.71+h,.065,.055,.08,c)
  if x:
   box(x,-.28,1.56,1.12,.05,.54,ink,.02)
   ls.append(label('CAFÉ' if levels==3 else 'FLORES',x,-.32,1.56,.225,milk))
  else:
   for u in [-.12,.12]:box(u,-.35,1.14,.055,.09,.48,gold,.015)
  for j in range(levels):
   z=4.83+j*2.83
   box(x,-.055,z,1.72,.23,1.91,milk,.035)
   box(x,-.19,z,1.53,.08,1.75,'365263')
   for dx in [-.84,0,.84]:box(x+dx,-.26,z,.045,.06,1.78,ink)
   box(x,-.26,z+.44,1.57,.05,.045,ink)
   box(x,-.29,z-.95,2,.48,.12,milk,.015)
   for dx in [-1.12,1.12]:
    box(x+dx,-.105,z,.45,.12,1.78,green)
    for k in range(7):box(x+dx,-.18,z-.71+.23*k,.41,.045,.04,'245456')
 box(0,-.22,3,8.85,.27,.68,sign,.025)
 ls.append(label(name,0,-.38,3,.53,milk))
 for i in range(30):
  c=sign if i%2 else milk
  box((i-14.5)*.29,-.65,2.47,.29,1.2,.065,c,.008,.28)
  box((i-14.5)*.29,-1.21,2.21,.29,.07,.22,c,.03)
 return group(name,ls+flush(name))
cafe=facade('Café  Rivermont','e8ab77','af3933',3)
shop=facade('FLORISTERÍA','e6cfaf',green,2)
cafe.location=(-5,-18,0);cafe.rotation_euler.z=pi
shop.location=(-9.02,.12,0)
copy(cafe,9.03,.22);copy(shop,4.03,-18.2,0,pi)
copy(cafe,-14.1,-18,0,pi);copy(cafe,13.07,-18,0,pi);copy(shop,18.05,.08);copy(cafe,-18.05,.35)
for side in [-1,1]:
 for i in range(10):
  x=side*random.uniform(26,37);y=random.uniform(-29,12);h=random.uniform(8,19)
  box(x,y,h+.12,5.25,6.16,.33,milk)
  box(x+.65,y,h+.62,1.25,1.6,1.22,'829196')
  box(x,y,h/2,5,6,h,random.choice(['a6baba','d2b69e','88a2b7']))
  for j in range(1,int(h/3)):
   for k in range(4):box(x-side*2.51,y-2.25+k*1.5,3*j, .08,.95,1.52,'617991')
box(0,-9,-.35,86,52,.52,'road')
group('Skyline',flush('Fondo'))
def furniture(n,x,y,a=0):
 o=group(n,read(A/(n+'.glb')));o.location=(x,y,0);o.rotation_euler.z=a;return o
bench=furniture('bench',1.5,-4.73,pi)
lamp=furniture('lamp',3.49,-4.96)
bin=furniture('bin',-.04,-4.78)
board=furniture('shop_board',1.99,-1.24,-.41)
copy(bench,-7,-13.27);copy(lamp,-10.2,-4.84);copy(lamp,7.7,-13.24)
car.location=(1,-6.85,-.063);car.rotation_euler.z=pi/2
tree.location=(-2,-4.6,0)
copy(tree,8.95,-4.45,0,2,(.87,.9,.95));copy(tree,2.9,-13.46,0,.7,(1,1,1.15))
flower.scale=(.28,.28,.22);flower.location=(-1.45,-4.65,.29)
for x,y in [(-2,-4.6),(8.95,-4.45),(2.9,-13.46),(-4,-.54),(4,-.54),(-8.5,-16.9)]:
 box(x,y,.155,1.82,.81,.31,'plaster',.045);box(x,y,.318,1.69,.69,.04,'593622')
 for i in range(6):copy(flower,x-.7+i*.28,y+.09*(-1)**i,.32,i,(.32,.32,random.uniform(.16,.29)))
for x in [-3,0,3]:
 for z in [4.47,7.27]:
  for j in range(3):copy(flower,x+.23+j*.23,-.61,z,j,(.18,.18,.13))
group('Planters',flush('Jardineras'))
B.ops.object.select_all(action='SELECT')
B.ops.export_scene.gltf(filepath=str(P/'exports/street.glb'),export_format='GLB',use_selection=True,export_vertex_color='ACTIVE',export_animations=False,export_cameras=False)
# Studio views
S.world=B.data.worlds.new('Sky');S.world.color=(.53,.68,.85)
sun=obj('Sun',B.data.lights.new('Sun','SUN'));sun.data.energy=3;sun.rotation_euler=(.57,-.46,-.1)
cam=obj('Review',B.data.cameras.new('Review'));S.camera=cam
S.render.engine='CYCLES';S.cycles.samples=2;S.cycles.use_denoising=True
S.render.resolution_percentage=100
def shot(n,p,t,w=0):
 cam.location=p;cam.rotation_euler=(V(t)-V(p)).to_track_quat('-Z','Y').to_euler()
 cam.data.type='ORTHO' if w else 'PERSP';cam.data.ortho_scale=w or 10;cam.data.lens=25
 S.render.resolution_x=640 if w else 1100;S.render.resolution_y=480 if w else 620
 S.render.filepath=str(D/(n+'.png'));B.ops.render.render(write_still=True)
cam.location=(-8,-9,3);cam.rotation_euler=(V((1,-1,2))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.lens=25
B.ops.file.pack_all();B.ops.wm.save_as_mainfile(filepath=str(P/'blender/Brisa.blend'),compress=True)
if '--review' in sys.argv:
 shot('B-blender',(-8,-9,3),(1,-1,2))
 for o in S.objects:o.hide_render=o.type=='MESH'
 for name,new,old,p,t,w in [('market',market,None,(6,-15,6),(0,0,3.5),12),('tree',tree,'tree_1',(4,-10,5),(0,0,3),9),('car',car,'car_teal',(6,-7,3),(0,0,.7),5.8),('ground',paving,'paving',(2,-5,4),(0,0,0),4)]:
  before=group('Old',read(A/(old+'.glb') if old else R/'Rivermont/entrega/mercado_ensamblado.glb'))
  if not old:before.location.y=3
  shot('A-'+name+'-1',p,t,w);before.hide_render=True
  new.hide_render=False;new.location=(0,5 if name=='ground' else 0,0);new.rotation_euler.z=0
  shot('A-'+name+'-2',p,t,w);new.hide_render=True
