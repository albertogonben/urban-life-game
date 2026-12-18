"""Rivermont library: existing native architecture + new props, Blender -> GLB.
Does not modify the source character, starter blend or previous deliveries.
Run with Blender 4.5+ via tools/Build-Rivermont.ps1.
"""
import bpy, math, json, hashlib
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

# Rivermont module proportions and materials, with four distinct street elevations.
for variant,(rgb,floors,width) in enumerate([
    ((.55,.29,.19),3,11),((.40,.49,.40),2,9),
    ((.67,.57,.40),1,11),((.48,.38,.30),3,10)]):
    wall=create_material('Estuco_variante_'+str(variant),rgb).name
    shop=create_material('Comercio_'+str(variant),[(.40,.065,.045),(.07,.28,.19),(.58,.32,.075),(.08,.22,.28)][variant]).name
    height=3.5+floors*2.65
    box('Volumen_estuco',(0,0,height/2),(width,10,height),wall,.035)
    box('Zocalo',(0,-5.04,.22),(width,.15,.44),'Piedra_marco')
    bays=4 if variant==2 else 3
    for col in range(bays):
        x=(col-(bays-1)/2)*(width-.8)/bays
        w=(width-.8)/bays-.22
        box('Escaparate_rehundido',(x,-5.07,1.52),(w,.08,2.4),'Cristal_azul')
        for dx in [-w/2,w/2]:box('Montante',(x+dx,-5.15,1.52),(.08,.12,2.5),'Metal_antracita')
        box('Reflejo',(x-w*.3,-5.12,1.5),(.09,.015,2.1),'Reflejo_azul',0)
        if col==bays//2:
            box('Tirador',(x+.25,-5.23,1.15),(.045,.1,.38),'Marfil')
        else:
            box('Panel_escaparate',(x,-5.14,1.1),(w*.6,.02,.55),'Madera')
            for k in range(3):box('Exposicion',(x+(k-1)*.4,-5.18,1.48),(.26,.06,.22),['Producto_amarillo','Producto_verde','Marfil'][k])
    box('Rotulo',(0,-5.26,3.02),(width-.4,.22,.66),shop,.025)
    if variant in (0,2):
        awning=box('Toldo',(0,-5.65,2.64),(width-.5,1.2,.10),shop,.015)
        awning.rotation_euler.x=.16
        box('Borde_toldo',(0,-6.22,2.53),(width-.5,.08,.23),shop)
        for x in range(-4,5):box('Franja_toldo',(x,-5.65,2.71),(.12,1.15,.015),'Marfil',0)
    for floor in range(floors):
        z=4.8+floor*2.65
        box('Cornisa',(0,-5.15,z-1.22),(width+.25,.38,.14),'Hormigon_claro')
        columns=4 if variant==1 else (2 if variant==3 else 3)
        for col in range(columns):
            x=(col-(columns-1)/2)*(width-.8)/columns
            w=1.35 if variant!=3 else 2.2
            box('Ventana',(x,-5.06,z),(w,.07,1.55),'Cristal_azul')
            for dx in [-w/2,w/2]:box('Jamba',(x+dx,-5.15,z),(.11,.18,1.75),'Hormigon_claro')
            for dz in [-.82,.82]:box('Dintel',(x,-5.15,z+dz),(w+.2,.22,.12),'Hormigon_claro')
            box('Parteluz',(x,-5.15,z),(.055,.1,1.5),'Metal_antracita',0)
            if variant==0 or (variant==3 and floor==1):
                box('Losa_balcon',(x,-5.48,z-.86),(w+.65,.95,.16),'Hormigon_claro')
                box('Pasamanos',(x,-5.9,z-.08),(w+.65,.06,.06),'Metal_antracita')
                for k in range(7):box('Barrote',(x+(k-3)*(w+.5)/6,-5.9,z-.46),(.035,.035,.76),'Metal_antracita',0)
                box('Maceta_balcon',(x,-5.73,z-.62),(.7,.25,.23),'Madera')
                sphere('Planta_balcon',(x,-5.73,z-.42),(.4,.19,.2),'Verde_hoja')
            elif variant==1:
                for dx in [-w/2-.23,w/2+.23]:box('Contraventana',(x+dx,-5.12,z),(.32,.08,1.5),shop)
    box('Remate',(0,0,height+.08),(width+.35,10.35,.2),'Hormigon_claro')
    if variant==2:
        box('Linterna_mercado',(0,0,height+.65),(width-1,7,1.1),'Cristal_azul')
        for side in [-1,1]:
            roof=box('Faldon_mercado',(0,side*2,height+1.4),(width+.4,4.4,.15),shop)
            roof.rotation_euler.x=side*-.22
    elif variant==3:
        box('Atico_retranqueado',(0,1,height+.8),(width-2,7,1.4),wall)
        box('Cubierta_atico',(0,1,height+1.55),(width-1.7,7.3,.16),'Hormigon_claro')
    else:
        for y in [-4.9,4.9]:box('Pretil',(0,y,height+.32),(width,.18,.5),wall)
    export('building_'+str(variant))

