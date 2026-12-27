extends "res://scripts/mvp/storage/autosave.gd"

# Adapt v2 delivery and retry results to the existing HUD.
const Saves = preload("res://scripts/mvp/storage/saves.gd")
var saves: Saves
var writing := false

func _init(service: Saves) -> void:
 super(null)
 saves = service
 sync_status()

func sync_status() -> void:
 match saves.status:
  Saves.Status.VALID: status = Status.OK
  Saves.Status.UNAVAILABLE: status = Status.UNAVAILABLE
  Saves.Status.RECOVERED: status = Status.RECOVERED
  Saves.Status.READ_ONLY, Saves.Status.CONFLICT: status = Status.INVALID
  _: status = Status.WRITE_FAILED

func save_result(session: Session) -> void:
 if not session.completed or writing:
  return
 writing = true
 await saves.save("auto",saves.played)
 sync_status()
 writing = false

func can_retry(session: Session) -> bool:
 return not writing and not session.has_package and status in [Status.UNAVAILABLE,Status.WRITE_FAILED]

func retry(session: Session) -> void:
 if not can_retry(session):
  return
 writing = true
 await saves.retry()
 sync_status()
 writing = false
