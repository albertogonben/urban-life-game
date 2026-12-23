extends RefCounted

var prefix: String

func _init(qa: bool) -> void:
 prefix = "ulg.mvp.qa.brisa-d1.auto." if qa else "ulg.mvp.brisa-d1.auto."

# One synchronous snapshot. A missing key is null. An inaccessible store returns {}.
func read() -> Dictionary:
 if not OS.has_feature("web"):
  return {}
 var raw = JavaScriptBridge.eval("""
  (() => {
   try {
    const get = name => localStorage.getItem('%s' + name);
    return JSON.stringify({primary:get('primary'), backup:get('backup'), candidate:get('candidate')});
   } catch { return null; }
  })()
 """ % prefix)
 if not raw is String:
  return {}
 var result = JSON.parse_string(raw)
 return result if result is Dictionary else {}

# Only called with internal key names and validated, canonical ASCII records.
func replace(key: String, previous: Variant, value: Variant) -> bool:
 if not OS.has_feature("web"):
  return false
 return bool(JavaScriptBridge.eval("""
  (() => {
   try {
    const key = '%s', next = %s;
    if (localStorage.getItem(key) !== %s) return false;
    if (next === null) localStorage.removeItem(key);
    else localStorage.setItem(key, next);
    return localStorage.getItem(key) === next;
   } catch { return false; }
  })()
 """ % [prefix+key,JSON.stringify(value),JSON.stringify(previous)]))
