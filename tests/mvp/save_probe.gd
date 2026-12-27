extends "res://scripts/mvp/metrics.gd"

# Included only in the temporary -StorageProbe build. No real player controls.
const Saves = preload("res://scripts/mvp/storage/saves.gd")
const Migration = preload("res://scripts/mvp/storage/migration.gd")
var migration := Migration.new(true)
var saves := Saves.new(true)
var processing := false

func _process(delta: float) -> void:
 super(delta)
 if not qa or processing:
  return
 var window = JavaScriptBridge.get_interface("window")
 if not window.saveRequest is String:
  return
 processing = true
 var request: Dictionary = JSON.parse_string(window.saveRequest)
 window.saveRequest = null
 var code: int = saves.status
 var slot := int(request.get("slot",0))
 var kind := str(request.get("kind",""))
 match request.op:
  "inspect":
   code = migration.inspect().status
  "cancel":
   migration.cancel()
   code = Saves.Status.EMPTY
  "migrate":
   code = await migration.confirm(slot,request.model,request.name)
  "start":
   code = await saves.start(Saves.Format.new_game(slot,"nico","Álex"))
  "load":
   code = saves.load_point(slot,kind)
  "collect":
   saves.session.crossed(&"leave_home")
   saves.session.crossed(&"market")
   saves.session.accept()
  "deliver":
   if saves.session.deliver():
    code = await saves.save("auto",45)
  "save":
   code = await saves.save(kind,int(request.seconds),request.get("confirmed",false))
  "retry":
   code = await saves.retry()
 var state := saves.session
 window.saveResponse = JSON.stringify({"status":Saves.Status.keys()[code],"only":saves.session_only,
  "balance":state.balance,"xp":state.xp,"completed":state.completed,"parcel":state.has_package,
  "shopping":state.shopping_unlocked,"next":state.mis002_unlocked,
  "date":state.date,"time":state.time_label(),"played":saves.played,"free":state.free_slots})
 processing = false
