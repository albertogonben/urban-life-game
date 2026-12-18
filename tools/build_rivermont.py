"""Rivermont library: existing native architecture + new props, Blender -> GLB.
Does not modify the source character, starter blend or previous deliveries.
Run with Blender 4.5+ via tools/Build-Rivermont.ps1.
"""
import bpy, math, json, shutil, hashlib
from pathlib import Path
from mathutils import Vector, Matrix

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'Rivermont/entrega/Rivermont_inicio.blend'
OUT = ROOT / 'assets/environment/rivermont'
ART = ROOT / 'art/rivermont'
OUT.mkdir(parents=True, exist_ok=True)
ART.mkdir(parents=True, exist_ok=True)
(ART / '.gdignore').write_text('')
bpy.ops.wm.open_mainfile(filepath=str(SOURCE))
source_scene = bpy.data.scenes['01_Mercado_ensamblado']
bpy.context.window.scene = source_scene
bpy.context.view_layer.update()
building_source = list(bpy.data.collections['MERCADO | modulos ensamblados'].objects)
props_source = list(bpy.data.collections['ATREZO | interior y calle'].objects)
# New export scene prevents cameras, interiors, rigs and studio data leaking into props.
scene = bpy.data.scenes.new('Rivermont | biblioteca del juego')
bpy.context.window.scene = scene
scene.unit_settings.system = 'METRIC'
palette = {m.name:m for m in bpy.data.materials}
report = {'blender':bpy.app.version_string,'source':str(SOURCE.relative_to(ROOT)), 'assets':[]}

def mat(name): return palette[name]

def create_material(name, rgb):
    m=bpy.data.materials.new(name);m.diffuse_color=(*rgb,1);m.use_nodes=True
    b=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED');b.inputs['Base Color'].default_value=(*rgb,1)
    b.inputs['Roughness'].default_value=.72
    palette[name]=m
    return m

create_material('Carroceria_ocre',(.45,.24,.085))
create_material('Carroceria_salvia',(.105,.235,.22))
create_material('Caucho',(.018,.022,.023))
create_material('Faro_marfil',(.72,.67,.43))
create_material('Piloto_rojo',(.39,.035,.02))

def box(name,loc,size,material,bevel=.012):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc)
    o=bpy.context.object;o.name=name;o.scale=size
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.data.materials.append(mat(material))
    if bevel:
        b=o.modifiers.new('Bisel_Rivermont','BEVEL');b.width=bevel;b.segments=2
        o.modifiers.new('Normales_Rivermont','WEIGHTED_NORMAL')
    return o

def cone(name,loc,r1,r2,height,material,segments=12):
    bpy.ops.mesh.primitive_cone_add(vertices=segments,radius1=r1,radius2=r2,depth=height,location=loc)
    o=bpy.context.object;o.name=name;o.data.materials.append(mat(material));return o

def sphere(name,loc,size,material):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=12,ring_count=7,radius=1,location=loc)
    o=bpy.context.object;o.name=name;o.scale=size
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.data.materials.append(mat(material));return o

def clear():
    for o in list(scene.objects): bpy.data.objects.remove(o,do_unlink=True)

