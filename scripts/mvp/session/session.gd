extends RefCounted

var minutes := 10 * 60
var controlled := false

func time_label() -> String:
 return "%02d:%02d" % [minutes / 60.0, minutes % 60]
