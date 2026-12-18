extends SceneTree

func _initialize() -> void:
 var file := FileAccess.open("res://builds/poc-v0.0.3/web/THIRD_PARTY_NOTICES.txt",FileAccess.WRITE)
 if file == null:
  push_error("Cannot write engine notices")
  quit(1)
  return
 file.store_string("Urban Life Game: Godot engine and bundled component notices.\nGenerated from installed Godot " + Engine.get_version_info().string + ".\nThe editor may include components unused by the web template.\n\n")
 file.store_string(Engine.get_license_text())
 file.store_string("\n\nCOMPONENTS\n" + JSON.stringify(Engine.get_copyright_info(),"  "))
 file.store_string("\n\nLICENSE TEXTS\n" + JSON.stringify(Engine.get_license_info(),"  "))
 file.close()
 quit()