# Jointed five-by-four metre paving, baked as one mesh shared by instances.
create_material('Losa_caliza',(.30,.285,.255))
create_material('Losa_caliza_clara',(.34,.32,.285))
for row in range(8):
    for col in range(5):
        box('Losa',(-2+(col),-1.75+row*.5,0),(.985,.485,.06),
            'Losa_caliza' if (row+col)%4 else 'Losa_caliza_clara',0)
export('paving')

for variant in [1,2]:
    box('Alcorque',(0,0,.05),(1.5,1.5,.1),'Hormigon_claro')
    box('Tierra',(0,0,.11),(1.28,1.28,.025),'Tierra',0)
    cone('Tronco',(0,0,1.45),.16,.09,2.9,'Madera')
    if variant==1:
        for z,r in [(2.6,1.1),(3.4,.95),(4.1,.65)]:cone('Copa_vertical',(0,0,z),r,.25,1.6,'Verde_hoja',9)
    else:
        for x,y,z in [(-.75,0,3.1),(.65,.2,3.3),(0,-.55,3.7),(0,.3,4)]:
            sphere('Copa_extendida',(x,y,z),(1.05,.95,.85),'Verde_claro' if z>3.5 else 'Verde_hoja')
    export('tree_'+str(variant))

cone('Mesa',(0,0,.77),.48,.48,.08,'Madera',12)
cone('Pie_mesa',(0,0,.38),.09,.06,.76,'Metal_antracita')
for x in [-.85,.85]:
    box('Asiento',(x,0,.44),(.46,.48,.07),'Madera')
    box('Respaldo',(x,.23,.7),(.46,.065,.5),'Madera')
    for dx in [-.18,.18]:
        for y in [-.18,.18]:box('Pata',(x+dx,y,.22),(.045,.045,.44),'Metal_antracita',0)
export('terrace')
box('Marco_cartel',(0,0,.65),(.7,.15,1.3),'Madera')
box('Pizarra',(0,-.09,.7),(.59,.03,1),'Metal_antracita')
for z in [.55,.72,.89]:box('Tiza',(0,-.11,z),(.35,.01,.025),'Marfil',0)
export('shop_board')
cone('Tapa_registro',(0,0,.008),.36,.36,.016,'Metal_antracita',16)
for x in [-.2,-.1,0,.1,.2]:box('Ranura',(x,0,.018),(.025,.43,.01),'Piedra_marco',0)
export('drain')

# Inaccessible backdrop; no additional playable district.
for i in range(13):
    x=-42+i*7;h=[11,16,13,20,12][i%5];y=51+(i%3)*4
    box('Silueta',(x,y,h/2),(6,8,h),'Estuco_arena' if i%2 else 'Estuco_terracota',0)
    box('Cornisa_lejana',(x,y,h),(6.3,8.3,.3),'Hormigon_claro',0)
    for z in range(4,h-1,3):
        for dx in [-1.6,1.6]:box('Ventana_lejana',(x+dx,y-4.03,z),(1.2,.05,1.5),'Cristal_azul',0)
export('skyline')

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
assert target.read_bytes() == source_character.read_bytes(), 'Approved character must remain identical'
report['character_sha256']=hashlib.sha256(target.read_bytes()).hexdigest()
report['character_source']='Rivermont/entrega_personaje_v5/mensajero_v5_animado.glb'
(OUT/'manifest.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
print('RIVERMONT_LIBRARY_OK',json.dumps(report),flush=True)