def export(name):
    # Apply bevels, merge meshes, then deduplicate material slots. One surface/material.
    meshes=[o for o in scene.objects if o.type=='MESH']
    bpy.ops.object.select_all(action='DESELECT')
    for o in meshes:
        bpy.context.view_layer.objects.active=o
        for modifier in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=modifier.name)
        o.select_set(True)
    bpy.context.view_layer.objects.active=meshes[0]
    bpy.ops.object.join();merged=bpy.context.object;merged.name=name
    unique=[];mapping={}
    for i,slot in enumerate(merged.material_slots):
        if slot.material not in unique:unique.append(slot.material)
        mapping[i]=unique.index(slot.material)
    indices=[mapping[p.material_index] for p in merged.data.polygons]
    merged.data.materials.clear()
    for m in unique:merged.data.materials.append(m)
    for p,i in zip(merged.data.polygons,indices):p.material_index=i
    # Bake object transforms into mesh coordinates, keep origin at metric placement point.
    merged.data.transform(merged.matrix_world);merged.matrix_world=Matrix.Identity(4)
    bpy.ops.export_scene.gltf(filepath=str(OUT/(name+'.glb')),export_format='GLB',use_selection=True,
        use_active_scene=True,export_apply=True,export_animations=False,export_cameras=False,export_lights=False)
    merged.data.calc_loop_triangles()
    report['assets'].append({'name':name,'triangles':len(merged.data.loop_triangles),'materials':len(unique)})
    # Keep one linked object per asset in a separate native source scene for editing.
    library= bpy.data.scenes.get('Catalogo_editable') or bpy.data.scenes.new('Catalogo_editable')
    duplicate=merged.copy();duplicate.data=merged.data.copy();library.collection.objects.link(duplicate)
    duplicate.location=((len(report['assets'])-1)%5*15, (len(report['assets'])-1)//5*15, 0)
    clear()

# Original modular architecture: evaluated meshes keep bevels and metric detail.
bpy.context.window.scene=source_scene
depsgraph=bpy.context.evaluated_depsgraph_get()
snapshots=[]
for o in building_source:
    if o.type!='MESH' or o.name.startswith('Rotulo_24_7'):continue
    mesh=bpy.data.meshes.new_from_object(o.evaluated_get(depsgraph),depsgraph=depsgraph)
    mesh.transform(Matrix.Diagonal((11/9,10/6,1,1)) @ o.matrix_world)
    snapshots.append((o.name,mesh))
bpy.context.window.scene=scene
for variant,rgb in enumerate([(.55,.245,.14),(.62,.54,.39),(.35,.43,.38),(.48,.34,.25)]):
    stucco=create_material('Estuco_variante_'+str(variant),rgb)
    glass=create_material('Cristal_opaco_'+str(variant),(.07,.15,.19))
    for name,mesh in snapshots:
        copy=mesh.copy();o=bpy.data.objects.new(name,copy);scene.collection.objects.link(o)
        for i,m in enumerate(copy.materials):
            if m and m.name=='Estuco_terracota':copy.materials[i]=stucco
            elif m and m.name=='Vidrio_escaparate':copy.materials[i]=glass
    export('building_'+str(variant))

# A bevelled neutral cube supports roads, boundaries, paving and planters in Godot.
box('Bloque_unidad',(0,0,0),(1,1,1),'Hormigon_claro',0);export('unit_block')

# Bench shares the source timber, metal, slat dimensions and rounded detail.
bpy.context.window.scene=source_scene;depsgraph=bpy.context.evaluated_depsgraph_get()
bench=[]
for o in props_source:
    if o.type=='MESH' and o.name.startswith(('Pata_banco','Respaldo_soporte','Tablon_')):
        m=bpy.data.meshes.new_from_object(o.evaluated_get(depsgraph),depsgraph=depsgraph)
        m.transform(Matrix.Diagonal((2/1.66,1,1,1)) @ Matrix.Translation(Vector((3.25,4.1,0))) @ o.matrix_world)
        bench.append((o.name,m))
bpy.context.window.scene=scene
for name,m in bench:scene.collection.objects.link(bpy.data.objects.new(name,m))
export('bench')

box('Base_alcorque',(0,0,.06),(1.5,1.5,.12),'Hormigon_claro',.025)
box('Tierra',(0,0,.13),(1.27,1.27,.025),'Tierra',.01)
cone('Tronco',(0,0,1.23),.17,.11,2.4,'Madera')
for loc,size,material in [((0,0,3.0),(1.2,1.05,1.2),'Verde_hoja'),((-.5,.2,3.25),(.85,.8,1),'Verde_hoja'),((.35,-.2,3.8),(.8,.85,.85),'Verde_claro')]:
    sphere('Follaje',loc,size,material)
export('tree')

cone('Pie',(0,0,.18),.22,.19,.36,'Metal_antracita')
cone('Columna',(0,0,2.1),.065,.055,4.2,'Metal_antracita')
box('Linterna',(0,0,4.03),(.42,.42,.28),'Marfil',.02)
box('Sombrerete',(0,0,4.2),(.7,.7,.13),'Metal_antracita',.03)
for x in [-.24,.24]:
    for y in [-.24,.24]:box('Marco_linterna',(x,y,4.05),(.035,.035,.35),'Metal_antracita',.004)
export('lamp')

cone('Papelera',(0,0,.43),.3,.28,.85,'Metal_antracita',16)
cone('Tapa',(0,0,.88),.32,.32,.07,'Hormigon_claro',16)
for a in range(12):
    theta=a*math.tau/12
    box('Liston',(math.cos(theta)*.293,math.sin(theta)*.293,.45),(.035,.035,.62),'Madera',.005)
export('bin')

box('Jardinera',(0,0,.32),(.68,.68,.64),'Hormigon_claro',.04)
box('Sustrato',(0,0,.66),(.56,.56,.035),'Tierra',.01)
sphere('Arbusto',(0,0,.97),(.43,.43,.48),'Verde_hoja');export('planter')

for name,color in [('car_ochre','Carroceria_ocre'),('car_teal','Carroceria_salvia')]:
    box('Carroceria',(0,0,.65),(1.65,3.6,.65),color,.12)
    box('Cabina',(0,-.1,1.16),(1.42,1.8,.57),'Cristal_azul',.12)
    box('Techo',(0,-.1,1.49),(1.5,1.9,.12),color,.055)
    for x in [-.71,.71]:box('Pilar_ventana',(x,-.1,1.2),(.08,.09,.55),color,.01)
    for x in [-.84,.84]:
        for y in [-1.12,1.12]:
            o=cone('Rueda',(x,y,.38),.36,.36,.15,'Caucho',16);o.rotation_euler.y=math.pi/2
            o=cone('Llanta',(x*1.1,y,.38),.17,.17,.025,'Hormigon_claro',12);o.rotation_euler.y=math.pi/2
    for x in [-.54,.54]:
        box('Faro',(x,1.81,.69),(.34,.04,.2),'Faro_marfil',.02)
        box('Piloto',(x,-1.81,.69),(.25,.04,.18),'Piloto_rojo',.02)
    for y in [-1.83,1.83]:box('Parachoques',(0,y,.45),(1.4,.08,.14),'Metal_antracita',.035)
    export(name)

# Save only the generated asset scene/catalog, not a copy of the large source project.
library=bpy.data.scenes['Catalogo_editable'];bpy.context.window.scene=library
for s in list(bpy.data.scenes):
    if s!=library:bpy.data.scenes.remove(s)
bpy.ops.outliner.orphans_purge(do_recursive=True)
bpy.ops.wm.save_as_mainfile(filepath=str(ART/'Rivermont_biblioteca.blend'))
source_character=ROOT/'Rivermont/entrega_personaje_v5/mensajero_v5_animado.glb'
target=ROOT/'assets/characters/rivermont/mensajero_v5.glb'
shutil.copy2(source_character,target)
report['character_sha256']=hashlib.sha256(target.read_bytes()).hexdigest()
report['character_source']='Rivermont/entrega_personaje_v5/mensajero_v5_animado.glb'
(OUT/'manifest.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
print('RIVERMONT_LIBRARY_OK',json.dumps(report),flush=True)
