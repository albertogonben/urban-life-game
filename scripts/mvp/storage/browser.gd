extends RefCounted

var prefix: String

func _init(qa: bool) -> void:
 prefix = namespace_prefix(qa) + "brisa-d1.auto."

static func namespace_prefix(qa: bool) -> String:
 return "ulg.mvp.qa." if qa else "ulg.mvp."

# localStorage comparisons alone do not serialize two renderer processes.
# A migration also waits for the destination slot lock inside this lock.
func exclusive(action: Callable, unavailable: int) -> int:
 if not OS.has_feature("web"):
  return unavailable
 JavaScriptBridge.eval("""
  window.ulgAcquireSlot = name => {
   const gate = {state:'waiting'};
   try {
    // A background tab may suspend its frames. Never queue behind it.
    navigator.locks.request(name, {ifAvailable:true}, lock => {
     if (!lock) { gate.state = 'failed'; return; }
     return new Promise(resolve => {
      gate.release = resolve;
      gate.state = 'ready';
     });
    }).catch(() => { gate.state = 'failed'; });
   } catch { gate.state = 'failed'; }
   return gate;
  };
 """)
 var gate = JavaScriptBridge.get_interface("window").ulgAcquireSlot(prefix)
 while gate.state == "waiting":
  await Engine.get_main_loop().process_frame
 if gate.state != "ready":
  return unavailable
 var result: int = await action.call()
 gate.release()
 return result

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

# Only called with internal key names. JSON quoting preserves Unicode labels.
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
