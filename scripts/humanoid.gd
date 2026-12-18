extends Node3D
## Configurable GLB presentation; physics remains in player.gd.
@export var character_id: StringName
@export var display_name: String
@export var model_scale := 1.0
@export var facing_degrees := 180.0
@export var model_scene: PackedScene
@export var support_mm: Dictionary
@export var clip_names: Dictionary
@export var walk_stride := 1.28
@export var run_stride := 2.40
var motion_speed := 0.0
var animator: AnimationPlayer
var skeleton: Skeleton3D
var clips: Dictionary = {}
var current_state := ""

func _ready() -> void:
 var model := model_scene.instantiate()
 model.name = "CharacterModel"
 model.rotation_degrees.y = facing_degrees
 model.scale *= model_scale
 var mesh = model.find_children("*","MeshInstance3D",true,false)[0]
 mesh.mesh.surface_get_material(0).texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 add_child(model)
 animator = model.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
 skeleton = model.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
 for clip: StringName in animator.get_animation_list():
  for state in ["idle","walk","run"]:
   if String(clip).get_file().trim_suffix("_loop") == clip_names[state]:
    clips[state] = clip
    var animation = animator.get_animation(clip)
    if animation.find_track(NodePath("."), Animation.TYPE_POSITION_3D) >= 0:
     continue
    animation.loop_mode = Animation.LOOP_LINEAR
    # Vertical offset in millimetres sampled every 5% of the cycle.
    var offsets = support_mm[state]
    var track = animation.add_track(Animation.TYPE_POSITION_3D)
    animation.track_set_path(track, NodePath("."))
    for i in offsets.size():
     animation.position_track_insert_key(track,animation.length*i/offsets.size(),Vector3.UP*offsets[i]*.001)
 assert(clips.size() == 3,"Character requires idle, walk and run")
 _update_animation()

func _process(_delta):
 _update_animation()

func _update_animation():
 var state = animation_state()
 if state != current_state:
  var transfer = current_state in ["walk","run"] and state != "idle"
  var phase = animator.current_animation_position/animator.current_animation_length if transfer else .0
  animator.play(clips[state],.13 if transfer else .11)
  if transfer:
   animator.seek(phase*animator.get_animation(clips[state]).length)
  current_state = state
 var stride = walk_stride if state=="walk" else run_stride
 animator.speed_scale = 1.0 if state=="idle" else clampf(motion_speed*animator.get_animation(clips[state]).length/stride,.36,2.1)

func animation_state() -> String:
 if motion_speed<.10:
  return "idle"
 return "run" if motion_speed>(2.12 if current_state=="run" else 2.48) else "walk"
