extends Node3D
## Rivermont v5 imported presentation; physics remains in player.gd.
const MODEL := preload("res://assets/characters/rivermont/mensajero_v5.glb")
@export var outfit_color := Color.WHITE
var motion_speed := 0.0
var animator: AnimationPlayer
var skeleton: Skeleton3D
var clips: Dictionary = {}
var current_state := ""

func _ready() -> void:
 var model := MODEL.instantiate()
 model.name = "RivermontModel"
 add_child(model)
 animator = model.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
 skeleton = model.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
 for clip: StringName in animator.get_animation_list():
  for state in ["idle","walk","run"]:
   if String(clip).get_file().trim_suffix("_loop") == state:
    clips[state] = clip
    animator.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
 assert(clips.size() == 3,"Rivermont requires idle, walk and run")
 if outfit_color != Color.WHITE:
  for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
   for i in mesh.mesh.get_surface_count():
    var original := mesh.get_active_material(i) as StandardMaterial3D
    if original and ("Sudadera" in original.resource_name or "Costura_roja" in original.resource_name or "Borde_rojo" in original.resource_name or "capucha" in original.resource_name):
     var variant := original.duplicate() as StandardMaterial3D
     variant.albedo_color = outfit_color * clampf(original.albedo_color.v/0.55,0.5,1.1)
     mesh.set_surface_override_material(i,variant)
 _update_animation()

func _process(_delta: float) -> void:
 _update_animation()

func _update_animation() -> void:
 var state := animation_state()
 if state != current_state:
  animator.play(clips[state],0.18)
  current_state = state
 var authored_speed := 1.1 if state == "walk" else 3.5
 animator.speed_scale = clampf(motion_speed/authored_speed,0.7,1.8) if state != "idle" else 1.0

func animation_state() -> String:
 return "run" if motion_speed > 2.5 else ("walk" if motion_speed > 0.15 else "idle")
