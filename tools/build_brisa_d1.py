"""Blender 4.5, background. Only writes brisa_d1.glb."""
from pathlib import Path
import math
import bpy

root = Path(__file__).resolve().parents[1]
# Use the lab's metric UVs, palette, font and bevel batching without running its build.
source = root / 'art_lab/street_showcase/blender/build.py'
helpers, marker, _ = source.read_text(encoding='utf8').partition('# recover original facade')
assert marker
lab = {'__file__': str(source)}
exec(compile(helpers, str(source), 'exec'), lab)
bpy.context.preferences.view.language = 'en_US'
box, flush, group, label, mat = [lab[k] for k in ('box','flush','group','label','mat')]
cream, teal, ochre, dark = 'fff0cf','107568','eca453','59392d'

def finish(name, extras=()):
    group(name, flush(name)+list(extras))

# Shared paneled door with transom, brass lock and enamel number.
for x in [-.63,.63]:
    box(x,0,1.15,.12,.19,2.3,'wood',.014)
box(0,0,2.3,1.45,.21,.13,'wood',.018)
box(0,-.04,1.11,1.16,.11,2.22,teal,.01)
for x in [-.27,.27]:
    for z in [.54,1.52]:
        box(x,-.11,z,.45,.05,.85,'195451',.025)
        box(x,-.14,z,.37,.04,.77,teal,.024)
box(.43,-.18,1,.09,.08,.24,ochre,.025)
box(.35,-.24,1,.23,.06,.045,ochre,.015)
box(0,-.13,2.09,.34,.06,.18,cream,.02)
finish('Door',[label('12',0,-.17,2.09,.15,dark)])

for color,name in [('df9571','House'),('99bdb3','Block')]:
    box(0,3,4.6,9,6,9.2,color)
    for z in [.19,3.1,9.2]:
        box(0,3,z,9,6.32,.29,'plaster',.02)
    for x in [-3,0,3]:
        for z in [1.6,4.65,7.53]:
            if name=='House' and not x and z<2:
                continue
            box(x,-.06,z,1.8,.18,1.92,cream,.04)
            box(x,-.17,z,1.6,.1,1.72,'405568')
            box(x,-.24,z,.065,.06,1.72,cream)
            box(x,-.24,z+.32,1.6,.06,.06,cream)
            box(x,-.24,z-.98,2,.48,.12,cream,.02)
            for u in [-1.12,1.12]:
                box(x+u,-.09,z,.42,.16,1.76,teal)
                for i in range(8):
                    box(x+u,-.19,z-.7+i*.2,.36,.06,.06,'20504b')
    finish(name)

# Projecting enamel signs read from both directions on the promenade.
for name,text,color in [('Address','Nº 12',teal),('MarketSign','MERCADO','ab422d')]:
    box(0,0,3.54,2,.09,.08,dark,.02)
    box(0,0,3.09,1.8,.12,.68,cream,.04)
    box(0,0,3.09,1.74,.14,.62,color,.035)
    for x in [-.63,.63]:
        box(x,0,3.48,.06,.06,.16,dark)
    back=label(text,0,.08,3.09,.29,cream)
    back.rotation_euler.z=math.pi
    finish(name,[label(text,0,-.08,3.09,.29,cream),back])

# Six metre studio. In Blender the room opens towards negative Y.
for j in range(24):
    box(0,-.125-j*.25,-.06,6,.247,.12,'wood',.004)
box(0,-3,3.23,6,6,.06,cream)
for z,h,c in [(1.6,3.2,'ead6b2'),(.53,1.06,'83a89d'),(1.06,.07,'wood'),(.08,.15,dark)]:
    t=.1+(.025 if h<2 else 0)+(.04 if h<1 else 0)
    for side in [-1,1]:
        box(side*3.05,-3,z,t,6,h,c)
        box(0,side*3.05-3,z,6,t,h,c)
for x in [-1.85,1.85]:
    box(x,-.09,1.84,1.42,.12,1.58,'wood',.025)
    box(x,-.16,1.84,1.3,.06,1.46,'bce4ef')
    box(x,-.22,1.84,1.32,.06,.06,cream)
    box(x,-.22,1.84,.06,.06,1.46,cream)
    for u in [-.69,.69]:
        for i in range(4):
            box(x+u+i*.05,-.27-.04*(i%2),1.81,.062,.1,1.84,'c76c49',.025)
