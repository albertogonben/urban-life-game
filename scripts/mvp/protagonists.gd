extends RefCounted

const IDS = preload("res://scripts/mvp/storage/slot_v2.gd").MODELS
const PEOPLE = {
 "nico": {
  "scene": preload("res://scenes/mvp/nico.tscn"),
  "age":21,
  "bio":"Es la primera vez que vive por su cuenta. Quiere ganarse sus primeros urbanitos y conocer el barrio calle a calle."
 },
 "diego": {
  "scene": preload("res://scenes/mvp/diego.tscn"),
  "age":30,
  "bio":"Ha dejado atrás un trabajo que ya no le gustaba. Llega a Brisa con ganas de probar distintos oficios antes de decidir a qué dedicarse."
 }
}

static func visual(id: String) -> Node3D:
 return PEOPLE[id].scene.instantiate()

# The portrait renders once per request. No saved bitmap or second artwork.
static func view(id: String, indoor: Environment, portrait := false) -> SubViewport:
 var viewport := SubViewport.new()
 viewport.size = Vector2i(160,160) if portrait else Vector2i(720,1000)
 viewport.own_world_3d = true
 viewport.transparent_bg = true
 viewport.render_target_update_mode = SubViewport.UPDATE_ONCE if portrait else SubViewport.UPDATE_WHEN_VISIBLE
 var camera := Camera3D.new()
 camera.environment = indoor
 camera.position = Vector3(0,1.48,1.18) if portrait else Vector3(0,.85,3.8)
 camera.fov = 29
 viewport.add_child(camera)
 var light := DirectionalLight3D.new()
 light.rotation_degrees = Vector3(-54,-24,0)
 light.light_color = Color(1,.9,.76)
 light.light_energy = .63
 viewport.add_child(light)
 var model := visual(id)
 model.rotation.y = PI
 viewport.add_child(model)
 if portrait:
  model.process_mode = Node.PROCESS_MODE_DISABLED
 return viewport
