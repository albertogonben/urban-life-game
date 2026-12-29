extends "res://scripts/mvp/storage/autosave.gd"

# Adapt v2 delivery and retry results to the existing HUD.
const Saves = preload("res://scripts/mvp/storage/saves.gd")
signal write_finished
signal write_failed
var saves: Saves
var writing := false

func _init(service: Saves) -> void:
 super(null)
 saves = service
 saves.session.mission_resolved.connect(_save_auto)
 saves.session.bank_settled_outside_mission.connect(_save_auto)
 sync_status()

func sync_status(result := Saves.Status.VALID) -> void:
 if result != Saves.Status.VALID:
  write_failed.emit()
 match saves.status:
  Saves.Status.VALID: status = Status.OK
  Saves.Status.UNAVAILABLE: status = Status.UNAVAILABLE
  Saves.Status.RECOVERED: status = Status.RECOVERED
  Saves.Status.READ_ONLY, Saves.Status.CONFLICT: status = Status.INVALID
  _: status = Status.WRITE_FAILED

func save_result(_session: Session) -> void:
 if writing:
  await write_finished

func _save_auto() -> void:
 if writing:
  await saves.save_automatic()
  return
 writing = true
 var result := await saves.save_automatic()
 sync_status(result)
 writing = false
 write_finished.emit()

func can_retry(session: Session) -> bool:
 return not writing and not session.mission_active and status in [Status.UNAVAILABLE,Status.WRITE_FAILED]

func retry(session: Session) -> void:
 if not can_retry(session):
  return
 writing = true
 var result := await saves.retry()
 sync_status(result)
 writing = false
 write_finished.emit()