for i in range(29):
    box(0,-3+i*.08-1.12,.006,2.45,.08,.012,
        ['ab493a','db8753',cream,teal][min(i,28-i)%4] if i<6 or i>22 else 'ab493a')
finish('Room')

def legs(x,y,w,d,h):
    for a in [-1,1]:
        for b in [-1,1]:
            box(x+a*(w/2-.07),y+b*(d/2-.07),h/2,.095,.095,h,'wood',.012)

legs(-2.2,-1.62,1.36,2.18,.4)
box(-2.2,-1.62,.35,1.36,2.18,.2,'wood',.03)
box(-2.2,-.55,.56,1.36,.1,.92,'wood',.03)
box(-2.2,-1.62,.53,1.31,2,.23,cream,.09)
box(-2.2,-1,.71,.95,.51,.19,'fff6dd',.09)
box(-2.2,-2,.64,1.34,1.32,.16,'b85b42',.06)
for i in range(4):
    box(-2.2,-1.48-.08*i,.725,1.29,.032,.01,ochre)
legs(2.32,-1.5,1,1.75,.75)
for j in range(5):
    box(1.92+j*.2,-1.5,.77,.198,1.75,.08,'wood',.012)
for i,c in enumerate([teal,cream,ochre]):
    box(2.45,-1,.84+.065*i,.32,.43,.06,c,.01)
legs(1.47,-1.6,.52,.52,.45)
box(1.47,-1.6,.46,.54,.54,.08,'wood',.022)
for y in [-1.8,-1.4]:
    box(1.24,y,.73,.07,.07,.59,dark)
box(1.24,-1.6,.93,.08,.52,.21,'wood',.02)
legs(-2.51,-4.82,.8,1.65,.25)
box(-2.51,-4.82,.65,.82,1.65,1,'wood',.035)
for i in range(3):
    box(-2.08,-4.82,.36+i*.31,.07,1.54,.29,dark,.02)
    for y in [-5.25,-4.4]:
        box(-2.01,y,.36+i*.31,.09,.16,.05,ochre,.02)
finish('Furniture')

box(0,0,.155,1.82,.81,.31,'plaster',.045)
box(0,0,.318,1.69,.69,.04,'593622')
finish('Planter')

# Promenade tile, contrasting stone inlay and glazed fountain.
for j in range(30):
    for i in range(10):
        box(.45+i*.9,-.3-j*.6,-.08,.896,.596,.16,'stone',.009)
for y in [-4,-5,-13,-14]:
    box(4.5,y,.002,9,.09,.004,'bd7251')
finish('Paving')

def turn(profile,c):
    verts,faces=[],[]
    n=len(profile)
    for i in range(40):
        a=i*math.pi/20
        for j,(r,h) in enumerate(profile):
            verts.append((r*math.cos(a),r*math.sin(a),h))
            if j:
                k=i*n+j
                faces.append((k-1,(k+n-1)%(40*n),(k+n)%(40*n),k))
    mesh=bpy.data.meshes.new(c)
    mesh.from_pydata(verts,[],faces)
    mesh.materials.append(mat(c))
    return lab['obj']('Glaze',mesh)

group('Fountain',[
    turn([(2,0),(2,.18),(1.85,.22),(1.85,.52),(1.94,.56),(1.94,.67),(1.67,.67),(1.67,.49)],'plaster'),
    turn([(1.7,.54),(.01,.54)],'36bccc'),
    turn([(.6,.5),(.6,.88),(.35,1),(.26,1.62),(1.12,1.98),(1.12,2.1),(.21,2.1),(.17,2.86),(.67,3.1),(.67,3.23),(.01,3.23)],teal),
    turn([(.18,3.22),(.31,3.46),(.23,3.68),(.001,3.81)],ochre)])
bpy.ops.export_scene.gltf(filepath=str(root/'assets/environment/brisa_d1.glb'),
                          export_format='GLB',export_animations=False)
