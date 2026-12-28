"""Blender 4.5.9. Derive only the required clips from the CC0 casting copies."""
from pathlib import Path
import hashlib
import sys
import bpy

root = Path(__file__).resolve().parents[1]
output = root / 'builds/mvp/blender'
output.mkdir(exist_ok=True, parents=True)


def prepare(source, name, scale, clips):
    path = root / 'builds/character-casting/models' / (source + '.glb')
    evidence = root / 'docs/art/research/character-casting/licencias.md'
    assert hashlib.sha256(path.read_bytes()).hexdigest() in evidence.read_text(encoding='utf8')
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(path))
    scene = bpy.context.scene
    rig = next(o for o in scene.objects if o.type == 'ARMATURE')
    mesh = next(o for o in scene.objects if o.type == 'MESH')
    # Drop unused helpers and tracks. Keep the original skin and bind pose.
    for obj in list(scene.objects):
        if obj.type == 'EMPTY' and not obj.children:
            bpy.data.objects.remove(obj, do_unlink=True)
    data = rig.animation_data
    if source == 'casual':
        # Idle lacks a right upper-arm rotation. Hold the final standing pose there.
        arm = rig.pose.bones['UpperArm.R']
        data.action = bpy.data.actions['HumanArmature|Female_Standing']
        scene.frame_set(int(data.action.frame_range[1]))
        rotation = arm.rotation_quaternion.copy()
        data.action = bpy.data.actions['HumanArmature|Female_Idle']
        arm.rotation_quaternion = rotation
        arm.keyframe_insert(data_path='rotation_quaternion', frame=0)
    data.action = None
    tracks = data.nla_tracks
    for track in list(tracks):
        clip = track.name.split('|')[-1]
        if clip not in clips:
            tracks.remove(track)
            continue
        track.name = clips[clip]
        track.strips[0].action.name = track.name
    assert len(tracks) == len(clips)
    for track in tracks:
        track.is_solo = True
        offsets = []
        heights = []
        for i in range(20):
            frame = track.strips[0].frame_end * i / 20
            scene.frame_set(int(frame), subframe=frame % 1)
            obj = mesh.evaluated_get(bpy.context.evaluated_depsgraph_get())
            z = [(obj.matrix_world @ v.co).z * scale for v in obj.data.vertices]
            offsets.append(round(-min(z)*1000))
            heights.append(max(z)-min(z))
        print(name, track.name, min(heights), max(heights), offsets)
        track.is_solo = False
    scene.frame_set(0)
    bpy.ops.export_scene.gltf(filepath=str(output / (name + '.glb')),
                              export_format='GLB', export_animation_mode='NLA_TRACKS')


if __name__ == '__main__' and '--courier' in sys.argv:
    prepare('man', 'courier', .39, {'Man_Idle': 'idle_loop'})
elif __name__ == '__main__':
    prepare('driver_academy_head_rafa', 'merchant', 1.0, {'parado': 'idle_loop'})
    prepare('casual', 'neighbor', .39, {'Female_Idle': 'idle_loop'})
    prepare('man', 'rig_trial', .39, {'Man_Idle': 'rest', 'Man_Walk': 'step', 'Man_Run': 'dash'})
